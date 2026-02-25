//
//  T_squareApp.swift
//  T-square
//
//  Created by Eric on 2/25/26.
//

import SwiftUI

@main
struct TimeSquareApp: App {
    @StateObject private var store = EventStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
