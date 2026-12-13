package com.gtongfa.audifac.dsp

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.Collections
import java.util.concurrent.CountDownLatch
import java.util.concurrent.ThreadFactory
import java.util.concurrent.TimeUnit

class AnalysisQueueTest {
    private val plain = ThreadFactory { Thread(it) }

    @Test
    fun urgentJobsGoFirstAndABatchDoesNotHoldThemBack() {
        val queue = AnalysisQueue(plain)
        val gate = CountDownLatch(1)
        val order = Collections.synchronizedList(ArrayList<String>())
        // Busy decoding a song while the others arrive.
        queue.run(AnalysisQueue.RHYTHM) { gate.await() }
        val batch = CountDownLatch(1)
        queue.each(AnalysisQueue.RHYTHM, listOf("r1", "r2"), { batch.countDown() }) { order += it; it }
        queue.run(AnalysisQueue.LOUDNESS) { order += "loudness" }
        queue.run(AnalysisQueue.WAVEFORM) { order += "waveform" }
        gate.countDown()
        assertTrue(batch.await(5, TimeUnit.SECONDS))
        assertEquals(listOf("waveform", "loudness", "r1", "r2"), order)
    }

    @Test
    fun aBatchGivesItsResultsInOrderWithNullForFailures() {
        val queue = AnalysisQueue(plain)
        val done = CountDownLatch(1)
        var results: List<Int?> = emptyList()
        queue.each(AnalysisQueue.LOUDNESS, listOf(1, 2, 3), { results = it; done.countDown() }) { n ->
            if (n == 2) throw IllegalStateException("can't decode") else n * 10
        }
        assertTrue(done.await(5, TimeUnit.SECONDS))
        assertEquals(listOf(10, null, 30), results)
    }
}
