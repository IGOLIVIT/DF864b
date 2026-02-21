//
//  ChallengesView.swift
//  DF864b
//

import SwiftUI

struct ChallengesView: View {
    @EnvironmentObject var store: ProgressStore
    var router: AppRouter

    private var dailyChallenges: [DailyChallengeItem] {
        let seed = Calendar.current.component(.day, from: Date()) + Calendar.current.component(.month, from: Date()) * 31
        return [
            DailyChallengeItem(id: 0, title: "No Pulse Run", description: "Complete a run without using Pulse Wave.", reward: 8, seed: seed),
            DailyChallengeItem(id: 1, title: "Perfect Lane", description: "Stay in one lane for 20 seconds during a run.", reward: 6, seed: seed),
            DailyChallengeItem(id: 2, title: "Clean Sweep", description: "Defeat 8 enemies without taking damage in one run.", reward: 10, seed: seed)
        ]
    }

    private var todayIndex: Int {
        let seed = Calendar.current.component(.day, from: Date()) + Calendar.current.component(.month, from: Date()) * 31
        return seed % 3
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Daily challenges refresh each day. Complete a run that matches today's goal to earn extra Signal Fragments.")
                    .font(Theme.Font.body())
                    .foregroundColor(Theme.Color.textSecondary)
                    .padding(.bottom, Theme.Spacing.xs)

                ForEach(Array(dailyChallenges.enumerated()), id: \.element.id) { index, item in
                    ChallengeCard(
                        item: item,
                        isToday: index == todayIndex,
                        isCompleted: store.dailyChallengeCompletedToday && index == todayIndex
                    )
                }
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.Color.primaryBackground)
        .navigationTitle("Challenges")
        .navigationBarTitleDisplayMode(.large)
    }
}

struct DailyChallengeItem: Identifiable {
    let id: Int
    let title: String
    let description: String
    let reward: Int
    let seed: Int
}

struct ChallengeCard: View {
    let item: DailyChallengeItem
    let isToday: Bool
    let isCompleted: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack {
                Text(item.title)
                    .font(Theme.Font.title3())
                    .foregroundColor(Theme.Color.textPrimary)
                Spacer()
                if isToday {
                    Text("Today")
                        .font(Theme.Font.caption())
                        .foregroundColor(Theme.Color.accentHazard)
                }
                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Theme.Color.accentHazard)
                } else if isToday {
                    Text("+\(item.reward)")
                        .font(Theme.Font.caption())
                        .foregroundColor(Theme.Color.accentHazard)
                }
            }
            Text(item.description)
                .font(Theme.Font.body())
                .foregroundColor(Theme.Color.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }
}
