//
//  Message.swift
//  AIAgentDemo
//
//  Created on March 17, 2026.
//

import Foundation

/// Represents a chat message in the conversation
struct Message: Identifiable, Equatable {
    let id: UUID
    var content: String
    let isUser: Bool
    let timestamp: Date
    var isStreaming: Bool
    
    init(
        id: UUID = UUID(),
        content: String,
        isUser: Bool,
        timestamp: Date = Date(),
        isStreaming: Bool = false
    ) {
        self.id = id
        self.content = content
        self.isUser = isUser
        self.timestamp = timestamp
        self.isStreaming = isStreaming
    }
    
    static func userMessage(_ content: String) -> Message {
        Message(content: content, isUser: true)
    }
    
    static func assistantMessage(_ content: String, streaming: Bool = false) -> Message {
        Message(content: content, isUser: false, isStreaming: streaming)
    }
}

extension Message {
    static let preview: [Message] = [
        .userMessage("Hello! Can you help me understand SwiftUI?"),
        .assistantMessage("Of course! SwiftUI is Apple's declarative framework for building user interfaces."),
    ]
}
