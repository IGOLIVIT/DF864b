//
//  HomeView.swift
//  DF864b
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: ProgressStore
    var router: AppRouter

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                progressCard
                todayFocusCard
                menuButtons
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.Color.primaryBackground)
        .navigationTitle("Hub")
        .navigationBarTitleDisplayMode(.large)
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Progress")
                .font(Theme.Font.title3())
                .foregroundColor(Theme.Color.textPrimary)
            Text("Route: \(currentRouteName) · Level \(currentLevelIndex + 1)")
                .font(Theme.Font.body())
                .foregroundColor(Theme.Color.textSecondary)
            Text("Difficulty: \(store.lastSelectedDifficulty.displayName)")
                .font(Theme.Font.caption())
                .foregroundColor(Theme.Color.textSecondary)
            Text("Signal Fragments: \(store.fragments)")
                .font(Theme.Font.caption())
                .foregroundColor(Theme.Color.accentHazard)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }

    private var currentRoute: Route {
        if store.completedLevelCount(route: .asphaltNeon) < 6 { return .asphaltNeon }
        if store.isRouteUnlocked(.signalStorm), store.completedLevelCount(route: .signalStorm) < 6 { return .signalStorm }
        if store.isRouteUnlocked(.overheatRun), store.completedLevelCount(route: .overheatRun) < 6 { return .overheatRun }
        return .overheatRun
    }

    private var currentRouteName: String {
        currentRoute.displayName
    }

    private var currentLevelIndex: Int {
        store.completedLevelCount(route: currentRoute)
    }

    private var todayFocusCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Today's Focus")
                .font(Theme.Font.title3())
                .foregroundColor(Theme.Color.textPrimary)
            Text(dailyChallengeSummary)
                .font(Theme.Font.body())
                .foregroundColor(Theme.Color.textSecondary)
            if !store.dailyChallengeCompletedToday {
                Text("Complete for extra Signal Fragments.")
                    .font(Theme.Font.caption())
                    .foregroundColor(Theme.Color.accentHazard)
            } else {
                Text("Completed for today.")
                    .font(Theme.Font.caption())
                    .foregroundColor(Theme.Color.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
        .onTapGesture {
            router.push(.challenges)
        }
    }

    private var dailyChallengeSummary: String {
        let seed = Calendar.current.component(.day, from: Date()) + Calendar.current.component(.month, from: Date()) * 31
        let options = [
            "No Pulse Run: finish a run without using Pulse Wave.",
            "Perfect Lane: stay in one lane for 20 seconds.",
            "Clean Sweep: defeat 8 enemies without taking damage."
        ]
        return options[seed % 3]
    }

    private var menuButtons: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PrimaryButton(title: "Play") { router.push(.levels) }
            SecondaryButton(title: "Levels") { router.push(.levels) }
            SecondaryButton(title: "Challenges") { router.push(.challenges) }
            SecondaryButton(title: "How to Play") { router.push(.howToPlay) }
            SecondaryButton(title: "Settings") { router.push(.settings) }
        }
    }
}
