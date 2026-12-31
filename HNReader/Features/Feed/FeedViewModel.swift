import Foundation
import Observation

/// Drives the paginated story feed.
///
/// State machine:
/// ```
/// idle ──loadInitial──▶ loading ──▶ loaded ◀──▶ loadingMore
///  ▲                       │           │
///  └──── failed ◀──────────┘           └──▶ exhausted
/// ```
@MainActor
@Observable
final class FeedViewModel {
    enum State: Equatable {
        case idle
        case loading
        /// At least one page is shown and more stories remain.
        case loaded
        case loadingMore
        case failed(HNError)
        /// Every story in the feed is shown.
        case exhausted
    }

    static let pageSize = 30

    let feed: FeedKind
    private(set) var state: State = .idle
    private(set) var stories: [Item] = []

    @ObservationIgnored private let repository: ItemRepository
    @ObservationIgnored private var storyIDs: [Int] = []

    init(feed: FeedKind = .top, repository: ItemRepository) {
        self.feed = feed
        self.repository = repository
    }

    /// Loads the feed's IDs and its first page. Does nothing unless idle or failed, so it is safe to call from
    /// `.task` on every appearance and from a retry button.
    func loadInitial() async {
        switch state {
        case .idle, .failed: break
        case .loading, .loaded, .loadingMore, .exhausted: return
        }

        state = .loading
        do {
            storyIDs = try await repository.storyIDs(for: feed)
            stories = try await repository.items(ids: Array(storyIDs.prefix(Self.pageSize)))
            state = stories.count < storyIDs.count ? .loaded : .exhausted
        } catch {
            state = .failed(error)
        }
    }

    /// Appends the next page of stories.
    func loadNextPage() async {
        // TODO: Guard on `.loaded`, move to `.loadingMore`, fetch the next `pageSize` IDs, append them, then settle
        // on `.loaded` or `.exhausted`. A page failure should keep the stories already shown.
    }

    /// Pull to refresh: refetches the IDs and restarts from the first page.
    func refresh() async {
        // TODO: Reload without clearing `stories` first, so the list does not flash empty.
    }
}
