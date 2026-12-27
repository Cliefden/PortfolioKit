import Foundation
import Testing
@testable import PortfolioCore

@Suite struct WatchContextSeedTests {
    let sentAt = "sentAt"

    private func same(_ lhs: [String: Any]?, _ rhs: [String: Any]?) -> Bool {
        switch (lhs, rhs) {
        case (nil, nil): return true
        case let (l?, r?): return NSDictionary(dictionary: l).isEqual(to: r)
        default: return false
        }
    }

    /// The case from Cliefden/PortfolioKit#5: stored {a, b}, an update of b
    /// before activation → the push is {a, b: new, sentAt: pending's}.
    @Test func pendingUpdateMergesOntoStoredContext() {
        let stored: [String: Any] = ["a": 1, "b": "old", sentAt: 100.0]
        let pending: [String: Any] = ["b": "new", sentAt: 200.0]
        let result = WatchContextSeed.seed(stored: stored, lastSent: [:], pending: pending,
                                           pendingReplaces: false, sentAtKey: sentAt)
        #expect(same(result.pending, ["a": 1, "b": "new", sentAt: 200.0]))
        #expect(same(result.base, ["a": 1, "b": "old"]))
    }

    @Test func noPendingSeedsBaseWithoutSentAt() {
        let stored: [String: Any] = ["a": 1, sentAt: 100.0]
        let result = WatchContextSeed.seed(stored: stored, lastSent: [:], pending: nil,
                                           pendingReplaces: false, sentAtKey: sentAt)
        #expect(same(result.base, ["a": 1]))
        #expect(result.pending == nil)
    }

    @Test func replacingUpdateIsNotMergedWithStoredKeys() {
        let stored: [String: Any] = ["a": 1, "b": "old"]
        let pending: [String: Any] = ["c": true, sentAt: 200.0]
        let result = WatchContextSeed.seed(stored: stored, lastSent: [:], pending: pending,
                                           pendingReplaces: true, sentAtKey: sentAt)
        #expect(same(result.pending, pending))
    }

    /// Activation again later in the same launch (another watch, a failed
    /// first attempt): what this launch sent is newer than anything stored.
    @Test func existingBaseIsKept() {
        let lastSent: [String: Any] = ["a": 2, sentAt: 300.0]
        let stored: [String: Any] = ["a": 1, "b": "old"]
        let result = WatchContextSeed.seed(stored: stored, lastSent: lastSent, pending: nil,
                                           pendingReplaces: false, sentAtKey: sentAt)
        #expect(same(result.base, lastSent))
        #expect(result.pending == nil)
    }

    @Test func nothingStoredChangesNothing() {
        let pending: [String: Any] = ["b": "new", sentAt: 200.0]
        let result = WatchContextSeed.seed(stored: [:], lastSent: [:], pending: pending,
                                           pendingReplaces: false, sentAtKey: sentAt)
        #expect(result.base.isEmpty)
        #expect(same(result.pending, pending))
    }
}
