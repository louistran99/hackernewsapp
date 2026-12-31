import Foundation

/// Every failure the networking and data layers can report.
enum HNError: Error, Equatable, Sendable {
    /// The request never produced a response, e.g. no connectivity or a timeout.
    case transport(URLError.Code)
    /// The server answered with something other than a 2xx HTTP response. `nil` means a non-HTTP response.
    case invalidResponse(statusCode: Int?)
    /// The response body did not match the expected shape.
    case decoding
    /// The API returned `null` for the requested item.
    case notFound
}

extension HNError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .transport(.notConnectedToInternet):
            "You appear to be offline."
        case .transport(.timedOut):
            "The request timed out."
        case .transport:
            "Hacker News could not be reached."
        case .invalidResponse(let statusCode?):
            "Hacker News returned an unexpected response (\(statusCode))."
        case .invalidResponse(nil):
            "Hacker News returned an unexpected response."
        case .decoding:
            "The response from Hacker News could not be read."
        case .notFound:
            "This item no longer exists."
        }
    }
}
