//
//  Router.swift
//  DF864b
//

import SwiftUI

enum RouteDestination: Hashable {
    case home
    case levels
    case levelBriefing(LevelConfig)
    case game(LevelConfig, isPractice: Bool)
    case results(levelId: String, didWin: Bool)
    case challenges
    case howToPlay
    case settings
}

struct AppRouter {
    @Binding var path: [RouteDestination]

    func push(_ destination: RouteDestination) {
        path.append(destination)
    }

    func pop() {
        if !path.isEmpty { path.removeLast() }
    }

    func popToRoot() {
        path = []
    }
}
