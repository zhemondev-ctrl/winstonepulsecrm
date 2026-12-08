package com.winstone.connect.data.sync

/**
 * Read-only presentation of the phone's local sync-failure log for the agent.
 *
 * `SyncFailureReporter` already keeps a bounded, redacted log and sends it to IT.
 * Before this, the agent could only see a count ("ব্যর্থ: 3") and the last error
 * line — not which kinds of work are stuck or how long a problem has lasted.
 * These types turn the same log into rows and a short bilingual action line.
 * Pure functions only, so the wording and ordering are JVM unit tests, and no
 * phone numbers, names or tokens are ever read out of the log.
 */
data class SyncProblemRow(
    val itemKind: String,
    /** Bilingual label of the kind of work, e.g. "কল রেকর্ডিং / Recording". */
    val itemLabel: String,
    val errorKind: String,
    /** Short bilingual line: what happened and what to do. */
    val action: String,
    val attempts: Int,
    val count: Int,
    val permanent: Boolean,
    /** UTC ISO of the first and last occurrence, as stored. */
    val firstAt: String,
    val lastAt: String,
) {
    /** Nothing can be resent by the app when it is permanent. */
    val needsIt: Boolean get() = permanent || errorKind == "ACCESS_DENIED" || errorKind == "APP_UPDATE_REQUIRED"
}

object SyncProblemView {
    /** Order stays stable and matches the queue order agents see elsewhere. */
    private val ITEM_ORDER = listOf(
        "recording", "recording_pickup", "call_state", "incoming_call",
        "report_open", "report_submit", "lead_submit", "outcome", "other",
    )

    fun itemLabel(itemKind: String): String = when (itemKind) {
        "recording" -> "কল রেকর্ডিং / Recording"
        "recording_pickup" -> "ফোনের রেকর্ডার ফাইল / Phone recorder file"
        "call_state" -> "কল অবস্থা / Call state"
        "incoming_call" -> "ইনকামিং কল / Incoming call"
        "report_open" -> "রিপোর্ট খোলা / Report opened"
        "report_submit" -> "রিপোর্ট জমা / Report submit"
        "lead_submit" -> "লিড জমা / Lead submit"
        "outcome" -> "ফলাফল / Outcome"
        else -> "অন্যান্য / Other"
    }

    /** Action line for one error kind; never claims the CRM received anything. */
    fun action(errorKind: String): String = when (errorKind) {
        "NETWORK" -> "ইন্টারনেট ফিরলে নিজে থেকেই পাঠানো হবে · sends when online"
        "SERVER_SLOW" -> "CRM সময়মতো উত্তর দেয়নি — আবার চেষ্টা হবে · CRM was slow to answer, retrying"
        "SERVER_BUSY", "SERVER_ERROR" -> "CRM ব্যস্ত — কিছুক্ষণ পর আবার চেষ্টা হবে · retrying shortly"
        "SIGN_IN_REQUIRED" -> "আবার সাইন ইন করুন · sign in again to send"
        "BRIEFING_REQUIRED" -> "আজকের ৯:০৫ ব্রিফিং স্বীকার করুন · accept today's briefing"
        "ACCESS_DENIED" -> "লিডটি আপনার নামে নেই — LeadHub/IT-কে জানান · not your lead, contact LeadHub/IT"
        "NOT_FOUND" -> "CRM-এ পাওয়া যায়নি — IT-কে জানান · not found in CRM, contact IT"
        "CONFLICT" -> "আগে অন্য লিড/এজেন্টে সেভ হয়েছে — IT-কে জানান · already saved elsewhere, contact IT"
        "INVALID_DATA" -> "CRM তথ্য নেয়নি — রিপোর্ট আবার দিন · CRM rejected the data, re-enter it"
        "APP_UPDATE_REQUIRED" -> "অ্যাপ আপডেট করুন · update the app"
        "RECORDING_CONSENT_INACTIVE" -> "রেকর্ডিং সম্মতি দিন · grant recording consent"
        "RECORDING_OWNER_MISMATCH" -> "অন্য এজেন্টের/কল-আইডি ছাড়া অডিও — পাঠানো হবে না · belongs to another agent"
        "RECORDING_AMBIGUOUS" -> "একাধিক সম্ভাব্য ফাইল — নিজে থেকে পাঠানো হবে না · ambiguous match, not sent"
        else -> "পাঠানো যায়নি — আবার চেষ্টা হবে · could not send, will retry"
    }

    /**
     * Newest problem first; permanent (needs a human) before transient, then by
     * last occurrence. Ties keep the stable item order so the list never jitters
     * between refreshes.
     */
    fun rows(log: Map<String, SyncFailureEntry>, limit: Int = 8): List<SyncProblemRow> {
        val rank = ITEM_ORDER.withIndex().associate { (i, k) -> k to i }
        return log.values
            .map { e ->
                SyncProblemRow(
                    itemKind = e.itemKind,
                    itemLabel = itemLabel(e.itemKind),
                    errorKind = e.errorKind,
                    action = action(e.errorKind),
                    attempts = e.attempts,
                    count = e.count,
                    permanent = e.permanent,
                    firstAt = e.firstAt,
                    lastAt = e.lastAt,
                )
            }
            .sortedWith(
                compareByDescending<SyncProblemRow> { it.needsIt }
                    .thenByDescending { it.lastAt }
                    .thenBy { rank[it.itemKind] ?: Int.MAX_VALUE },
            )
            .take(limit.coerceAtLeast(0))
    }

    /** One honest summary line for the count of stuck items. */
    fun headline(rows: List<SyncProblemRow>): String? = when {
        rows.isEmpty() -> null
        rows.size == 1 -> "1টি কাজ ফোনে আটকে আছে / 1 item waiting on this phone"
        else -> "${rows.size}টি কাজ ফোনে আটকে আছে / ${rows.size} items waiting on this phone"
    }
}
