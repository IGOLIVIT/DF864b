//
//  LevelData.swift
//  DF864b
//

import Foundation

enum LevelData {
    static let allLevels: [LevelConfig] = {
        var out: [LevelConfig] = []
        for (route, count) in [(Route.asphaltNeon, 6), (Route.signalStorm, 6), (Route.overheatRun, 6)] {
            for i in 0..<count {
                let config = configFor(route: route, index: i)
                out.append(config)
            }
        }
        return out
    }()

    private static func configFor(route: Route, index: Int) -> LevelConfig {
        let base: (distance: Int, enemies: Int, speed: CGFloat, obstacleRate: CGFloat, reward: Int)
        switch route {
        case .asphaltNeon:
            let table: [(Int, Int, CGFloat, CGFloat, Int)] = [
                (400, 8, 120, 0.4, 5),
                (550, 12, 130, 0.5, 6),
                (700, 16, 140, 0.55, 7),
                (850, 20, 150, 0.6, 8),
                (1000, 24, 160, 0.65, 10),
                (1200, 28, 170, 0.7, 12)
            ]
            let t = table[index]
            base = (t.0, t.1, t.2, t.3, t.4)
        case .signalStorm:
            let table: [(Int, Int, CGFloat, CGFloat, Int)] = [
                (500, 14, 150, 0.55, 7),
                (650, 18, 160, 0.6, 8),
                (800, 22, 170, 0.65, 9),
                (950, 26, 180, 0.7, 10),
                (1100, 30, 190, 0.75, 12),
                (1300, 35, 200, 0.8, 14)
            ]
            let t = table[index]
            base = (t.0, t.1, t.2, t.3, t.4)
        case .overheatRun:
            let table: [(Int, Int, CGFloat, CGFloat, Int)] = [
                (600, 20, 170, 0.65, 9),
                (750, 24, 180, 0.7, 10),
                (900, 28, 190, 0.75, 11),
                (1050, 32, 200, 0.8, 12),
                (1200, 36, 210, 0.85, 14),
                (1400, 42, 220, 0.9, 16)
            ]
            let t = table[index]
            base = (t.0, t.1, t.2, t.3, t.4)
        }
        return LevelConfig(
            id: "\(route.rawValue)_\(index)",
            route: route,
            index: index,
            targetDistance: base.distance,
            enemyTarget: base.enemies,
            baseSpeed: base.speed,
            obstacleRate: base.obstacleRate,
            rewardFragments: base.reward
        )
    }

    static func level(id: String) -> LevelConfig? {
        allLevels.first { $0.id == id }
    }

    static func levels(for route: Route) -> [LevelConfig] {
        allLevels.filter { $0.route == route }
    }
}
