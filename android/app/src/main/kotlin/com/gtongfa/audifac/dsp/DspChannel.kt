package com.gtongfa.audifac.dsp

import android.content.Context
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Dart ⇄ DSP bridge.
 *
 * Methods: setConfig(map), setBypass(bool), outputDevice() -> map,
 * setVolumeMatching(map), setGains({gains: {uriKey: map}, replace: bool}),
 * waveform({location, startMs, endMs?, durationMs}) -> bytes (see Waveform),
 * analyseRhythm({items: [{location, startMs, durationMs}]}) -> list of maps / null (RhythmAnalyser),
 * analyseLoudness({locations}) -> list of maps
 * setCrossfade({seconds, albums: {uriKey: albumId}})
 * Calls Dart: outputChanged(map)
 */
class DspChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private val monitor = OutputDeviceMonitor(context) { device ->
        if (::channel.isInitialized) channel.invokeMethod("outputChanged", device)
    }
    private val mainHandler = Handler(Looper.getMainLooper())

    // Decoding for analysis is heavy. All of it (waveforms, loudness, soirée
    // rhythm) shares one low-priority thread, so it never takes more than one
    // core from playback and its DSP (resampler, convolution…), one song at a
    // time and by priority: the playing song's waveform goes before a library
    // scan, which goes before soirée analysis. 9, not BACKGROUND (10): that
    // would also confine it to the background cgroup's little cores and make
    // scans several times slower.
    private val analysis = AnalysisQueue()

    fun register(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, "audifac/dsp")
        channel.setMethodCallHandler(this)
        EventChannel(messenger, "audifac/visualizer").setStreamHandler(object : EventChannel.StreamHandler {
            // The FFTs (2 × 2048 points, 30 times a second) run on their own
            // thread, not on the main thread that also draws the app; only
            // the finished frame is handed to the main thread for Flutter.
            private var thread: HandlerThread? = null
            private var worker: Handler? = null
            private val tick = object : Runnable {
                override fun run() {
                    if (events == null) return
                    Visualizer.snapshot()?.let { s ->
                        val frame = mapOf(
                            "bands" to s.bands.map { it.toDouble() },
                            "peakL" to s.peakL.toDouble(), "peakR" to s.peakR.toDouble(),
                            "rmsL" to s.rmsL.toDouble(), "rmsR" to s.rmsR.toDouble(),
                            "fine" to s.fine, "scope" to s.scope, "correlation" to s.correlation.toDouble(),
                        )
                        mainHandler.post { events?.success(frame) }
                    }
                    worker?.postDelayed(this, 33)
                }
            }
            @Volatile private var events: EventChannel.EventSink? = null

            // Starting and stopping also happen on the worker, in order, so a
            // quick close-and-reopen never leaves two ticks running.
            private fun onWorker(block: () -> Unit) {
                val t = thread ?: HandlerThread("AudifacVisualizer").also { it.start(); thread = it }
                (worker ?: Handler(t.looper).also { worker = it }).post(block)
            }

            override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                events = sink
                onWorker {
                    worker?.removeCallbacks(tick)
                    Visualizer.enabled = true
                    tick.run()
                }
            }

            override fun onCancel(arguments: Any?) {
                events = null
                onWorker {
                    worker?.removeCallbacks(tick)
                    Visualizer.enabled = false
                    Visualizer.reset()
                }
            }
        })
        monitor.start()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setConfig" -> {
                @Suppress("UNCHECKED_CAST")
                val map = call.arguments as? Map<String, Any?> ?: emptyMap()
                val config = DspConfig.fromMap(map)
                DspEngine.update(config)
                Log.d("AudifacDsp", "config: enabled=${config.enabled} bands=${config.bands.size} preamp=${"%.1f".format(config.preampDb)} dB crossfeed=${config.crossfeed} transparent=${config.isTransparent}")
                result.success(null)
            }
            "setBypass" -> {
                DspEngine.bypass = call.arguments as? Boolean ?: false
                result.success(null)
            }
            "outputDevice" -> result.success(monitor.current())
            "signalPath" -> result.success(SignalPath.toMap() + mapOf("output" to monitor.details()))
            "setVolumeMatching" -> {
                Loudness.update(VolumeMatching.fromMap(call.arguments as? Map<*, *> ?: emptyMap<String, Any?>()))
                result.success(null)
            }
            "setGains" -> {
                val gains = (call.argument<Map<String, Map<*, *>>>("gains") ?: emptyMap())
                    .mapValues { Gains.fromMap(it.value) }
                Loudness.putGains(gains, replace = call.argument<Boolean>("replace") ?: false)
                result.success(null)
            }
            "setBitPerfect" -> {
                BitPerfect.enabled = call.arguments as? Boolean ?: false
                if (!BitPerfect.enabled) BitPerfect.release("off")
                result.success(BitPerfect.supported)
            }
            "setDownmix" -> {
                Downmix.enabled = call.arguments as? Boolean ?: true
                result.success(null)
            }
            "setResampler" -> {
                Resampling.enabled = call.arguments as? Boolean ?: false
                result.success(null)
            }
            "setCrossfade" -> {
                Crossfade.seconds = ((call.argument<Number>("seconds"))?.toDouble() ?: 0.0).coerceIn(0.0, 12.0)
                @Suppress("UNCHECKED_CAST")
                val albums = (call.argument<Map<String, Number>>("albums") ?: emptyMap()).mapValues { it.value.toLong() }
                Crossfade.setAlbums(albums)
                result.success(null)
            }
            "waveform" -> {
                val location = call.argument<String>("location") ?: return result.error("bad_args", "Missing location", null)
                val startMs = call.argument<Number>("startMs")?.toLong() ?: 0L
                val endMs = call.argument<Number>("endMs")?.toLong()
                val durationMs = call.argument<Number>("durationMs")?.toLong() ?: 0L
                analysis.run(AnalysisQueue.WAVEFORM) {
                    val started = System.nanoTime()
                    val levels = try {
                        Waveform.of(context, location, startMs, endMs, durationMs)
                    } catch (e: Exception) {
                        null
                    }
                    Log.d("AudifacDsp", "waveform: ${levels?.size ?: "failed"} in ${(System.nanoTime() - started) / 1_000_000} ms")
                    mainHandler.post { result.success(levels) }
                }
            }
            "analyseRhythm" -> {
                @Suppress("UNCHECKED_CAST")
                val items = call.argument<List<Map<String, Any?>>>("items") ?: emptyList()
                // One job per song, so a waveform asked for meanwhile goes between.
                analysis.each(AnalysisQueue.RHYTHM, items, { out -> mainHandler.post { result.success(out) } }) { item ->
                    val location = item["location"] as? String ?: return@each null
                    val started = System.nanoTime()
                    try {
                        RhythmAnalyser.of(
                            context,
                            location,
                            (item["startMs"] as? Number)?.toLong() ?: 0L,
                            (item["durationMs"] as? Number)?.toLong() ?: 0L,
                        )?.also { r ->
                            Log.d("AudifacDsp", "rhythm: ${location.substringAfterLast('/')} bpm=${r.bpm} conf=${"%.2f".format(r.confidence)} groove=${r.groove} bass=${r.bassPunch} energy=${r.energy} dance=${r.danceability} in ${(System.nanoTime() - started) / 1_000_000} ms")
                        }?.toMap()
                    } catch (e: Exception) {
                        null
                    }
                }
            }
            "analyseLoudness" -> {
                val locations = call.argument<List<String>>("locations") ?: emptyList()
                // Durations (ms) of whole-file songs: the same decoding also
                // makes their seek-bar waveform (0 / missing: none).
                val durations = call.argument<List<Number>>("durationsMs").orEmpty()
                val scanner = LoudnessScanner(context)
                analysis.each(AnalysisQueue.LOUDNESS, locations.indices.toList(), { out -> mainHandler.post { result.success(out) } }) { i ->
                    try {
                        scanner.analyse(locations[i], durations.getOrNull(i)?.toLong() ?: 0L)
                    } catch (e: Exception) {
                        mapOf("location" to locations[i], "ok" to false)
                    }
                }
            }
            else -> result.notImplemented()
        }
    }
}
