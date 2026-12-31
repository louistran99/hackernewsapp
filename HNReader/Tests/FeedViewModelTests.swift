import Testing

@testable import HNReader

@MainActor
struct FeedViewModelTests {
    @Test func startsIdleWithNoStories() {
        let viewModel = FeedViewModel(repository: ItemRepository(client: MockHNClient()))

        #expect(viewModel.state == .idle)
        #expect(viewModel.stories.isEmpty)
    }

    @Test func loadInitialShowsAllStoriesWhenFeedFitsInOnePage() async {
        let client = MockHNClient(storyIDs: [.top: [1, 2, 3]], items: [.story(1), .story(2), .story(3)])
        let viewModel = FeedViewModel(repository: ItemRepository(client: client))

        await viewModel.loadInitial()

        #expect(viewModel.stories.map(\.id) == [1, 2, 3])
        #expect(viewModel.state == .exhausted)
    }

    @Test func loadInitialLoadsOnlyFirstPageOfLongFeed() async {
        let ids = Array(1...(FeedViewModel.pageSize + 5))
        let client = MockHNClient(storyIDs: [.top: ids], items: ids.map { .story($0) })
        let viewModel = FeedViewModel(repository: ItemRepository(client: client))

        await viewModel.loadInitial()

        #expect(viewModel.stories.map(\.id) == Array(ids.prefix(FeedViewModel.pageSize)))
        #expect(viewModel.state == .loaded)
    }

    @Test func loadInitialFailureMovesToFailed() async {
        let client = MockHNClient(storyIDsError: .transport(.notConnectedToInternet))
        let viewModel = FeedViewModel(repository: ItemRepository(client: client))

        await viewModel.loadInitial()

        #expect(viewModel.state == .failed(.transport(.notConnectedToInternet)))
        #expect(viewModel.stories.isEmpty)
    }
}
