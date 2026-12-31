import Testing

@testable import HNReader

struct ItemRepositoryTests {
    @Test func cacheStartsEmpty() async {
        let repository = ItemRepository(client: MockHNClient(items: [.story(1)]))

        #expect(await repository.cachedItem(id: 1) == nil)
    }

    @Test func fetchedItemIsServedFromCache() async throws {
        let client = MockHNClient(items: [.story(1)])
        let repository = ItemRepository(client: client)

        let first = try await repository.item(id: 1)
        let second = try await repository.item(id: 1)

        #expect(first == second)
        #expect(await repository.cachedItem(id: 1) == first)
        #expect(client.requestCount(forItem: 1) == 1)
    }

    @Test func missingItemThrowsNotFound() async {
        let repository = ItemRepository(client: MockHNClient())

        await #expect(throws: HNError.notFound) {
            try await repository.item(id: 42)
        }
    }

    @Test func itemsPreservesRequestedOrder() async throws {
        let repository = ItemRepository(client: MockHNClient(items: [.story(1), .story(2), .story(3)]))

        let items = try await repository.items(ids: [3, 1, 2])

        #expect(items.map(\.id) == [3, 1, 2])
    }
}
