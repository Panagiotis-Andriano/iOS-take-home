import Foundation

final class EventsViewModel {
    private let eventsAPI: EventsAPI

    private(set) var state: EventsScreenState = .loading {
        didSet {
            onStateChange?(state)
        }
    }
    var onStateChange: ((EventsScreenState) -> Void)? 
    init(eventsAPI: EventsAPI = EventsAPI()) {
        self.eventsAPI = eventsAPI
    }

    func load() {
        state = .loading
        Task { [weak self] in
            guard let self else { return }
            do {
                let events = try await self.eventsAPI.fetchEvents()
                if events.isEmpty {
                    self.state = .empty
                } else {
                    self.state = .loaded(events)
                }
            } catch {
                let message = self.makeUserFriendlyMessage(from: error)
                self.state = .error(message: message)
            }
        }
    }

    func retry() {
        load()
    }

    private func makeUserFriendlyMessage(from error: Error) -> String {
        if let apiError = error as? APIError {
            switch apiError {
                case .invalidURL: 
                    return "Invalid URL."
                case .requestEncodingFailed:
                    return "Failed to encode request."
                case .transportError(_):
                    return "Network Error. Please check your internet connection."
                case .serverError(let statusCode):
                    return "Server Error (status \(statusCode))"
                case .invalidResponse:
                    return "Invalid server response."
                case .decodingFailed:
                    return "Failed to read data from server."
            }
        }

        return "Something went wrong. Please try again."
    }
}