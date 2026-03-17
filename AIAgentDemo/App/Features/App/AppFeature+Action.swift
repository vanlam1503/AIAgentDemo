//
//  AppFeature+Action.swift
//  AIAgentDemo
//
//  TCA Action Definition for App Feature (Root)
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

extension AppFeature {
    @CasePathable
    enum Action: Equatable {
        case chat(ChatFeature.Action)
        case settings(PresentationAction<SettingsFeature.Action>)
        case openSettings
    }
}
