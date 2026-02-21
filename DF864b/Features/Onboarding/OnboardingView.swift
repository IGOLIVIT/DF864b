//
//  OnboardingView.swift
//  DF864b
//

import SwiftUI

struct OnboardingView: View {
    @Binding var didComplete: Bool
    @State private var page = 0

    var body: some View {
        ZStack {
            Theme.Color.primaryBackground.ignoresSafeArea()
            OnboardingBackground()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    OnboardingPage(
                        title: "Your Drone",
                        bodyText: "You control Ember, a repair drone that patrols the neon lane network. Glitch drones deploy obstacles—dodge and disable them to restore the lanes.",
                        showEmber: true
                    )
                    .tag(0)

                    OnboardingPage(
                        title: "Lanes & Pulse",
                        bodyText: "Swipe or tap to move between three lanes. Auto-fire hits enemies in your lane. Use the Pulse Wave to clear your lane on a cooldown.",
                        showEmber: false
                    )
                    .tag(1)

                    OnboardingPage(
                        title: "Progression",
                        bodyText: "Collect Signal Fragments to unlock new routes and difficulty tiers. Complete levels, beat daily challenges, and track your stats.",
                        showEmber: false
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))

                PrimaryButton(title: page < 2 ? "Next" : "Start") {
                    if page < 2 {
                        withAnimation { page += 1 }
                    } else {
                        didComplete = true
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xl + 20)
            }
        }
    }
}

private struct OnboardingBackground: View {
    @State private var offset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: [
                        Theme.Color.primaryBackground,
                        Theme.Color.surfaceCard.opacity(0.5),
                        Theme.Color.primaryBackground
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                ForEach(0..<5, id: \.self) { i in
                    Path { path in
                        let y = geo.size.height * (0.2 + CGFloat(i) * 0.15) + offset.truncatingRemainder(dividingBy: 40)
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y + 20))
                    }
                    .stroke(Theme.Color.dividerStroke.opacity(0.4), lineWidth: 1)
                }

                ForEach(0..<15, id: \.self) { i in
                    Circle()
                        .fill(Theme.Color.textSecondary.opacity(0.2))
                        .frame(width: 4, height: 4)
                        .position(
                            x: CGFloat((i * 37) % Int(geo.size.width)),
                            y: CGFloat((i * 23) % Int(geo.size.height)) + offset.truncatingRemainder(dividingBy: 30)
                        )
                }
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) { offset = 100 }
        }
    }
}

private struct OnboardingPage: View {
    let title: String
    let bodyText: String
    let showEmber: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                if showEmber {
                    EmberShape(size: 80)
                        .padding(.top, Theme.Spacing.xl)
                }

                Text(title)
                    .font(Theme.Font.title2())
                    .foregroundColor(Theme.Color.textPrimary)
                    .multilineTextAlignment(.center)

                Text(bodyText)
                    .font(Theme.Font.body())
                    .foregroundColor(Theme.Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.bottom, Theme.Spacing.lg)
        }
    }
}
