//
//  EventStore.swift
//  Time Square
//

import Foundation
import Combine

/// Simple observable object that fetches event information
/// from a handful of hard‑coded sources for Oxford, Ohio.
final class EventStore: ObservableObject {
    @Published var events: [Event] = []
    private var cancellables = Set<AnyCancellable>()

    // MARK: - New Properties for V2
    var categories: [String] {
        ["All", "Music", "Sports", "Food", "Arts", "Community"]
    }
    
    var trendingEvents: [Event] {
        // Just return the first 5 events as trending for now
        Array(events.prefix(5))
    }
    
    var upcomingEvents: [Event] {
        // Return the rest as upcoming
        if events.count > 5 {
            return Array(events.dropFirst(5))
        }
        return events
    }

    init() {
        loadMockData()
        fetchAll()
    }

    /// Load mock data with images for development/demo
    private func loadMockData() {
        let mockEvents = [
            Event(
                title: "Spring Music Festival",
                date: Calendar.current.date(byAdding: .day, value: 5, to: Date()),
                location: "Oxford Commons",
                description: "Enjoy live music from local artists",
                source: "Local Events",
                category: "Music",
                imageURL: URL(string: "https://images.unsplash.com/photo-1459749411175-04bf5292ceea?w=400&h=300&fit=crop"),
                price: "Free"
            ),
            Event(
                title: "Farmers Market",
                date: Calendar.current.date(byAdding: .day, value: 2, to: Date()),
                location: "Uptown Square",
                description: "Fresh produce and local goods",
                source: "Local Events",
                category: "Community",
                imageURL: URL(string: "https://images.unsplash.com/photo-1488459716781-6c0ee0e5af6d?w=400&h=300&fit=crop"),
                price: "Free"
            ),
            Event(
                title: "Football Game: Miami vs. Rivals",
                date: Calendar.current.date(byAdding: .day, value: 10, to: Date()),
                location: "Miami Stadium",
                description: "Cheer on the Redhawks!",
                source: "Sports",
                category: "Sports",
                imageURL: URL(string: "https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=400&h=300&fit=crop"),
                price: "$15"
            ),
            Event(
                title: "Food Truck Festival",
                date: Calendar.current.date(byAdding: .day, value: 7, to: Date()),
                location: "Uptown Park",
                description: "Taste food from around the world",
                source: "Food",
                category: "Food",
                imageURL: URL(string: "https://images.unsplash.com/photo-1555939594-58d7cb561ce1?w=400&h=300&fit=crop"),
                price: "$5-20"
            ),
            Event(
                title: "Art Gallery Opening",
                date: Calendar.current.date(byAdding: .day, value: 3, to: Date()),
                location: "Downtown Art Center",
                description: "Featuring local artists and sculptures",
                source: "Arts",
                category: "Arts",
                imageURL: URL(string: "https://images.unsplash.com/photo-1578926078328-123c695634ce?w=400&h=300&fit=crop"),
                price: "Free"
            ),
            Event(
                title: "Yoga in the Park",
                date: Calendar.current.date(byAdding: .day, value: 1, to: Date()),
                location: "Central Park",
                description: "Morning yoga session for all levels",
                source: "Wellness",
                category: "Community",
                imageURL: URL(string: "https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=400&h=300&fit=crop"),
                price: "Free"
            ),
            Event(
                title: "Concert: Local Band Night",
                date: Calendar.current.date(byAdding: .day, value: 8, to: Date()),
                location: "The Tavern",
                description: "Support local musicians",
                source: "Music",
                category: "Music",
                imageURL: URL(string: "https://images.unsplash.com/photo-1487180144351-b8472da7d491?w=400&h=300&fit=crop"),
                price: "$10"
            ),
            Event(
                title: "Community Coffee & Chat",
                date: Calendar.current.date(byAdding: .day, value: 4, to: Date()),
                location: "Coffee Corner",
                description: "Meet your neighbors and make new friends",
                source: "Community",
                category: "Community",
                imageURL: URL(string: "https://images.unsplash.com/photo-1495474472645-4ceb193603c0?w=400&h=300&fit=crop"),
                price: "Free"
            )
        ]
        
        events.append(contentsOf: mockEvents)
    }

    /// Kick off fetching from every known source.
    func fetchAll() {
        let sources = [
            "https://events.miamioh.edu/api/2/events",
            "https://oxfordcc.org/calendar/",
            "https://allevents.in/oxford",
            "https://kidslinked.com/Home/Vendor/3697/enjoy-oxford"
        ]

        for string in sources {
            guard let url = URL(string: string) else { continue }
            fetch(url: url)
        }
    }

    private func fetch(url: URL) {
        URLSession.shared.dataTaskPublisher(for: url)
            .tryMap { data, response -> Data in
                if let http = response as? HTTPURLResponse, http.statusCode == 200 {
                    return data
                } else {
                    throw URLError(.badServerResponse)
                }
            }
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { completion in
                if case let .failure(error) = completion {
                    print("fetch error for \(url): \(error)")
                }
            }, receiveValue: { [weak self] data in
                self?.parse(data: data, from: url)
            })
            .store(in: &cancellables)
    }

    private func parse(data: Data, from url: URL) {
        if url.host?.contains("miamioh.edu") == true {
            parseMiamiJSON(data)
        } else {
            parseHTML(data, baseURL: url)
        }
    }

    private func parseMiamiJSON(_ data: Data) {
        struct APIResponse: Codable {
            let events: [EventJSON]

            struct EventJSON: Codable {
                let title: String?
                let start: String?
                let location: String?
                let description: String?
                let url: String?
            }
        }

        guard let resp = try? JSONDecoder().decode(APIResponse.self, from: data) else { return }

        let formatter = ISO8601DateFormatter()
        let new = resp.events.compactMap { ev -> Event? in
            let date = ev.start.flatMap(formatter.date)
            let url = ev.url.flatMap(URL.init)
            return Event(title: ev.title ?? "Untitled",
                         date: date,
                         location: ev.location,
                         description: ev.description,
                         url: url,
                         source: "Miami Events API")
        }

        events.append(contentsOf: new)
    }

    private func parseHTML(_ data: Data, baseURL: URL) {
        guard let html = String(data: data, encoding: .utf8) else { return }
        // very naive anchor extraction
        let pattern = "<a[^>]+href=\"([^\"]+)\"[^>]*>([^<]+)</a>"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { return }
        let matches = regex.matches(in: html, options: [], range: NSRange(html.startIndex..., in: html))
        for m in matches {
            if m.numberOfRanges >= 3,
               let hrefRange = Range(m.range(at: 1), in: html),
               let textRange = Range(m.range(at: 2), in: html) {
                let href = String(html[hrefRange])
                let title = String(html[textRange]).trimmingCharacters(in: .whitespacesAndNewlines)
                let fullURL = URL(string: href, relativeTo: baseURL)?.absoluteURL
                let ev = Event(title: title, url: fullURL, source: baseURL.host)
                events.append(ev)
            }
        }
    }
}
