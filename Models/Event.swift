import Foundation

struct Event: Equatable, Hashable {
    let id: String
    let name: String
    let description: String
    let imageURL: URL?
}