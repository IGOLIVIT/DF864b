//
//  GameTimelineModifier.swift
//  DF864b
//

import SwiftUI
import Combine

struct GameTimelineModifier: ViewModifier {
    @ObservedObject var viewModel: GameViewModel

    func body(content: Content) -> some View {
        content
            .onReceive(Timer.publish(every: 1/60, on: .main, in: .common).autoconnect()) { _ in
                viewModel.update(delta: 1/60)
            }
    }
}

extension View {
    func timelineViewLoop(viewModel: GameViewModel) -> some View {
        modifier(GameTimelineModifier(viewModel: viewModel))
    }
}
