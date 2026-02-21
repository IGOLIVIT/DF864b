//
//  ProgressStore.swift
//  DF864b
//

import Foundation
import SwiftUI
import Combine

final class ProgressStore: ObservableObject {
    private let key = "emberlane_progress"
    @Published private(set) var progress: PlayerProgress
    @Published var lastGameResult: GameResult?

    init() {
        self.progress = Self.load()
    }

    private static func load() -> PlayerProgress {
        guard let data = UserDefaults.standard.data(forKey: "emberlane_progress"),
              let decoded = try? JSONDecoder().decode(PlayerProgress.self, from: data) else {
            return .default
        }
        return decoded
    }

    func save() {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        UserDefaults.standard.set(data, forKey: key)
        objectWillChange.send()
    }

    var hasCompletedOnboarding: Bool {
        get { progress.hasCompletedOnboarding }
        set {
            progress.hasCompletedOnboarding = newValue
            save()
        }
    }

    var lastSelectedDifficulty: Difficulty {
        get { Difficulty(rawValue: progress.lastSelectedDifficulty) ?? .standard }
        set {
            progress.lastSelectedDifficulty = newValue.rawValue
            save()
        }
    }

    var fragments: Int {
        progress.fragments
    }

    var stats: Stats {
        progress.stats
    }

    func isRouteUnlocked(_ route: Route) -> Bool {
        progress.unlockedRoutes.contains(route.rawValue)
    }

    func isLevelCompleted(_ levelId: String) -> Bool {
        progress.completedLevels.contains(levelId)
    }

    func isLevelAvailable(_ config: LevelConfig) -> Bool {
        guard isRouteUnlocked(config.route) else { return false }
        if config.index == 0 { return true }
        let prevId = "\(config.route.rawValue)_\(config.index - 1)"
        return progress.completedLevels.contains(prevId)
    }

    func completedLevelCount(route: Route) -> Int {
        progress.completedLevels.filter { $0.hasPrefix(route.rawValue + "_") }.count
    }

    func totalCompletedLevelCount() -> Int {
        progress.completedLevels.count
    }

    func recordLevelComplete(levelId: String, route: Route) {
        progress.completedLevels.insert(levelId)
        if route == .asphaltNeon && completedLevelCount(route: .asphaltNeon) >= 4 {
            progress.unlockedRoutes.insert(Route.signalStorm.rawValue)
        }
        if totalCompletedLevelCount() >= 10 {
            progress.unlockedRoutes.insert(Route.overheatRun.rawValue)
        }
        save()
    }

    func addFragments(_ value: Int) {
        progress.fragments += value
        progress.stats.totalFragmentsEarned += value
        save()
    }

    func applyResult(_ result: GameResult) {
        progress.stats.totalRuns += 1
        if result.didWin {
            progress.stats.totalWins += 1
            recordLevelComplete(levelId: result.levelConfig.id, route: result.levelConfig.route)
            if !result.isPractice {
                addFragments(result.fragmentsEarned)
            }
        }
        progress.stats.totalDistance += result.distanceReached
        progress.stats.totalEnemiesDefeated += result.enemiesDefeated
        if result.bestStreak > progress.stats.bestStreak {
            progress.stats.bestStreak = result.bestStreak
        }
        if !dailyChallengeCompletedToday {
            let seed = Calendar.current.component(.day, from: Date()) + Calendar.current.component(.month, from: Date()) * 31
            let index = seed % 3
            let satisfied: Bool
            switch index {
            case 0: satisfied = result.pulsesUsed == 0
            case 1: satisfied = result.maxConsecutiveLaneSeconds >= 20
            case 2: satisfied = result.hitsTaken == 0 && result.enemiesDefeated >= 8
            default: satisfied = false
            }
            if satisfied {
                let rewards = [8, 6, 10]
                completeDailyChallenge(fragmentsReward: index < rewards.count ? rewards[index] : 8)
            }
        }
        save()
    }

    var canPlayIntense: Bool {
        progress.completedLevels.contains { $0.hasPrefix("A_") } && completedLevelCount(route: .asphaltNeon) >= 6
    }

    var dailyChallengeCompletedToday: Bool {
        guard let dateStr = progress.dailyChallengeCompletionDate else { return false }
        return dateStr == Self.todayString()
    }

    static func todayString() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }

    func completeDailyChallenge(fragmentsReward: Int) {
        progress.dailyChallengeCompletionDate = Self.todayString()
        progress.fragments += fragmentsReward
        progress.stats.totalFragmentsEarned += fragmentsReward
        save()
    }

    func resetProgress() {
        progress = .default
        save()
    }
}
