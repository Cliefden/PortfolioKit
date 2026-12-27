import Foundation

/// How `WatchLink` restores its application-context merge base after a
/// relaunch. Platform-independent so it can be tested with `swift test`.
///
/// `WatchLink.updateContext` merges each update into the last context it sent,
/// so several producers can share the one context dictionary. That base lived
/// only in memory: after a relaunch the first update replaced the whole
/// context and dropped the other producers' keys until each sent again.
/// WatchConnectivity keeps the last context sent (`WCSession.applicationContext`)
/// across launches, so on activation the base is seeded from it.
enum WatchContextSeed {
    struct Result {
        /// The new merge base (`lastSentContext`).
        var base: [String: Any]
        /// The context to push now, if any (`pendingContext`).
        var pending: [String: Any]?
    }

    /// - Parameters:
    ///   - stored: `session.applicationContext` at activation, the last context
    ///     the system delivered (from this launch or an earlier one).
    ///   - lastSent: the in-memory merge base. If it isn't empty, this launch
    ///     has already sent a context and nothing changes.
    ///   - pending: an update built before activation, if any.
    ///   - pendingReplaces: `pending` came from `updateContext(_:replacing: true)`
    ///     and must not be merged with the stored keys.
    ///   - sentAtKey: removed from the stored context; a pending update carries
    ///     its own timestamp.
    static func seed(stored: [String: Any], lastSent: [String: Any], pending: [String: Any]?,
                     pendingReplaces: Bool, sentAtKey: String) -> Result {
        guard lastSent.isEmpty, !stored.isEmpty else {
            return Result(base: lastSent, pending: pending)
        }
        var base = stored
        base[sentAtKey] = nil
        guard let pending else { return Result(base: base, pending: nil) }
        if pendingReplaces { return Result(base: base, pending: pending) }
        // Updates made before activation go on top of the stored keys.
        return Result(base: base, pending: base.merging(pending) { _, new in new })
    }
}
