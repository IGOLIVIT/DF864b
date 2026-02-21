//
//  Stats.swift
//  DF864b
//

import Foundation

struct Stats: Codable, Equatable {
    var totalRuns: Int
    var totalWins: Int
    var bestStreak: Int
    var totalDistance: Int
    var totalFragmentsEarned: Int
    var totalEnemiesDefeated: Int

    static let empty = Stats(
        totalRuns: 0,
        totalWins: 0,
        bestStreak: 0,
        totalDistance: 0,
        totalFragmentsEarned: 0,
        totalEnemiesDefeated: 0
    )
}
