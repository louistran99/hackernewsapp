import SwiftUI

/// A story's header and its comment thread, indented by depth.
struct CommentsView: View {
    @State private var viewModel: CommentsViewModel

    init(story: Item, repository: ItemRepository) {
        _viewModel = State(initialValue: CommentsViewModel(story: story, repository: repository))
    }

    var body: some View {
        List {
            Section {
                StoryHeader(story: viewModel.story)
            }

            Section {
                thread
            }
        }
        .listStyle(.plain)
        .navigationTitle("Comments")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
    }

    @ViewBuilder
    private var thread: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity)
                .listRowSeparator(.hidden)
        case .failed(let error):
            ContentUnavailableView {
                Label("Couldn't Load Comments", systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.localizedDescription)
            } actions: {
                Button("Try Again") {
                    Task { await viewModel.load() }
                }
                .buttonStyle(.borderedProminent)
            }
            .listRowSeparator(.hidden)
        case .loaded where viewModel.comments.isEmpty:
            ContentUnavailableView("No Comments Yet", systemImage: "bubble.left.and.bubble.right")
                .listRowSeparator(.hidden)
        case .loaded:
            ForEach(viewModel.comments) { node in
                CommentRow(node: node)
            }
        }
    }
}

private struct StoryHeader: View {
    let story: Item

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let url = story.linkURL {
                Link(destination: url) {
                    Text(story.title ?? "Untitled")
                        .font(.title3.weight(.semibold))
                        .multilineTextAlignment(.leading)
                }
            } else {
                Text(story.title ?? "Untitled")
                    .font(.title3.weight(.semibold))
            }

            if let host = story.host {
                Text(host)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if let text = story.text {
                Text(HTMLText.plain(text))
                    .font(.body)
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct CommentRow: View {
    static let indentPerLevel: CGFloat = 14

    let node: CommentNode

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text(node.item.by ?? "unknown")
                    .font(.subheadline.weight(.semibold))
                if let date = node.item.date {
                    Text(date, format: .relative(presentation: .named))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Text(HTMLText.plain(node.item.text ?? ""))
                .font(.callout)
                .textSelection(.enabled)
        }
        .padding(.vertical, 4)
        .padding(.leading, CGFloat(node.depth) * Self.indentPerLevel)
    }
}

/// A light conversion of the HTML subset the HN API emits into plain text.
private enum HTMLText {
    // TODO: Render links, italics and `<pre><code>` blocks as an `AttributedString` instead of dropping them.
    static func plain(_ html: String) -> String {
        var text = html.replacingOccurrences(of: "<p>", with: "\n\n")
        text = text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        let entities = [
            "&quot;": "\"", "&#x27;": "'", "&#39;": "'", "&#x2F;": "/", "&lt;": "<", "&gt;": ">", "&nbsp;": " ",
        ]
        for (entity, character) in entities {
            text = text.replacingOccurrences(of: entity, with: character)
        }
        // `&amp;` last, so that an escaped entity such as `&amp;lt;` stays `&lt;`.
        return text.replacingOccurrences(of: "&amp;", with: "&")
    }
}

#Preview {
    NavigationStack {
        CommentsView(
            story: Item(
                id: 8_863,
                by: "dhouston",
                title: "My YC app: Dropbox - Throw away your USB drive",
                url: "http://www.getdropbox.com/u/2/screencast.html",
                descendants: 71,
                kids: [8_952, 9_224, 8_917]
            ),
            repository: ItemRepository(client: LiveHNClient())
        )
    }
}
