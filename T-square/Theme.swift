//
//  Theme.swift
//  Time Square
//

import SwiftUI

extension Color {
    /// Miami University crimson-ish red
    static let miamiRed = Color(red: 204/255, green: 0, blue: 0)
    static let miamiGray = Color(white: 0.95)
}

extension Font {
    static func brutalistTitle() -> Font {
        .system(size: 28, weight: .heavy, design: .rounded)
    }
}
