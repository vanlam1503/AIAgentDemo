//
//  ChatFeature+Dependencies.swift
//  AIAgentDemo
//
//  TCA Dependencies for Chat Feature
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

// MARK: - AI Service Dependency

extension DependencyValues {
    var aiService: AIServiceClient {
        get { self[AIServiceClientKey.self] }
        set { self[AIServiceClientKey.self] = newValue }
    }
    
    var keychainManager: KeychainManagerClient {
        get { self[KeychainManagerClientKey.self] }
        set { self[KeychainManagerClientKey.self] = newValue }
    }
}

// MARK: - AI Service Client

struct AIServiceClient {
    var sendMessage: @Sendable (String, AIConfiguration, @escaping (String) -> Void) async throws -> String
}

extension AIServiceClient: DependencyKey {
    static let liveValue = AIServiceClient(
        sendMessage: { message, configuration, onChunk in
            let service = OpenAIService()
            return try await service.sendMessage(message, configuration: configuration, onChunk: onChunk)
        }
    )
    
    static let testValue = AIServiceClient(
        sendMessage: { _, _, _ in
            "Test response"
        }
    )
}

private enum AIServiceClientKey: DependencyKey {
    static let liveValue = AIServiceClient.liveValue
    static let testValue = AIServiceClient.testValue
}

// MARK: - Keychain Manager Client

struct KeychainManagerClient {
    var loadAPIKey: @Sendable () -> String?
    var saveAPIKey: @Sendable (String) -> Void
}

extension KeychainManagerClient: DependencyKey {
    static let liveValue = KeychainManagerClient(
        loadAPIKey: {
            KeychainManager.shared.openAIKey
        },
        saveAPIKey: { apiKey in
            KeychainManager.shared.openAIKey = apiKey
        }
    )
    
    static let testValue = KeychainManagerClient(
        loadAPIKey: { "test-api-key" },
        saveAPIKey: { _ in }
    )
}

private enum KeychainManagerClientKey: DependencyKey {
    static let liveValue = KeychainManagerClient.liveValue
    static let testValue = KeychainManagerClient.testValue
}
