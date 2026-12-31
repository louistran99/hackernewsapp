import Foundation

/// The app's single source of items. It sits in front of an ``HNClient`` and caches what it fetches.
actor ItemRepository {
    private let client: any HNClient
    private var cache: [Int: Item] = [:]
    /// Requests that have started but not finished, so that concurrent callers asking for the same ID can share one.
    private var inFlight: [Int: Task<Item, any Error>] = [:]

    init(client: any HNClient) {
        self.client = client
    }

    /// The IDs of the stories in `feed`. Never cached: rankings change minute to minute.
    func storyIDs(for feed: FeedKind) async throws(HNError) -> [Int] {
        try await client.storyIDs(for: feed)
    }

    /// The item with `id`, if it has already been fetched.
    func cachedItem(id: Int) -> Item? {
        cache[id]
    }

    /// The item with `id`, from the cache when possible.
    func item(id: Int) async throws(HNError) -> Item {
        if let cached = cache[id] {
            return cached
        }
        // TODO: Dedupe concurrent requests for the same ID through `inFlight`, re-checking the cache after the
        // suspension point because the actor is reentrant.
        let item = try await client.item(id: id)
        cache[id] = item
        return item
    }

    /// The items with `ids`, in the same order.
    func items(ids: [Int]) async throws(HNError) -> [Item] {
        // TODO: Fetch concurrently with a task group, preserving order, and decide whether one missing item should
        // fail the whole batch or be skipped.
        var items: [Item] = []
        items.reserveCapacity(ids.count)
        for id in ids {
            items.append(try await item(id: id))
        }
        return items
    }
}
