//
//  LevelBriefingView.swift
//  DF864b
//

import SwiftUI

struct LevelBriefingView: View {
    @EnvironmentObject var store: ProgressStore
    let router: AppRouter
    let level: LevelConfig

    private var difficulty: Difficulty { store.lastSelectedDifficulty }
    private var speed: CGFloat { level.baseSpeed * difficulty.speedMultiplier }
    private var estimatedTime: Int {
        let metersPerSec = speed / 60
        return metersPerSec > 0 ? Int(ceil(Double(level.targetDistance) / Double(metersPerSec))) : 0
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(level.displayTitle)
                        .font(Theme.Font.title2())
                        .foregroundColor(Theme.Color.textPrimary)
                    Text(level.route.displayName)
                        .font(Theme.Font.body())
                        .foregroundColor(Theme.Color.textSecondary)
                }

                goalCard
                rewardCard
                buttons
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.Color.primaryBackground)
        .navigationTitle("Briefing")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var goalCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Goal")
                .font(Theme.Font.title3())
                .foregroundColor(Theme.Color.textPrimary)
            HStack {
                labelValue("Distance", "\(level.targetDistance) m")
                Spacer()
                labelValue("Enemies", "\(level.enemyTarget)")
            }
            HStack {
                labelValue("Difficulty", difficulty.displayName)
                Spacer()
                labelValue("Est. time", "~\(estimatedTime) s")
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }

    private func labelValue(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(Theme.Font.caption())
                .foregroundColor(Theme.Color.textSecondary)
            Text(value)
                .font(Theme.Font.body())
                .foregroundColor(Theme.Color.textPrimary)
        }
    }

    private var rewardCard: some View {
        HStack {
            Image(systemName: "sparkles")
                .foregroundColor(Theme.Color.accentHazard)
            Text("Reward: \(level.rewardFragments) Signal Fragments")
                .font(Theme.Font.body())
                .foregroundColor(Theme.Color.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }

    private var buttons: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PrimaryButton(title: "Launch Run") {
                router.push(.game(level, isPractice: false))
            }
            SecondaryButton(title: "Practice") {
                router.push(.game(level, isPractice: true))
            }
        }
    }
}
