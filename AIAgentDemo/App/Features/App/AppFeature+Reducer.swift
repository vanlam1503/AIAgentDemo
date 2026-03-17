//
//  AppFeature+Reducer.swift
//  AIAgentDemo
//
//  TCA Reducer Implementation for App Feature (Root)
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

@Reducer
struct AppFeature {
    var body: some ReducerOf<Self> {
        Scope(state: \.chat, action: \.chat) {
            ChatFeature()
        }
        
        Reduce { state, action in
            switch action {
            case .chat(.delegate(.openSettings)):
                state.settings = SettingsFeature.State(
                    configuration: state.chat.configuration
                )
                return .none
                
            case .chat:
                return .none
                
            case .settings(.presented(.delegate(.configurationUpdated(let config)))):
                state.chat.configuration = config
                return .none
                
            case .settings(.presented(.delegate(.dismiss))):
                state.settings = nil
                return .none
                
            case .settings:
                return .none
                
            case .openSettings:
                state.settings = SettingsFeature.State(
                    configuration: state.chat.configuration
                )
                return .none
            }
        }
        .ifLet(\.$settings, action: \.settings) {
            SettingsFeature()
        }
    }
}
