//
//  GameViewModel.swift
//  DF864b
//

import SwiftUI
import Combine

struct GameEntity: Identifiable {
    let id: UUID
    var lane: Int
    var progress: CGFloat
}

struct GameEnemy: Identifiable {
    let id: UUID
    var lane: Int
    var progress: CGFloat
    var health: Int
}

struct GameObstacle: Identifiable {
    let id: UUID
    var lane: Int
    var progress: CGFloat
}

/// Визуал выстрела: progress 1 = у игрока, 0 = верх экрана, летит вверх.
struct GameShotVisual: Identifiable {
    let id: UUID
    var lane: Int
    var progress: CGFloat
}

final class GameViewModel: ObservableObject {
    let level: LevelConfig
    let difficulty: Difficulty
    let isPractice: Bool

    @Published var currentLane: Int = 1
    @Published var lives: Int = 3
    @Published var distance: Int = 0
    @Published var enemiesDefeated: Int = 0
    @Published var obstacles: [GameObstacle] = []
    @Published var enemies: [GameEnemy] = []
    @Published var shotVisuals: [GameShotVisual] = []
    @Published var pulseCooldownRemaining: CGFloat = 0
    @Published var isPulseReady: Bool = true
    @Published var gameOver: Bool = false
    @Published var didWin: Bool = false
    private var runStartTime: Date = Date()
    private var spawnAccumulator: CGFloat = 0
    private var enemySpawnAccumulator: CGFloat = 0
    private var hitStreak: Int = 0
    private var bestStreak: Int = 0
    private var autoFireAccumulator: CGFloat = 0
    private var pulsesUsedCount: Int = 0
    private var consecutiveLaneSeconds: TimeInterval = 0
    private var maxConsecutiveLaneSeconds: TimeInterval = 0
    private var lastLane: Int = 1
    private var hitsTakenCount: Int = 0
    private let pulseCooldownDuration: CGFloat = 4.0
    private let playerHitZone: CGFloat = 0.92
    private let autoFireInterval: CGFloat = 0.12
    private let enemySpawnInterval: CGFloat = 1.2
    private let obstacleSpawnInterval: CGFloat = 0.9
    private let speed: CGFloat
    private let obstacleRate: CGFloat
    private let enemyRate: CGFloat

    var targetDistance: Int { level.targetDistance }
    var enemyTarget: Int { level.enemyTarget }
    var accuracy: Double {
        let total = enemiesDefeated + (enemies.filter { $0.progress >= playerHitZone }.count)
        guard total > 0 else { return 1 }
        return Double(enemiesDefeated) / Double(total)
    }

    init(level: LevelConfig, difficulty: Difficulty, isPractice: Bool) {
        self.level = level
        self.difficulty = difficulty
        self.isPractice = isPractice
        self.speed = level.baseSpeed * difficulty.speedMultiplier / 60
        self.obstacleRate = level.obstacleRate * difficulty.obstacleRateMultiplier
        self.enemyRate = difficulty.enemyRateMultiplier
        self.runStartTime = Date()
        self.lastLane = currentLane
    }

    func triggerPulse() {
        guard isPulseReady, !gameOver else { return }
        isPulseReady = false
        pulseCooldownRemaining = pulseCooldownDuration
        pulsesUsedCount += 1
        obstacles.removeAll { $0.lane == currentLane }
        for i in enemies.indices.reversed() {
            if enemies[i].lane == currentLane {
                enemiesDefeated += 1
                enemies.remove(at: i)
            }
        }
    }

    func moveLeft() {
        if currentLane > 0 { currentLane -= 1 }
    }

    func moveRight() {
        if currentLane < 2 { currentLane += 1 }
    }

    func update(delta: TimeInterval) {
        guard !gameOver else { return }
        let dt = CGFloat(delta)

        distance = min(distance + Int(speed * dt * 60), targetDistance + 100)

        if pulseCooldownRemaining > 0 {
            pulseCooldownRemaining -= dt
            if pulseCooldownRemaining <= 0 {
                pulseCooldownRemaining = 0
                isPulseReady = true
            }
        }

        for i in obstacles.indices {
            var o = obstacles[i]
            o.progress += dt * 0.5 * obstacleRate
            obstacles[i] = o
        }
        obstacles.removeAll { $0.progress > 1.2 }

        for i in enemies.indices {
            var e = enemies[i]
            e.progress += dt * 0.45 * enemyRate
            enemies[i] = e
        }

        autoFireAccumulator += dt
        if autoFireAccumulator >= autoFireInterval {
            autoFireAccumulator = 0
            for i in enemies.indices.reversed() {
                var e = enemies[i]
                if e.lane == currentLane, e.progress > 0.15, e.progress < playerHitZone - 0.05 {
                    e.health -= 1
                    enemies[i] = e
                    if e.health <= 0 {
                        enemiesDefeated += 1
                        hitStreak += 1
                        if hitStreak > bestStreak { bestStreak = hitStreak }
                        enemies.remove(at: i)
                    }
                }
            }
            shotVisuals.append(GameShotVisual(id: UUID(), lane: currentLane, progress: 1.0))
        }

        for i in shotVisuals.indices {
            var s = shotVisuals[i]
            s.progress -= dt * 8
            shotVisuals[i] = s
        }
        shotVisuals.removeAll { $0.progress <= 0 }

        for o in obstacles where o.lane == currentLane && o.progress >= playerHitZone {
            lives -= 1
            hitStreak = 0
            hitsTakenCount += 1
            obstacles.removeAll { $0.id == o.id }
            if lives <= 0 { endGame(won: false); return }
            break
        }

        for e in enemies where e.lane == currentLane && e.progress >= playerHitZone {
            lives -= 1
            hitStreak = 0
            hitsTakenCount += 1
            enemies.removeAll { $0.id == e.id }
            if lives <= 0 { endGame(won: false); return }
            break
        }

        if currentLane == lastLane {
            consecutiveLaneSeconds += TimeInterval(dt)
            if consecutiveLaneSeconds > maxConsecutiveLaneSeconds {
                maxConsecutiveLaneSeconds = consecutiveLaneSeconds
            }
        } else {
            lastLane = currentLane
            consecutiveLaneSeconds = 0
        }
        enemies.removeAll { $0.progress > 1.2 }

        spawnAccumulator += dt
        if spawnAccumulator >= obstacleSpawnInterval / obstacleRate {
            spawnAccumulator = 0
            let lane = Int.random(in: 0...2)
            obstacles.append(GameObstacle(id: UUID(), lane: lane, progress: 0))
        }

        enemySpawnAccumulator += dt
        if enemySpawnAccumulator >= enemySpawnInterval / enemyRate {
            enemySpawnAccumulator = 0
            let lane = Int.random(in: 0...2)
            enemies.append(GameEnemy(id: UUID(), lane: lane, progress: 0, health: 2))
        }

        if distance >= targetDistance && enemiesDefeated >= enemyTarget {
            endGame(won: true)
        }
    }

    private func endGame(won: Bool) {
        gameOver = true
        didWin = won
    }

    func buildResult() -> GameResult {
        let time = Date().timeIntervalSince(runStartTime)
        return GameResult(
            levelConfig: level,
            didWin: didWin,
            fragmentsEarned: didWin && !isPractice ? level.rewardFragments : 0,
            distanceReached: distance,
            enemiesDefeated: enemiesDefeated,
            accuracy: accuracy,
            bestStreak: bestStreak,
            timeSeconds: time,
            isPractice: isPractice,
            pulsesUsed: pulsesUsedCount,
            maxConsecutiveLaneSeconds: maxConsecutiveLaneSeconds,
            hitsTaken: hitsTakenCount
        )
    }
}
