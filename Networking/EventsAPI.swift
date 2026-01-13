import Foundation

final class EventsAPI {

    private let httpClient: HTTPClient
    private let decoder: JSONDecoder

    init(httpClient: HTTPClient = URLSessionHTTPClient(), decoder: JSONDecoder = JSONDecoder()) {
        self.httpCLient = httpCLient
        self.decoder = decoder
    }

    func fetchEvents(requestModel: EventsListRequest = EventsListRequest()) async throws -> [Event] {
        let urlString = Endpoint.eventsListURLString

        let request = try URLRequestBuilder.makePOSTRequest(urlString: urlString, body: requestModel)
        let (data, httpResponse) = try await httpClient.perform(request)
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(statusCode: httpResponse.statusCode)
        }

        do {
            if let wrapped = try? decoder.decode(EventsListResponseDTO.self, from: data) {
                return wrapped.events.map { $0.toDomain() }
            }

            let direct = try decoder.decode([EventDTO].self, from: data) 
            return direct.map { $0.toDomain() }
        } catch {
            throw APIError.decodingFailed
        }
    }
}