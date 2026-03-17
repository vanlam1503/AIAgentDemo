//
//  ChatFeature+Action.swift
//  AIAgentDemo
//
//  TCA Action Definition for Chat Feature
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

extension ChatFeature {
    @CasePathable
    enum Action: Equatable {
        // User Actions
        case inputTextChanged(String)
        case sendButtonTapped
        case clearMessagesButtonTapped
        case copyMessageTapped(Message)
        case configurationUpdated(AIConfiguration)
        
        // Internal Actions
        case sendMessageResponse(Result<String, AIServiceError>)
        case streamChunkReceived(messageId: UUID, chunk: String)
        case streamCompleted(messageId: UUID)
        case loadConfiguration
        case configurationLoaded(AIConfiguration?)
        
        // Delegate Actions
        case delegate(Delegate)
        
        enum Delegate: Equatable {
            case openSettings
        }
    }
}
