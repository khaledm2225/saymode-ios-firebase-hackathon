#if DEBUG
import Domain

/// Keeps the progress summaries in memory instead of on the server. Used with `SAYMODE_LOCAL_DATA`.
actor LocalProgressStore: ProgressStoring {
    private var summaries: [ProgressSummary] = []

    func save(_ summary: ProgressSummary) {
        summaries.append(summary)
    }

    func latestSummary() -> ProgressSummary? {
        summaries.max { $0.addedAt < $1.addedAt }
    }

    func deleteAllSummaries() {
        summaries.removeAll()
    }
}
#endif
