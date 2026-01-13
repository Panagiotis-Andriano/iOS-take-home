import Foundation

enum APIError: Error, Equatable {
    case invalidURL
    case requestEncodingFailed
    case transportError(String)
    case serverError(statusCode: Int)
    case invalidResponse
    case decodingFailed
}