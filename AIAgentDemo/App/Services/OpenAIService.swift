//
//  OpenAIService.swift
//  AIAgentDemo
//
//  Created on March 17, 2026.
//

import Foundation

class OpenAIService: AIService {
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    func sendMessage(
        _ message: String,
        configuration: AIConfiguration,
        onChunk: @escaping (String) -> Void
    ) async throws -> String {
        guard !configuration.apiKey.isEmpty else {
            throw AIServiceError.invalidAPIKey
        }
        
        let url = URL(string: baseURL)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(configuration.apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "model": configuration.model.id,
            "messages": [
                ["role": "user", "content": message]
            ],
            "temperature": configuration.temperature,
            "max_tokens": configuration.maxTokens,
            "stream": true
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (asyncBytes, response) = try await URLSession.shared.bytes(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401:
            throw AIServiceError.invalidAPIKey
        case 429:
            throw AIServiceError.rateLimitExceeded
        case 404:
            throw AIServiceError.modelNotAvailable
        default:
            throw AIServiceError.unknown("HTTP \(httpResponse.statusCode)")
        }
        
        var fullResponse = ""
        
        for try await line in asyncBytes.lines {
            guard line.hasPrefix("data: ") else { continue }
            
            let jsonString = String(line.dropFirst(6))
            
            if jsonString == "[DONE]" { break }
            
            guard let data = jsonString.data(using: .utf8),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let choices = json["choices"] as? [[String: Any]],
                  let delta = choices.first?["delta"] as? [String: Any],
                  let content = delta["content"] as? String else {
                continue
            }
            
            fullResponse += content
            onChunk(content)
        }
        
        return fullResponse
    }
}
