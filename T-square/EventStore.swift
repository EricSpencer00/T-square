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

    init() {
        fetchAll()
    }

    /// Kick off fetching from every known source.
    func fetchAll() {
        events.removeAll()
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
