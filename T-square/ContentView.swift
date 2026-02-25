import SwiftUI

struct ContentView: View {
    @AppStorage("hasJoinedCommunity") private var hasJoinedCommunity: Bool = false
    @StateObject private var store = EventStore()

    var body: some View {
        Group {
            if hasJoinedCommunity {
                MainTabView()
                    .environmentObject(store)
            } else {
                OnboardingView()
            }
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            Text("Search")
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
            Text("Saved")
                .tabItem {
                    Label("Saved", systemImage: "bookmark.fill")
                }
        }
        .accentColor(.miamiRed)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

// MARK: - OnboardingView
struct OnboardingView: View {
    @AppStorage("hasJoinedCommunity") private var hasJoinedCommunity: Bool = false
    @AppStorage("community") private var community: String = ""

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("Welcome to Town Square")
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text("Select your community to get started.")
                .font(.body)
                .foregroundColor(.secondary)
            
            Button(action: {
                community = "Oxford, OH"
                hasJoinedCommunity = true
            }) {
                Text("Join Oxford, OH")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.miamiRed)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

// MARK: - HomeView
struct HomeView: View {
    @EnvironmentObject var store: EventStore
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Categories
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(store.categories, id: \.self) { category in
                                Text(category)
                                    .font(.subheadline)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(20)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Trending Events (DoorDash style horizontal scroll)
                    VStack(alignment: .leading) {
                        Text("Trending Now")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(store.trendingEvents) { event in
                                    NavigationLink(destination: EventDetailView(event: event)) {
                                        EventCard(event: event)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Upcoming Events (Vertical list)
                    VStack(alignment: .leading) {
                        Text("Upcoming Events")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        LazyVStack(spacing: 15) {
                            ForEach(store.upcomingEvents) { event in
                                NavigationLink(destination: EventDetailView(event: event)) {
                                    EventRow(event: event)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Town Square")
        }
    }
}

// MARK: - EventCard & EventRow
struct EventCard: View {
    let event: Event
    
    var body: some View {
        VStack(alignment: .leading) {
            if let url = event.imageURL {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 250, height: 150)
                .cornerRadius(12)
            } else {
                Color.gray.opacity(0.3)
                    .frame(width: 250, height: 150)
                    .cornerRadius(12)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            
            Text(event.title)
                .font(.headline)
                .lineLimit(1)
            
            Text(event.date?.formatted(date: .abbreviated, time: .shortened) ?? "TBD")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(width: 250)
    }
}

struct EventRow: View {
    let event: Event
    
    var body: some View {
        HStack(spacing: 15) {
            if let url = event.imageURL {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.3)
                }
                .frame(width: 80, height: 80)
                .cornerRadius(8)
            } else {
                Color.gray.opacity(0.3)
                    .frame(width: 80, height: 80)
                    .cornerRadius(8)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(event.title)
                    .font(.headline)
                    .lineLimit(2)
                
                Text(event.date?.formatted(date: .abbreviated, time: .shortened) ?? "TBD")
                    .font(.subheadline)
                    .foregroundColor(.miamiRed)
                
                Text(event.location ?? "Oxford, OH")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
        }
    }
}
