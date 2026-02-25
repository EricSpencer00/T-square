//
//  ContentView.swift
//  T-square
//
//  Created by Eric on 2/25/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = EventStore()
    @AppStorage("community") private var community: String = "oxford"
    
    var body: some View {
        NavigationView {
            if store.events.isEmpty {
                VStack(spacing: 12) {
                    Text("No events found yet.")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Button("Reload") {
                        store.fetchAll()
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 6)
                    .background(Color.miamiRed)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(store.events) { event in
                    NavigationLink(destination: EventDetailView(event: event)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.title)
                                .font(.headline)
                                .foregroundColor(.primary)
                            if let date = event.date {
                                Text(date, style: .date)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            if let location = event.location {
                                Text(location)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 6)
                        .listRowBackground(Color.miamiGray)
                    }
                }
                .listStyle(.plain)
                .navigationTitle("Time Square – \(community.capitalized)")
                .toolbar {
                    Button(action: { store.fetchAll() }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
                Text("Select an event")
                    .font(.largeTitle)
                    .foregroundColor(.secondary)
            }
        }
        .tint(Color.miamiRed)
    }
    
    struct ContentView_Previews: PreviewProvider {
        static var previews: some View {
            ContentView()
        }
    }
}
