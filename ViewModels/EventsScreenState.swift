import Foundation

enum EventsScreenState: Equatable {
    case loading
    case loaded([Event])
    case empty
    case error(message: String)
    var events: [Event] {
        if case let .loaded(events) = self { return events }
        return []
    }
    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
}