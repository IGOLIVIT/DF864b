//
//  ContentView.swift
//  DF864b
//
// Self QA (verify before release):
// - All navigation paths from Home: Play/Levels, Levels, Challenges, How to Play, Settings.
// - All buttons navigate or perform an action; no empty views.
// - Level locks: Route B after 4 levels in A; Route C after 10 total; Intense after Route A complete.
// - Win: distance >= target AND enemiesDefeated >= enemyTarget; Lose: lives == 0.
// - Stats update after each run (totalRuns, wins, distance, fragments, bestStreak).
// - Daily challenge: date-based seed; completion when run satisfies today's goal; one per day.
// - Reset Progress: confirmation modal; clears saves and stats.
// - Layouts: iPhone SE (small), iPhone 14/15 Pro Max (large), iPad if opened—ScrollView, min 44pt targets, no clip.
// - Dynamic Type: minimumScaleFactor and lineLimit where needed for buttons/labels.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = ProgressStore()

    var body: some View {
        Group {
            if store.hasCompletedOnboarding {
                RootView()
                    .environmentObject(store)
            } else {
                OnboardingView(didComplete: Binding(
                    get: { store.hasCompletedOnboarding },
                    set: { store.hasCompletedOnboarding = $0 }
                ))
            }
        }
    }
}

#Preview {
    ContentView()
}
