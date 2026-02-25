//
//  EventDetailView.swift
//  Time Square
//

import SwiftUI

struct EventDetailView: View {
    let event: Event
    @State private var showingShare = false
    @State private var shareItems: [Any] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(event.title)
                    .font(.largeTitle)
                    .bold()
                    .multilineTextAlignment(.center)

                if let date = event.date {
                    Text(date.formatted(.dateTime.month().day().hour().minute()))
                        .font(.title3)
                        .foregroundColor(.secondary)
                }

                if let location = event.location {
                    Text(location)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }

                if let description = event.description {
                    Text(description)
                        .font(.body)
                        .padding(.top, 8)
                }

                Spacer()
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .padding()
        }
        .navigationTitle("Details")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: share) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $showingShare) {
            ActivityView(activityItems: shareItems)
        }
    }

    private func share() {
        // render a quick image of the event info
        let snapshot = shareSnapshot
        let renderer = ImageRenderer(content: snapshot)
        if let img = renderer.uiImage {
            shareItems = [img, shareText]
            showingShare = true
        } else {
            shareItems = [shareText]
            showingShare = true
        }
    }

    private var shareText: String {
        var t = "Check this out: \(event.title)"
        if let url = event.url {
            t += "\n\(url.absoluteString)"
        }
        return t
    }

    private var shareSnapshot: some View {
        VStack(spacing: 8) {
            Text(event.title)
                .font(.title2)
                .bold()
                .multilineTextAlignment(.center)
                .padding()
            if let date = event.date {
                Text(date.formatted(.dateTime.month().day().hour().minute()))
                    .font(.subheadline)
            }
            if let location = event.location {
                Text(location)
                    .font(.subheadline)
            }
        }
        .padding()
        .background(Color.white)
    }
}

// wrapper for UIActivityViewController
struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
