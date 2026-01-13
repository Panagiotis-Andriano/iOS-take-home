import Foundation

struct EventsListRequest: Encodable {
    let rowsPerPage: Int
    let page: Int
    let lat: Double
    let long: Double
    let categoryId: Int?
    let search: String

    init(
        rowsPerPage: Int = 100,
        page: Int = 1,
        lat: Double = 0.0,
        long: Double = 0.0,
        categoryId: Int? = nil,
        search: String = ""
    ) {
        self.rowsPerPage = rowsPerPage
        self.page = page
        self.lat = lat
        self.long = long
        self.categoryId = categoryId
        self.search = search
    }
}
