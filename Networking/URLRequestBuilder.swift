import Foundation

struct URLRequestBuilder {
    static func makePOSTRequest<T: Encodable>(urlString: String, body: T) throws -> URLRequest {
        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let data = try JSONEncoder().encode(body)
            request.httpBody = data
            return request
        } catch {
            throw APIError.requestEncodingFailed
        }
    }
}