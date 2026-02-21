//
//  LevelsView.swift
//  DF864b
//

import SwiftUI

struct LevelsView: View {
    @EnvironmentObject var store: ProgressStore
    var router: AppRouter
    @State private var selectedRoute: Route = .asphaltNeon

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                routeSelector
                levelGrid
            }
            .padding(Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.Color.primaryBackground)
        .navigationTitle("Levels")
        .navigationBarTitleDisplayMode(.large)
    }

    private var routeSelector: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Route")
                .font(Theme.Font.title3())
                .foregroundColor(Theme.Color.textPrimary)
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(Route.allCases, id: \.self) { route in
                    let unlocked = store.isRouteUnlocked(route)
                    Button {
                        if unlocked { selectedRoute = route }
                    } label: {
                        Text(route.displayName)
                            .font(Theme.Font.caption())
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .foregroundColor(unlocked ? Theme.Color.textPrimary : Theme.Color.textSecondary)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .frame(minHeight: Theme.minTapTarget)
                            .background(unlocked ? Theme.Color.surfaceCard : Theme.Color.surfaceCard.opacity(0.6))
                            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                    }
                    .buttonStyle(.plain)
                    .disabled(!unlocked)
                }
            }
            if !store.isRouteUnlocked(.signalStorm) {
                Text("Unlock after completing 4 levels in Asphalt Neon.")
                    .font(Theme.Font.caption())
                    .foregroundColor(Theme.Color.textSecondary)
            }
            if !store.isRouteUnlocked(.overheatRun) {
                Text("Unlock after completing 10 levels total.")
                    .font(Theme.Font.caption())
                    .foregroundColor(Theme.Color.textSecondary)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Color.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }

    private var levelGrid: some View {
        let levels = LevelData.levels(for: selectedRoute)
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: Theme.Spacing.sm)], spacing: Theme.Spacing.sm) {
            ForEach(levels) { level in
                LevelCell(
                    level: level,
                    isLocked: !store.isLevelAvailable(level),
                    isCompleted: store.isLevelCompleted(level.id)
                ) {
                    router.push(.levelBriefing(level))
                }
            }
        }
    }
}

struct LevelCell: View {
    let level: LevelConfig
    let isLocked: Bool
    let isCompleted: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(level.displayTitle)
                    .font(Theme.Font.title3())
                    .foregroundColor(isLocked ? Theme.Color.textSecondary : Theme.Color.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Theme.Color.accentHazard)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.minTapTarget + 20)
            .background(Theme.Color.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
        }
        .buttonStyle(.plain)
        .disabled(isLocked)
    }
}
