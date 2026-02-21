//
//  HowToPlayView.swift
//  DF864b
//

import SwiftUI

struct HowToPlayView: View {
    var router: AppRouter

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                section("Movement", "Swipe left or right, or tap the lane areas at the bottom, to move Ember between three lanes. Stay clear of obstacles and glitch drones.")
                section("Auto-Fire", "Ember fires automatically at enemies in your current lane. Position yourself in the same lane as an enemy to take it down.")
                section("Pulse Wave", "Tap the Pulse button to clear your current lane of obstacles and enemies. It has a cooldown—use it when you need a quick escape.")
                section("Difficulty", "Calm is slower with fewer threats. Standard is balanced. Intense is faster and denser. Unlock Intense after completing Asphalt Neon.")
                section("Rewards", "Signal Fragments are earned by completing levels and daily challenges. They unlock new routes and cosmetic trails—no currency, no purchases.")
                section("Progression", "Complete 4 levels in Asphalt Neon to unlock Signal Storm. Complete 10 levels total to unlock Overheat Run.")
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.Color.primaryBackground)
        .navigationTitle("How to Play")
        .navigationBarTitleDisplayMode(.large)
    }

    private func section(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Font.title3())
                .foregroundColor(Theme.Color.textPrimary)
            Text(body)
                .font(Theme.Font.body())
                .foregroundColor(Theme.Color.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }
}
