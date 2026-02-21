//
//  Difficulty.swift
//  DF864b
//

import Foundation

enum Difficulty: String, Codable, CaseIterable {
    case calm
    case standard
    case intense

    var displayName: String {
        switch self {
        case .calm: return "Calm"
        case .standard: return "Standard"
        case .intense: return "Intense"
        }
    }

    var speedMultiplier: CGFloat {
        switch self {
        case .calm: return 0.7
        case .standard: return 1.0
        case .intense: return 1.4
        }
    }

    var enemyRateMultiplier: CGFloat {
        switch self {
        case .calm: return 0.6
        case .standard: return 1.0
        case .intense: return 1.5
        }
    }

    var obstacleRateMultiplier: CGFloat {
        switch self {
        case .calm: return 0.6
        case .standard: return 1.0
        case .intense: return 1.3
        }
    }
}
