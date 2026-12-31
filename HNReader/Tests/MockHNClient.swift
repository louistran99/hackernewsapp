import Foundation
import Synchronization

@testable import HNReader

/// An in-memory ``HNClient`` with configurable responses that records how often each item is requested.
final class MockHNClient: HNClient {
    private struct State {
        var storyIDs: [FeedKind: [Int]]
        var items: [Int: Item]
        var storyIDsError: HNError?
        var itemRequestCounts: [Int: Int] = [:]
    }

    private let state: Mutex<State>

    init(storyIDs: [FeedKind: [Int]] = [:], items: [Item] = [], storyIDsError: HNError? = nil) {
        let itemsByID = Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { _, last in last })
        state = Mutex(State(storyIDs: storyIDs, items: itemsByID, storyIDsError: storyIDsError))
    }

    func storyIDs(for feed: FeedKind) async throws(HNError) -> [Int] {
        let (ids, error) = state.withLock { ($0.storyIDs[feed] ?? [], $0.storyIDsError) }
        if let error {
            throw error
        }
        return ids
    }

    func item(id: Int) async throws(HNError) -> Item {
        let item = state.withLock { state in
            state.itemRequestCounts[id, default: 0] += 1
            return state.items[id]
        }
        guard let item else {
            throw .notFound
        }
        return item
    }

    /// How many times ``item(id:)`` was called for `id`.
    func requestCount(forItem id: Int) -> Int {
        state.withLock { $0.itemRequestCounts[id, default: 0] }
    }
}

extension Item {
    /// A story fixture with a predictable title.
    static func story(_ id: Int, kids: [Int]? = nil) -> Item {
        Item(id: id, by: "user\(id)", time: 1_700_000_000, type: "story", title: "Story \(id)", kids: kids)
    }
}
