import Foundation

/// A Hacker News item: a story, comment, job, poll or poll option.
///
/// Only `id` is guaranteed by the API. Every other field may be missing, for example on deleted items, so all of
/// them are optional.
struct Item: Codable, Sendable, Identifiable, Hashable {
    let id: Int
    let by: String?
    /// Creation time, in seconds since 1970.
    let time: Int?
    /// One of `job`, `story`, `comment`, `poll` or `pollopt`.
    let type: String?
    let title: String?
    /// Kept as a string: some submitted URLs are not valid `URL` values, and one bad link must not fail the decode.
    let url: String?
    /// HTML body of a comment, Ask HN or job post.
    let text: String?
    let score: Int?
    /// Total number of comments on a story or poll.
    let descendants: Int?
    /// IDs of direct child comments, in ranked order.
    let kids: [Int]?
    let parent: Int?
    let deleted: Bool?
    let dead: Bool?

    init(
        id: Int,
        by: String? = nil,
        time: Int? = nil,
        type: String? = nil,
        title: String? = nil,
        url: String? = nil,
        text: String? = nil,
        score: Int? = nil,
        descendants: Int? = nil,
        kids: [Int]? = nil,
        parent: Int? = nil,
        deleted: Bool? = nil,
        dead: Bool? = nil
    ) {
        self.id = id
        self.by = by
        self.time = time
        self.type = type
        self.title = title
        self.url = url
        self.text = text
        self.score = score
        self.descendants = descendants
        self.kids = kids
        self.parent = parent
        self.deleted = deleted
        self.dead = dead
    }
}

extension Item {
    var date: Date? {
        time.map { Date(timeIntervalSince1970: TimeInterval($0)) }
    }

    var linkURL: URL? {
        url.flatMap(URL.init(string:))
    }

    /// The link's host without a leading `www.`, e.g. `github.com`.
    var host: String? {
        guard let host = linkURL?.host() else { return nil }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    /// Deleted and dead (flagged) items carry no useful content.
    var isVisible: Bool {
        deleted != true && dead != true
    }
}
