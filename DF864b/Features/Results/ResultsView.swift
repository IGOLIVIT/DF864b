//
//  ResultsView.swift
//  DF864b
//

import SwiftUI

struct ResultsView: View {
    @EnvironmentObject var store: ProgressStore
    let router: AppRouter
    let levelId: String
    let didWin: Bool

    private var result: GameResult? { store.lastGameResult }
    private var level: LevelConfig? { LevelData.level(id: levelId) }
    private var nextLevel: LevelConfig? {
        guard let l = level else { return nil }
        let levels = LevelData.levels(for: l.route)
        let idx = l.index + 1
        return idx < levels.count ? levels[idx] : nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                resultHeader
                if let r = result {
                    statsCard(r)
                    rewardCard(r)
                }
                buttons
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.Color.primaryBackground)
        .navigationTitle(didWin ? "Run Complete" : "Run Over")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var resultHeader: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: didWin ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 56))
                .foregroundColor(didWin ? Theme.Color.accentHazard : Theme.Color.accentHeat)
            Text(didWin ? "Success" : "Out of Lives")
                .font(Theme.Font.title2())
                .foregroundColor(Theme.Color.textPrimary)
        }
        .padding(.top, Theme.Spacing.md)
    }

    private func statsCard(_ r: GameResult) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Run Stats")
                .font(Theme.Font.title3())
                .foregroundColor(Theme.Color.textPrimary)
            row("Distance", "\(r.distanceReached) m")
            row("Enemies defeated", "\(r.enemiesDefeated)")
            row("Accuracy", "\(Int(r.accuracy * 100))%")
            row("Best streak", "\(r.bestStreak)")
            row("Time", "\(Int(r.timeSeconds))s")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }

    private func row(_ label: String, _ value: String) -> some View {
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

    private func rewardCard(_ r: GameResult) -> some View {
        Group {
            if r.didWin && !r.isPractice {
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundColor(Theme.Color.accentHazard)
                    Text("+\(r.fragmentsEarned) Signal Fragments")
                        .font(Theme.Font.body())
                        .foregroundColor(Theme.Color.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Theme.Spacing.md)
                .background(Theme.Color.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
            }
        }
    }

    private var buttons: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if didWin, let next = nextLevel {
                PrimaryButton(title: "Next Level") {
                    router.popToRoot()
                    router.push(.levelBriefing(next))
                }
            }
            SecondaryButton(title: "Retry") {
                router.pop()
                if let l = level {
                    router.push(.game(l, isPractice: store.lastGameResult?.isPractice ?? false))
                }
            }
            SecondaryButton(title: "Back to Home") {
                router.popToRoot()
            }
        }
    }
}
