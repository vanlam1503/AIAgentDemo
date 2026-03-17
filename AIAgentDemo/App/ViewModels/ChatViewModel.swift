//
//  ChatViewModel.swift
//  AIAgentDemo
//
//  Created on March 17, 2026.
//

import Foundation
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var configuration: AIConfiguration
    
    private let aiService: AIService
    private let keychainManager: KeychainManager
    
    init(
        aiService: AIService = OpenAIService(),
        keychainManager: KeychainManager = .shared
    ) {
        self.aiService = aiService
        self.keychainManager = keychainManager
        
        var config = AIConfiguration.default
        if let apiKey = keychainManager.openAIKey {
            config.apiKey = apiKey
        }
        self.configuration = config
    }
    
    func sendMessage() async {
        let messageText = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !messageText.isEmpty else { return }
        guard !configuration.apiKey.isEmpty else {
            errorMessage = "Please set your API key in Settings"
            return
        }
        
        inputText = ""
        errorMessage = nil
        isLoading = true
        
        let userMessage = Message.userMessage(messageText)
        messages.append(userMessage)
        
        let aiMessageId = UUID()
        let aiMessage = Message(
            id: aiMessageId,
            content: "",
            isUser: false,
            isStreaming: true
        )
        messages.append(aiMessage)
        
        do {
            _ = try await aiService.sendMessage(
                messageText,
                configuration: configuration
            ) { [weak self] chunk in
                Task { @MainActor in
                    guard let self = self else { return }
                    
                    if let index = self.messages.firstIndex(where: { $0.id == aiMessageId }) {
                        self.messages[index].content += chunk
                    }
                }
            }
            
            if let index = messages.firstIndex(where: { $0.id == aiMessageId }) {
                messages[index].isStreaming = false
            }
            
        } catch {
            messages.removeAll { $0.id == aiMessageId }
            
            if let aiError = error as? AIServiceError {
                errorMessage = aiError.errorDescription
            } else {
                errorMessage = "Failed to send message: \(error.localizedDescription)"
            }
        }
        
        isLoading = false
    }
    
    func clearMessages() {
        messages.removeAll()
        errorMessage = nil
    }
    
    func saveConfiguration() {
        keychainManager.openAIKey = configuration.apiKey
    }
    
    func loadConfiguration() {
        if let key = keychainManager.openAIKey {
            configuration.apiKey = key
        }
    }
}
