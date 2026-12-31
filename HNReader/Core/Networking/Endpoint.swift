import Foundation

/// A story list that the Hacker News API publishes.
enum FeedKind: String, CaseIterable, Sendable {
    case top
    case new
    case best

    var title: String {
        switch self {
        case .top: "Top Stories"
        case .new: "New Stories"
        case .best: "Best Stories"
        }
    }
}

/// A resource of the Hacker News Firebase API (https://github.com/HackerNews/API).
enum Endpoint: Equatable, Sendable {
    case stories(FeedKind)
    case item(Int)

    static let baseURL = URL(string: "https://hacker-news.firebaseio.com/v0/")!

    var path: String {
        switch self {
        case .stories(let feed): "\(feed.rawValue)stories.json"
        case .item(let id): "item/\(id).json"
        }
    }

    var url: URL {
        Self.baseURL.appending(path: path)
    }
}
