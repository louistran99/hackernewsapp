import Foundation
import Observation

/// A comment placed in the flattened thread, with its nesting depth (0 for a top-level reply).
struct CommentNode: Identifiable, Hashable, Sendable {
    let item: Item
    let depth: Int

    var id: Int { item.id }
}

/// Loads a story's comment thread and flattens it, depth first, for display in a list.
@MainActor
@Observable
final class CommentsViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded
        case failed(HNError)
    }

    let story: Item
    private(set) var state: State = .idle
    private(set) var comments: [CommentNode] = []

    @ObservationIgnored private let repository: ItemRepository

    init(story: Item, repository: ItemRepository) {
        self.story = story
        self.repository = repository
    }

    func load() async {
        switch state {
        case .idle, .failed: break
        case .loading, .loaded: return
        }

        state = .loading
        do {
            // TODO: Walk `kids` recursively (depth first, breadth fetched concurrently) so that replies appear under
            // their parents with increasing depth. Only top-level comments are loaded for now.
            let topLevel = try await repository.items(ids: story.kids ?? [])
            comments = topLevel.filter(\.isVisible).map { CommentNode(item: $0, depth: 0) }
            state = .loaded
        } catch {
            state = .failed(error)
        }
    }
}
