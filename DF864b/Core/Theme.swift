//
//  Theme.swift
//  DF864b
//

import SwiftUI

enum Theme {
    enum Color {
        static let primaryBackground = SwiftUI.Color("PrimaryBackground")
        static let surfaceCard = SwiftUI.Color("SurfaceCard")
        static let accentHazard = SwiftUI.Color("AccentHazard")
        static let accentHeat = SwiftUI.Color("AccentHeat")
        static let textPrimary = SwiftUI.Color("TextPrimary")
        static let textSecondary = SwiftUI.Color("TextSecondary")
        static let dividerStroke = SwiftUI.Color("DividerStroke")
    }

    enum Font {
        static func title2() -> SwiftUI.Font { .title2.weight(.semibold) }
        static func title3() -> SwiftUI.Font { .title3.weight(.semibold) }
        static func body() -> SwiftUI.Font { .body }
        static func caption() -> SwiftUI.Font { .caption }
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
    }

    static let minTapTarget: CGFloat = 44
}
