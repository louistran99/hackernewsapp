import SwiftUI

/// The paginated list of stories. Tapping a story opens its comments.
struct FeedView: View {
    @State private var viewModel: FeedViewModel
    private let repository: ItemRepository

    init(feed: FeedKind = .top, repository: ItemRepository) {
        self.repository = repository
        _viewModel = State(initialValue: FeedViewModel(feed: feed, repository: repository))
    }

    var body: some View {
        content
            .navigationTitle(viewModel.feed.title)
            .navigationDestination(for: Item.self) { story in
                CommentsView(story: story, repository: repository)
            }
            .task { await viewModel.loadInitial() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
                .controlSize(.large)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let error):
            ContentUnavailableView {
                Label("Couldn't Load Stories", systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.localizedDescription)
            } actions: {
                Button("Try Again") {
                    Task { await viewModel.loadInitial() }
                }
                .buttonStyle(.borderedProminent)
            }
        case .loaded, .loadingMore, .exhausted:
            if viewModel.stories.isEmpty {
                ContentUnavailableView("No Stories", systemImage: "newspaper")
            } else {
                storyList
            }
        }
    }

    private var storyList: some View {
        List {
            ForEach(viewModel.stories) { story in
                NavigationLink(value: story) {
                    StoryRow(story: story)
                }
                .onAppear {
                    if story.id == viewModel.stories.last?.id {
                        Task { await viewModel.loadNextPage() }
                    }
                }
            }

            if viewModel.state == .loadingMore {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .refreshable { await viewModel.refresh() }
    }
}

#Preview {
    NavigationStack {
        FeedView(repository: ItemRepository(client: LiveHNClient()))
    }
}
