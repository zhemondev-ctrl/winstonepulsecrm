package com.winstone.connect

import com.winstone.connect.data.sync.SyncFailureEntry
import com.winstone.connect.data.sync.SyncProblemView
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * JVM tests for the agent-facing "what is stuck on this phone" card.
 * Wording and ordering are pinned here because these rows are the only place an
 * agent learns why work has not reached the CRM.
 */
class SyncProblemViewTest {
    private fun entry(
        itemKind: String = "recording",
        errorKind: String = "NETWORK",
        attempts: Int = 1,
        count: Int = 1,
        permanent: Boolean = false,
        firstAt: String = "2026-12-01T06:00:00.000Z",
        lastAt: String = "2026-12-01T06:00:00.000Z",
    ) = SyncFailureEntry(
        id = "$itemKind-$errorKind-$lastAt", itemKind = itemKind, errorKind = errorKind, httpStatus = null,
        attempts = attempts, count = count, permanent = permanent, callRef = null, firstAt = firstAt, lastAt = lastAt,
    )

    @Test fun emptyLogShowsNoHeadline() {
        assertNull(SyncProblemView.headline(SyncProblemView.rows(emptyMap())))
    }

    @Test fun headlineCountsRowsAndIsBilingual() {
        assertNull(SyncProblemView.headline(emptyList()) ?: null)
        assertEquals(
            "1টি কাজ ফোনে আটকে আছে / 1 item waiting on this phone",
            SyncProblemView.headline(SyncProblemView.rows(mapOf("a" to entry()))),
        )
        val two = SyncProblemView.rows(mapOf("a" to entry(), "b" to entry(errorKind = "SERVER_BUSY")))
        assertEquals("2টি কাজ ফোনে আটকে আছে / 2 items waiting on this phone", SyncProblemView.headline(two))
    }

    @Test fun permanentProblemsComeFirstThenNewest() {
        val log = mapOf(
            "old-net" to entry(errorKind = "NETWORK", lastAt = "2026-12-01T06:00:00.000Z"),
            "new-net" to entry(itemKind = "call_state", errorKind = "NETWORK", lastAt = "2026-12-02T09:00:00.000Z"),
            "denied" to entry(itemKind = "report_submit", errorKind = "ACCESS_DENIED", permanent = true, lastAt = "2026-11-20T06:00:00.000Z"),
        )
        val rows = SyncProblemView.rows(log)
        assertEquals(listOf("ACCESS_DENIED", "NETWORK", "NETWORK"), rows.map { it.errorKind })
        assertEquals(listOf("report_submit", "call_state", "recording"), rows.map { it.itemKind })
    }

    @Test fun accessDeniedAndUpdateAreFlaggedAsNeedingAPerson() {
        val rows = SyncProblemView.rows(
            mapOf(
                "a" to entry(errorKind = "ACCESS_DENIED"),
                "b" to entry(errorKind = "APP_UPDATE_REQUIRED"),
                "c" to entry(errorKind = "NETWORK"),
                "d" to entry(errorKind = "CONFLICT", permanent = true),
            ),
        )
        val needs = rows.associate { it.errorKind to it.needsIt }
        assertTrue(needs.getValue("ACCESS_DENIED"))
        assertTrue(needs.getValue("APP_UPDATE_REQUIRED"))
        assertTrue(needs.getValue("CONFLICT"))
        assertTrue(!needs.getValue("NETWORK"))
    }

    @Test fun transientRowsSayTheyWillBeRetried_neverThatTheyWereSent() {
        val network = SyncProblemView.action("NETWORK")
        assertTrue(network.contains("নিজে থেকেই"))
        assertTrue(network.contains("sends when online"))
        // No wording may claim delivery.
        listOf("NETWORK", "SERVER_BUSY", "SERVER_ERROR", "UNKNOWN").forEach {
            val line = SyncProblemView.action(it).lowercase()
            assertTrue("must not claim delivery: $line", !line.contains("সেভ হয়েছে") && !line.contains("synced"))
        }
    }

    @Test fun everyKindAndErrorHasBilingualWording() {
        listOf("recording", "recording_pickup", "call_state", "incoming_call", "report_open", "report_submit", "lead_submit", "outcome", "other", "weird")
            .forEach { assertTrue(SyncProblemView.itemLabel(it).contains(" / ")) }
        listOf("NETWORK", "SERVER_BUSY", "SERVER_ERROR", "SIGN_IN_REQUIRED", "BRIEFING_REQUIRED", "ACCESS_DENIED",
            "NOT_FOUND", "CONFLICT", "INVALID_DATA", "APP_UPDATE_REQUIRED", "RECORDING_CONSENT_INACTIVE",
            "RECORDING_OWNER_MISMATCH", "RECORDING_AMBIGUOUS", "WHATEVER")
            .forEach { assertTrue(SyncProblemView.action(it).contains(" · ")) }
    }

    @Test fun attemptsAndCountsArePassedThroughHonestly() {
        val row = SyncProblemView.rows(mapOf("a" to entry(attempts = 4, count = 7, permanent = false))).single()
        assertEquals(4, row.attempts)
        assertEquals(7, row.count)
        assertEquals("2026-12-01T06:00:00.000Z", row.firstAt)
        assertEquals("2026-12-01T06:00:00.000Z", row.lastAt)
    }

    @Test fun listIsBounded() {
        val log = (0 until 30).associate { i ->
            "k$i" to entry(errorKind = "NETWORK", lastAt = "2026-12-%02dT06:00:00.000Z".format((i % 28) + 1))
        }
        assertEquals(8, SyncProblemView.rows(log).size)
        assertEquals(3, SyncProblemView.rows(log, limit = 3).size)
        assertTrue(SyncProblemView.rows(log, limit = 0).isEmpty())
    }
}
