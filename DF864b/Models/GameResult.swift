//
//  GameResult.swift
//  DF864b
//

import Foundation

struct GameResult {
    let levelConfig: LevelConfig
    let didWin: Bool
    let fragmentsEarned: Int
    let distanceReached: Int
    let enemiesDefeated: Int
    let accuracy: Double
    let bestStreak: Int
    let timeSeconds: TimeInterval
    let isPractice: Bool
    let pulsesUsed: Int
    let maxConsecutiveLaneSeconds: TimeInterval
    let hitsTaken: Int
}
