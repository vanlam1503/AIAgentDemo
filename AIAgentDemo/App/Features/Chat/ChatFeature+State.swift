//
//  ChatFeature+State.swift
//  AIAgentDemo
//
//  TCA State Definition for Chat Feature
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

extension ChatFeature {
    @ObservableState
    struct State: Equatable {
        var messages: IdentifiedArrayOf<Message> = []
        var inputText: String = ""
        var isLoading: Bool = false
        var errorMessage: String? = nil
        var configuration: AIConfiguration = .default
        
        // Derived state
        var canSendMessage: Bool {
            !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && !configuration.apiKey.isEmpty
                && !isLoading
        }
    }
}
