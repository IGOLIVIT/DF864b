//
//  LevelConfig.swift
//  DF864b
//

import Foundation

struct LevelConfig: Identifiable, Hashable {
    let id: String
    let route: Route
    let index: Int
    let targetDistance: Int
    let enemyTarget: Int
    let baseSpeed: CGFloat
    let obstacleRate: CGFloat
    let rewardFragments: Int

    static func == (l: LevelConfig, r: LevelConfig) -> Bool { l.id == r.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    var displayTitle: String {
        "Level \(index + 1)"
    }
}

enum Route: String, Codable, CaseIterable {
    case asphaltNeon = "A"
    case signalStorm = "B"
    case overheatRun = "C"

    var displayName: String {
        switch self {
        case .asphaltNeon: return "Asphalt Neon"
        case .signalStorm: return "Signal Storm"
        case .overheatRun: return "Overheat Run"
        }
    }

    var levelCount: Int { 6 }
}

enum LevelID: Hashable {
    case level(route: Route, index: Int)
}

extension LevelID {
    var id: String {
        switch self {
        case .level(let route, let index): return "\(route.rawValue)_\(index)"
        }
    }
}
