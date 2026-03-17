//
//  AIService.swift
//  AIAgentDemo
//
//  Created on March 17, 2026.
//

import Foundation

protocol AIService {
    func sendMessage(
        _ message: String,
        configuration: AIConfiguration,
        onChunk: @escaping (String) -> Void
    ) async throws -> String
}

enum AIServiceError: LocalizedError, Equatable {
    case invalidAPIKey
    case invalidResponse
    case networkError(Error)
    case rateLimitExceeded
    case modelNotAvailable
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidAPIKey:
            return "Invalid API key. Please check your settings."
        case .invalidResponse:
            return "Received invalid response from AI service."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .rateLimitExceeded:
            return "Rate limit exceeded. Please try again later."
        case .modelNotAvailable:
            return "Selected model is not available."
        case .unknown(let message):
            return "Unknown error: \(message)"
        }
    }
    
    static func == (lhs: AIServiceError, rhs: AIServiceError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidAPIKey, .invalidAPIKey):
            return true
        case (.invalidResponse, .invalidResponse):
            return true
        case (.networkError(let lhsError), .networkError(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
        case (.rateLimitExceeded, .rateLimitExceeded):
            return true
        case (.modelNotAvailable, .modelNotAvailable):
            return true
        case (.unknown(let lhsMsg), .unknown(let rhsMsg)):
            return lhsMsg == rhsMsg
        default:
            return false
        }
    }
}
