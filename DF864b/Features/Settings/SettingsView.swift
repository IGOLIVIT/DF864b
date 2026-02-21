//
//  SettingsView.swift
//  DF864b
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: ProgressStore
    var router: AppRouter
    @State private var showResetConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                statisticsSection
                difficultySection
                resetSection
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.Color.primaryBackground)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .confirmationDialog("Reset Progress", isPresented: $showResetConfirm) {
            Button("Reset", role: .destructive) {
                store.resetProgress()
                router.popToRoot()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will clear all progress, completed levels, fragments, and statistics. This cannot be undone.")
        }
    }

    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Statistics")
                .font(Theme.Font.title3())
                .foregroundColor(Theme.Color.textPrimary)
            statRow("Total runs", "\(store.stats.totalRuns)")
            statRow("Wins", "\(store.stats.totalWins)")
            statRow("Best streak", "\(store.stats.bestStreak)")
            statRow("Total distance", "\(store.stats.totalDistance) m")
            statRow("Fragments earned", "\(store.stats.totalFragmentsEarned)")
            statRow("Enemies defeated", "\(store.stats.totalEnemiesDefeated)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(Theme.Font.body())
                .foregroundColor(Theme.Color.textSecondary)
            Spacer()
            Text(value)
                .font(Theme.Font.body())
                .foregroundColor(Theme.Color.textPrimary)
        }
    }

    private var difficultySection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Difficulty")
                .font(Theme.Font.title3())
                .foregroundColor(Theme.Color.textPrimary)
            ForEach(Difficulty.allCases, id: \.self) { d in
                let available = d != .intense || store.canPlayIntense
                Button {
                    if available { store.lastSelectedDifficulty = d }
                } label: {
                    HStack {
                        Text(d.displayName)
                            .font(Theme.Font.body())
                            .foregroundColor(available ? Theme.Color.textPrimary : Theme.Color.textSecondary)
                        Spacer()
                        if store.lastSelectedDifficulty == d {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Theme.Color.accentHazard)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!available)
            }
            if !store.canPlayIntense {
                Text("Complete Asphalt Neon to unlock Intense.")
                    .font(Theme.Font.caption())
                    .foregroundColor(Theme.Color.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }

    private var resetSection: some View {
        Button {
            showResetConfirm = true
        } label: {
            Text("Reset Progress")
                .font(Theme.Font.body())
                .foregroundColor(Theme.Color.accentHeat)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.minTapTarget)
        }
        .buttonStyle(.plain)
    }
}
