import Foundation

struct Event: Identifiable, Codable, Equatable {
    let id: UUID
    let title: String
    let date: Date?
    let location: String?
    let description: String?
    let url: URL?
    let source: String?
    let category: String?
    let imageURL: URL?
    let price: String?

    init(id: UUID = UUID(),
         title: String,
         date: Date? = nil,
         location: String? = nil,
         description: String? = nil,
         url: URL? = nil,
         source: String? = nil,
         category: String? = "General",
         imageURL: URL? = nil,
         price: String? = "Free") {
        self.id = id
        self.title = title
        self.date = date
        self.location = location
        self.description = description
        self.url = url
        self.source = source
        self.category = category
        self.imageURL = imageURL
        self.price = price
    }
}
