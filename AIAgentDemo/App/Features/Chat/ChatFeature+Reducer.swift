//
//  ChatFeature+Reducer.swift
//  AIAgentDemo
//
//  TCA Reducer Implementation for Chat Feature
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

@Reducer
struct ChatFeature {
    @Dependency(\.aiService) var aiService
    @Dependency(\.keychainManager) var keychainManager
    @Dependency(\.uuid) var uuid
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            // MARK: - User Actions
            case let .inputTextChanged(text):
                state.inputText = text
                return .none
                
            case .sendButtonTapped:
                return sendMessage(state: &state)
                
            case .clearMessagesButtonTapped:
                state.messages.removeAll()
                state.errorMessage = nil
                return .none
                
            case let .copyMessageTapped(message):
                // Copy to clipboard handled by view
                return .none
                
            case let .configurationUpdated(configuration):
                state.configuration = configuration
                return .run { _ in
                    await keychainManager.saveAPIKey(configuration.apiKey)
                }
                
            // MARK: - Internal Actions
            case let .sendMessageResponse(.success(fullResponse)):
                state.isLoading = false
                return .none
                
            case let .sendMessageResponse(.failure(error)):
                state.isLoading = false
                state.errorMessage = error.errorDescription
                // Remove the streaming message on error
                state.messages.removeAll { $0.isStreaming }
                return .none
                
            case let .streamChunkReceived(messageId, chunk):
                if let index = state.messages.index(id: messageId) {
                    state.messages[index].content += chunk
                }
                return .none
                
            case let .streamCompleted(messageId):
                if let index = state.messages.index(id: messageId) {
                    state.messages[index].isStreaming = false
                }
                state.isLoading = false
                return .none
                
            case .loadConfiguration:
                return .run { send in
                    if let apiKey = await keychainManager.loadAPIKey() {
                        var config = AIConfiguration.default
                        config.apiKey = apiKey
                        await send(.configurationLoaded(config))
                    } else {
                        await send(.configurationLoaded(nil))
                    }
                }
                
            case let .configurationLoaded(configuration):
                if let configuration = configuration {
                    state.configuration = configuration
                }
                return .none
                
            // MARK: - Delegate Actions
            case .delegate:
                return .none
            }
        }
    }
    
    // MARK: - Private Helpers
    
    private func sendMessage(state: inout State) -> Effect<Action> {
        let messageText = state.inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !messageText.isEmpty else {
            return .none
        }
        
        guard !state.configuration.apiKey.isEmpty else {
            state.errorMessage = "Please set your API key in Settings"
            return .send(.delegate(.openSettings))
        }
        
        // Clear input and error
        state.inputText = ""
        state.errorMessage = nil
        state.isLoading = true
        
        // Add user message
        let userMessage = Message.userMessage(messageText)
        state.messages.append(userMessage)
        
        // Add streaming AI message
        let aiMessageId = uuid()
        let aiMessage = Message(
            id: aiMessageId,
            content: "",
            isUser: false,
            isStreaming: true
        )
        state.messages.append(aiMessage)
        
        let configuration = state.configuration
        
        return .run { send in
            do {
                let fullResponse = try await aiService.sendMessage(
                    messageText,
                    configuration
                ) { chunk in
                    Task {
                        await send(.streamChunkReceived(messageId: aiMessageId, chunk: chunk))
                    }
                }
                
                await send(.streamCompleted(messageId: aiMessageId))
                await send(.sendMessageResponse(.success(fullResponse)))
            } catch let error as AIServiceError {
                await send(.sendMessageResponse(.failure(error)))
            } catch {
                await send(.sendMessageResponse(.failure(.unknown(error.localizedDescription))))
            }
        }
    }
}
