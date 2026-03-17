//
//  AppFeature+State.swift
//  AIAgentDemo
//
//  TCA State Definition for App Feature (Root)
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

extension AppFeature {
    @ObservableState
    struct State: Equatable {
        var chat: ChatFeature.State
        @Presents var settings: SettingsFeature.State?
        
        init(
            chat: ChatFeature.State = ChatFeature.State(),
            settings: SettingsFeature.State? = nil
        ) {
            self.chat = chat
            self.settings = settings
        }
    }
}
