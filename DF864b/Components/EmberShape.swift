//
//  EmberShape.swift
//  DF864b
//

import SwiftUI

struct EmberShape: View {
    var size: CGFloat = 44
    var glowOpacity: Double = 0.8
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Theme.Color.accentHeat.opacity(0.6), Theme.Color.accentHeat.opacity(0.1), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.8
                    )
                )
                .frame(width: size * 1.6, height: size * 1.6)
                .scaleEffect(pulse ? 1.15 : 1.0)
                .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulse)

            DiamondShape()
                .fill(
                    LinearGradient(
                        colors: [Theme.Color.textPrimary.opacity(0.9), Theme.Color.accentHazard],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.7, height: size * 0.7)

            Circle()
                .fill(Theme.Color.accentHeat)
                .frame(width: size * 0.25, height: size * 0.25)
        }
        .onAppear { pulse = true }
    }
}

struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        p.move(to: CGPoint(x: w / 2, y: 0))
        p.addLine(to: CGPoint(x: w, y: h / 2))
        p.addLine(to: CGPoint(x: w / 2, y: h))
        p.addLine(to: CGPoint(x: 0, y: h / 2))
        p.closeSubpath()
        return p
    }
}
