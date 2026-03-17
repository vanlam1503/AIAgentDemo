//
//  AIProvider.swift
//  AIAgentDemo
//
//  Created on March 17, 2026.
//

import Foundation

enum AIProvider: String, CaseIterable, Identifiable, Equatable {
    case openAI = "OpenAI"
    
    var id: String { rawValue }
    
    var models: [AIModel] {
        switch self {
        case .openAI:
            return [
                AIModel(id: "gpt-4o", name: "GPT-4o", provider: .openAI),
                AIModel(id: "gpt-4o-mini", name: "GPT-4o Mini", provider: .openAI),
            ]
        }
    }
    
    var defaultModel: AIModel {
        models.first!
    }
}

struct AIModel: Identifiable, Hashable {
    let id: String
    let name: String
    let provider: AIProvider
    
    var displayName: String {
        "\(name) (\(provider.rawValue))"
    }
}

struct AIConfiguration: Equatable {
    var provider: AIProvider
    var model: AIModel
    var apiKey: String
    var temperature: Double
    var maxTokens: Int
    
    static let `default` = AIConfiguration(
        provider: .openAI,
        model: AIProvider.openAI.defaultModel,
        apiKey: "",
        temperature: 0.7,
        maxTokens: 2000
    )
}
