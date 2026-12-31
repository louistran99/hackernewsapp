import Foundation

/// Raw access to the Hacker News API, with no caching.
protocol HNClient: Sendable {
    /// The IDs of the stories in `feed`, in ranked order.
    func storyIDs(for feed: FeedKind) async throws(HNError) -> [Int]

    /// The item with `id`. Throws ``HNError/notFound`` when the API returns `null`.
    func item(id: Int) async throws(HNError) -> Item
}

/// The ``HNClient`` that talks to the production API over `URLSession`.
struct LiveHNClient: HNClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func storyIDs(for feed: FeedKind) async throws(HNError) -> [Int] {
        try await fetch([Int].self, from: .stories(feed))
    }

    func item(id: Int) async throws(HNError) -> Item {
        // The API answers `null` for IDs that do not exist.
        guard let item = try await fetch(Item?.self, from: .item(id)) else {
            throw .notFound
        }
        return item
    }

    private func fetch<Value: Decodable>(_ type: Value.Type, from endpoint: Endpoint) async throws(HNError) -> Value {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: endpoint.url)
        } catch let error as URLError {
            throw .transport(error.code)
        } catch is CancellationError {
            throw .transport(.cancelled)
        } catch {
            throw .transport(.unknown)
        }

        guard let http = response as? HTTPURLResponse else {
            throw .invalidResponse(statusCode: nil)
        }
        guard (200..<300).contains(http.statusCode) else {
            throw .invalidResponse(statusCode: http.statusCode)
        }

        do {
            return try JSONDecoder().decode(Value.self, from: data)
        } catch {
            throw .decoding
        }
    }
}
