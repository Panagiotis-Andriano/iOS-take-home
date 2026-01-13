import Foundation

struct EventDTO: Decodable {
    let id: String?
    let name: String?
    let description: String?
    let imageURLString: String?

    private enum CodingKeys: String, CodingKey {
        case id
        case eventId
        case uuid

        case name
        case title

        case description
        case details
        case summary

        case image
        case imageURL
        case imageUrl
        case picture
        case pictureUrl
        case photoUrl
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        self.id = EventDTO.firstNonEmptyString(from: c, keys: [.id, .eventId, .uuid])
        self.name = EventDTO.firstNonEmptyString(from: c, keys: [.name, .title])
        self.description = EventDTO.firstNonEmptyString(from: c, keys: [.description, .details, .summary])
        self.imageURLString = EventDTO.firstNonEmptyString(from: c, keys: [.image, .imageURL, .imageUrl, .picture, .pictureUrl, .photoUrl])
    }

    private static func firstNonEmptyString(
        from container: KeyedDecodingContainer<CodingKeys>,
        keys: [CodingKeys]
    ) -> String? {
        for key in keys {
            if let value = try? container.decodeIfPresent(String.self, forKey: key) {
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { return trimmed }
            }
        }
        return nil
    }
}

struct EventsListResponseDTO: Decodable {
    let events: [EventDTO]

    private enum CodingKeys: String, CodingKey {
        case events
        case data 
        case items
        case result
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        if let events = try? c.decode([EventDTO].self, forKey: .events) {
            self.events = events
            return
        }
        if let events = try? c.decode([EventDTO].self, forKey: .data) {
            self.events = events
            return
        }
        if let events = try? c.decode([EventDTO].self, forKey: .items) {
            self.events = events
            return
        }
        if let events = try? c.decode([EventDTO].self, forKey: .result) {
            self.events = events
            return
        }
        self.events = []
    }
}

extension EventDTO {
    func toDomain() -> Event {
        let safeId: String = {
            if let id = self.id, !id.isEmpty { return id }
            let n = (name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let d = (description ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            return "\(n)|\(d)"
        }()

        let safeName = (name?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 } ?? "Untitled Event"
        let safeDescription = (description?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 } ?? "No description available"
        let url: URL? = {
            guard let s = imageURLString?.trimmingCharacters(in: .whitespacesAndNewlines), 
                !s.isEmpty
            else { return nil }
            return URL(string: s) 
        }()

        return Event(
            id: safeId,
            name: safeName,
            description: safeDescription,
            imageURL: url
        )
    }
}