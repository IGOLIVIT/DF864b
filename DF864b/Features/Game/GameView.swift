//
//  GameView.swift
//  DF864b
//

import SwiftUI

struct GameView: View {
    @EnvironmentObject var store: ProgressStore
    var router: AppRouter
    let level: LevelConfig
    let isPractice: Bool
    let difficulty: Difficulty

    @StateObject private var viewModel: GameViewModel

    init(level: LevelConfig, isPractice: Bool, difficulty: Difficulty, router: AppRouter) {
        self.level = level
        self.isPractice = isPractice
        self.difficulty = difficulty
        self.router = router
        _viewModel = StateObject(wrappedValue: GameViewModel(level: level, difficulty: difficulty, isPractice: isPractice))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                gameBackground(geo: geo)
                gameField(geo: geo)
                hud(geo: geo)
                controls(geo: geo)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 30)
                    .onEnded { value in
                        if value.translation.width < -30 { viewModel.moveLeft() }
                        else if value.translation.width > 30 { viewModel.moveRight() }
                    }
            )
            .ignoresSafeArea()
        }
        .background(Theme.Color.primaryBackground)
        .timelineViewLoop(viewModel: viewModel)
        .onChange(of: viewModel.gameOver) { over in
            if over {
                store.lastGameResult = viewModel.buildResult()
                store.applyResult(store.lastGameResult!)
                router.pop()
                router.push(.results(levelId: level.id, didWin: viewModel.didWin))
            }
        }
    }

    private func gameBackground(geo: GeometryProxy) -> some View {
        ZStack {
            Theme.Color.primaryBackground
            LinearGradient(
                colors: [Theme.Color.primaryBackground, Theme.Color.surfaceCard.opacity(0.3)],
                startPoint: .top,
                endPoint: .bottom
            )
            VStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { _ in
                    Rectangle()
                        .fill(Theme.Color.dividerStroke.opacity(0.3))
                        .frame(height: 1)
                    Spacer()
                }
            }
            .padding(.horizontal, geo.size.width * 0.15)
        }
    }

    private func gameField(geo: GeometryProxy) -> some View {
        let w = geo.size.width
        let h = geo.size.height
        let laneW = w / 3
        return ZStack(alignment: .top) {
            ForEach(viewModel.obstacles) { o in
                ObstacleShape()
                    .frame(width: laneW * 0.7, height: 36)
                    .position(x: CGFloat(o.lane) * laneW + laneW / 2, y: h * o.progress)
            }
            ForEach(viewModel.enemies) { e in
                EnemyShape()
                    .frame(width: 28, height: 28)
                    .position(x: CGFloat(e.lane) * laneW + laneW / 2, y: h * e.progress)
            }
            ForEach(viewModel.shotVisuals) { shot in
                ShotShape()
                    .position(x: CGFloat(shot.lane) * laneW + laneW / 2, y: h * shot.progress)
            }
            EmberShape(size: 40)
                .position(x: CGFloat(viewModel.currentLane) * laneW + laneW / 2, y: h - 70)
        }
    }

    private func hud(geo: GeometryProxy) -> some View {
        VStack {
            HStack {
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < viewModel.lives ? "heart.fill" : "heart")
                            .foregroundColor(Theme.Color.accentHeat)
                    }
                }
                Spacer()
                Text("\(viewModel.distance)/\(viewModel.targetDistance) m")
                    .font(Theme.Font.caption())
                    .foregroundColor(Theme.Color.textPrimary)
                Spacer()
                Text("\(viewModel.enemiesDefeated)/\(viewModel.enemyTarget)")
                    .font(Theme.Font.caption())
                    .foregroundColor(Theme.Color.textPrimary)
                Spacer()
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.Color.surfaceCard)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.Color.accentHazard)
                        .frame(height: viewModel.isPulseReady ? 44 : max(4, 44 * viewModel.pulseCooldownRemaining / 4))
                        .alignmentGuide(.bottom) { d in d[.bottom] }
                }
                .frame(width: 32, height: 44)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.top, Theme.Spacing.sm + geo.safeAreaInsets.top)
            Spacer()
        }
    }

    private func controls(geo: GeometryProxy) -> some View {
        let w = geo.size.width
        let laneW = w / 3
        return VStack {
            Spacer()
            HStack(spacing: 0) {
                Button { viewModel.moveLeft() } label: {
                    Color.clear.frame(width: laneW, height: Theme.minTapTarget * 1.5)
                }
                .contentShape(Rectangle())
                Button { } label: { Color.clear.frame(width: laneW, height: Theme.minTapTarget * 1.5) }
                Button { viewModel.moveRight() } label: {
                    Color.clear.frame(width: laneW, height: Theme.minTapTarget * 1.5)
                }
                .contentShape(Rectangle())
            }
            .padding(.bottom, Theme.Spacing.sm)

            Button {
                viewModel.triggerPulse()
            } label: {
                Text("Pulse")
                    .font(Theme.Font.title3())
                    .foregroundColor(viewModel.isPulseReady ? Theme.Color.primaryBackground : Theme.Color.textSecondary)
                    .frame(width: 120, height: Theme.minTapTarget)
                    .background(viewModel.isPulseReady ? Theme.Color.accentHeat : Theme.Color.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
            }
            .disabled(!viewModel.isPulseReady)
            .padding(.bottom, Theme.Spacing.lg + geo.safeAreaInsets.bottom)
        }
    }
}

private struct ObstacleShape: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(Theme.Color.surfaceCard)
            .overlay(
                HStack(spacing: 2) {
                    ForEach(0..<4, id: \.self) { _ in
                        Rectangle()
                            .fill(Theme.Color.accentHazard)
                            .frame(width: 4, height: 24)
                    }
                }
            )
    }
}

private struct EnemyShape: View {
    var body: some View {
        ZStack {
            DiamondShape()
                .fill(Theme.Color.surfaceCard)
                .frame(width: 24, height: 24)
            Circle()
                .fill(Theme.Color.accentHeat)
                .frame(width: 10, height: 10)
        }
    }
}

private struct ShotShape: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.Color.accentHazard)
                .frame(width: 8, height: 8)
            Circle()
                .fill(Theme.Color.textPrimary.opacity(0.9))
                .frame(width: 4, height: 4)
        }
    }
}
