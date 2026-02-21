//
//  PlayerProgress.swift
//  DF864b
//

import Foundation

struct PlayerProgress: Codable, Equatable {
    var hasCompletedOnboarding: Bool
    var unlockedRoutes: Set<String>
    var completedLevels: Set<String>
    var lastSelectedDifficulty: String
    var fragments: Int
    var stats: Stats
    var dailyChallengeCompletionDate: String?
    var dailyChallengeIndex: Int?

    static let `default` = PlayerProgress(
        hasCompletedOnboarding: false,
        unlockedRoutes: ["A"],
        completedLevels: [],
        lastSelectedDifficulty: Difficulty.standard.rawValue,
        fragments: 0,
        stats: .empty,
        dailyChallengeCompletionDate: nil,
        dailyChallengeIndex: nil
    )
}
