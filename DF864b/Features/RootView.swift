//
//  RootView.swift
//  DF864b
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: ProgressStore
    @State private var path: [RouteDestination] = []

    private var router: AppRouter {
        AppRouter(path: $path)
    }

    var body: some View {
        NavigationView {
            Group {
                if path.isEmpty {
                    HomeView(router: router)
                } else if let dest = path.last {
                    destinationView(dest)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarLeading) {
                                Button("Back") {
                                    router.pop()
                                }
                            }
                        }
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    @ViewBuilder
    private func destinationView(_ dest: RouteDestination) -> some View {
        switch dest {
        case .home:
            HomeView(router: router)
        case .levels:
            LevelsView(router: router)
        case .levelBriefing(let level):
            LevelBriefingView(router: router, level: level)
        case .game(let level, let isPractice):
            GameView(level: level, isPractice: isPractice, difficulty: store.lastSelectedDifficulty, router: router)
        case .results(let levelId, let didWin):
            ResultsView(router: router, levelId: levelId, didWin: didWin)
        case .challenges:
            ChallengesView(router: router)
        case .howToPlay:
            HowToPlayView(router: router)
        case .settings:
            SettingsView(router: router)
        }
    }
}
