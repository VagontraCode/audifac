package com.gtongfa.audifac.dsp

import android.os.Process
import java.util.concurrent.PriorityBlockingQueue
import java.util.concurrent.ThreadFactory
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicLong

/**
 * One background thread for every analysis that decodes audio, running one
 * job at a time by priority (lower first), then in order of arrival. A batch
 * is split into one job per song, so a more urgent job never waits behind a
 * whole batch, only behind the song being decoded.
 */
class AnalysisQueue(threadFactory: ThreadFactory = ThreadFactory { r ->
    Thread({
        Process.setThreadPriority(Process.THREAD_PRIORITY_BACKGROUND + Process.THREAD_PRIORITY_MORE_FAVORABLE)
        r.run()
    }, "AudifacAnalysis")
}) {
    private class Job(val priority: Int, val seq: Long, val body: Runnable) : Runnable, Comparable<Job> {
        override fun run() = body.run()
        override fun compareTo(other: Job): Int =
            if (priority != other.priority) priority.compareTo(other.priority) else seq.compareTo(other.seq)
    }

    private val seq = AtomicLong()

    // execute() only (submit() would wrap jobs in something not Comparable).
    private val executor = ThreadPoolExecutor(1, 1, 0L, TimeUnit.MILLISECONDS, PriorityBlockingQueue<Runnable>(), threadFactory)

    /** Runs [body] when its turn comes. */
    fun run(priority: Int, body: () -> Unit) {
        executor.execute(Job(priority, seq.incrementAndGet()) { body() })
    }

    /**
     * Runs [work] on each of [items] as its own job, then [done] with the
     * results in order (a failing item gives null).
     */
    fun <T, R> each(priority: Int, items: List<T>, done: (List<R?>) -> Unit, work: (T) -> R?) {
        if (items.isEmpty()) return done(emptyList())
        val results = arrayOfNulls<Any?>(items.size)
        val left = AtomicInteger(items.size)
        items.forEachIndexed { i, item ->
            run(priority) {
                results[i] = try {
                    work(item)
                } catch (e: Exception) {
                    null
                }
                @Suppress("UNCHECKED_CAST")
                if (left.decrementAndGet() == 0) done(results.toList() as List<R?>)
            }
        }
    }

    companion object {
        /** The playing song's seek bar. */
        const val WAVEFORM = 0

        /** Volume matching (the queue's songs are asked for first by the app). */
        const val LOUDNESS = 1

        /** Soirée analysis of the library. */
        const val RHYTHM = 2
    }
}
