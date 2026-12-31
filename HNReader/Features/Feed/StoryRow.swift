import SwiftUI

/// One story in the feed: its title, link host and a metadata line.
struct StoryRow: View {
    let story: Item

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(story.title ?? "Untitled")
                .font(.headline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)

            if let host = story.host {
                Text(host)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            metadata
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private var metadata: some View {
        HStack(spacing: 12) {
            Metric(value: story.score ?? 0, systemImage: "arrow.up")
                .accessibilityLabel("\(story.score ?? 0) points")
            Metric(value: story.descendants ?? 0, systemImage: "bubble.left")
                .accessibilityLabel("\(story.descendants ?? 0) comments")
            if let by = story.by {
                Text(by)
            }
            if let date = story.date {
                Text(date, format: .relative(presentation: .named))
            }
        }
    }
}

/// An icon tightly paired with a count. `Label`'s default spacing is too loose for an inline metadata line.
private struct Metric: View {
    let value: Int
    let systemImage: String

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: systemImage)
                .imageScale(.small)
            Text(value, format: .number)
        }
    }
}

#Preview {
    List {
        StoryRow(
            story: Item(
                id: 1,
                by: "pg",
                time: Int(Date.now.addingTimeInterval(-3_600).timeIntervalSince1970),
                type: "story",
                title: "Show HN: A minimal Hacker News reader written in SwiftUI with strict concurrency",
                url: "https://www.example.com/hn-reader",
                score: 412,
                descendants: 128
            )
        )
        StoryRow(story: Item(id: 2, title: "Ask HN: What are you working on?", score: 37, descendants: 5))
    }
}
