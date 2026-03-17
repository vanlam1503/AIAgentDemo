# TCA Architecture Guide

## Overview

This project has been refactored to use **The Composable Architecture (TCA)** from Point-Free. TCA provides a consistent and understandable way to build applications with composition, testing, and ergonomics in mind.

---

## What is TCA?

The Composable Architecture (TCA) is a library for building applications with:

- **State Management:** Single source of truth
- **Composition:** Break large features into smaller ones
- **Side Effects:** Handle complex async operations
- **Testing:** Easy to test business logic
- **Ergonomics:** SwiftUI-friendly API

---

## Architecture Components

### 1. State (@ObservableState)
```swift
@ObservableState
struct State: Equatable {
    var messages: [Message] = []
    var inputText: String = ""
    var isLoading: Bool = false
    var errorMessage: String?
    var configuration: AIConfiguration
    var showSettings: Bool = false
}
```

**Purpose:** Represents the entire state of the feature
**Benefits:** 
- Single source of truth
- Equatable for change detection
- Observable for SwiftUI binding

### 2. Action
```swift
enum Action: BindableAction {
    case binding(BindingAction<State>)
    case sendMessageTapped
    case clearMessagesTapped
    case messageReceived(String)
    case messageSendingCompleted
    case messageSendingFailed(AIServiceError)
}
```

**Purpose:** Represents all actions that can happen
**Benefits:**
- Explicit user interactions
- Clear side effect results
- Easy to track data flow

### 3. Reducer (@Reducer)
```swift
@Reducer
struct ChatFeature {
    var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .sendMessageTapped:
                // Business logic here
                return .run { send in
                    // Side effects here
                }
            }
        }
    }
}
```

**Purpose:** Handles state mutations and side effects
**Benefits:**
- Pure business logic
- Testable without UI
- Composable with other reducers

### 4. Store
```swift
let store = Store(initialState: ChatFeature.State()) {
    ChatFeature()
}
```

**Purpose:** Runtime that powers the feature
**Benefits:**
- Drives the entire feature
- Handles action dispatch
- Manages state updates

---

## Key Changes from MVVM

### Before (MVVM)
```swift
@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var inputText: String = ""
    
    func sendMessage() async {
        // Imperative logic
        messages.append(userMessage)
        // More mutations...
    }
}

struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()
    
    var body: some View {
        // Use viewModel
    }
}
```

### After (TCA)
```swift
@Reducer
struct ChatFeature {
    @ObservableState
    struct State: Equatable {
        var messages: [Message] = []
        var inputText: String = ""
    }
    
    enum Action {
        case sendMessageTapped
    }
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .sendMessageTapped:
                return .run { send in
                    // Side effects
                }
            }
        }
    }
}

struct ChatView: View {
    @Bindable var store: StoreOf<ChatFeature>
    
    var body: some View {
        // Use store
    }
}
```

---

## Benefits of TCA in This Project

### 1. Testability
```swift
@Test func testSendMessage() async {
    let store = TestStore(initialState: ChatFeature.State()) {
        ChatFeature()
    }
    
    await store.send(.sendMessageTapped) {
        $0.isLoading = true
    }
    
    await store.receive(.messageReceived("Hello")) {
        $0.messages.last?.content = "Hello"
    }
}
```

### 2. Clear Data Flow
- Actions are explicit events
- State mutations are predictable
- Effects are isolated

### 3. Composition
```swift
@Reducer
struct AppFeature {
    @ObservableState
    struct State {
        var chat: ChatFeature.State
        var settings: SettingsFeature.State
    }
    
    enum Action {
        case chat(ChatFeature.Action)
        case settings(SettingsFeature.Action)
    }
    
    var body: some ReducerOf<Self> {
        Scope(state: \.chat, action: \.chat) {
            ChatFeature()
        }
        Scope(state: \.settings, action: \.settings) {
            SettingsFeature()
        }
    }
}
```

### 4. Side Effect Management
```swift
return .run { send in
    do {
        try await aiService.sendMessage(text) { chunk in
            await send(.messageReceived(chunk))
        }
        await send(.messageSendingCompleted)
    } catch {
        await send(.messageSendingFailed(error))
    }
}
```

**Benefits:**
- Cancellable effects
- Structured concurrency
- Testable without mocks

---

## Dependency Injection

### Before
```swift
class ChatViewModel {
    private let aiService: AIService
    
    init(aiService: AIService = OpenAIService()) {
        self.aiService = aiService
    }
}
```

### After
```swift
extension AIService: DependencyKey {
    public static let liveValue: AIService = OpenAIService()
}

extension DependencyValues {
    var aiService: AIService {
        get { self[AIService.self] }
        set { self[AIService.self] = newValue }
    }
}

@Reducer
struct ChatFeature {
    @Dependency(\.aiService) var aiService
}
```

**Benefits:**
- Easy to override in tests
- No need for manual injection
- Consistent across features

---

## File Structure

```
App/
├── Features/                       # TCA Features
│   └── ChatFeature.swift          # Main chat reducer
├── Models/                         # Data models (Equatable)
│   ├── Message.swift
│   └── AIProvider.swift
├── Services/                       # Dependencies
│   ├── AIService.swift
│   ├── OpenAIService.swift
│   └── KeychainManager.swift
├── Views/                          # SwiftUI views
│   ├── ChatView.swift             # Uses Store
│   ├── MessageRow.swift
│   └── SettingsView.swift
└── AIAgentDemoApp.swift           # App entry with Store
```

---

## Testing Example

```swift
import ComposableArchitecture
import XCTest

@MainActor
final class ChatFeatureTests: XCTestCase {
    func testSendMessage() async {
        let store = TestStore(initialState: ChatFeature.State()) {
            ChatFeature()
        } withDependencies: {
            $0.aiService = MockAIService()
        }
        
        await store.send(.sendMessageTapped) {
            $0.inputText = ""
            $0.isLoading = true
            $0.messages = [.userMessage("Hello")]
        }
        
        await store.receive(.messageReceived("Hi")) {
            $0.messages.last?.content = "Hi"
        }
        
        await store.receive(.messageSendingCompleted) {
            $0.isLoading = false
            $0.messages.last?.isStreaming = false
        }
    }
}
```

---

## Common Patterns

### 1. Sending Actions
```swift
Button("Send") {
    store.send(.sendMessageTapped)
}
```

### 2. Binding State
```swift
TextField("Message", text: $store.inputText)
```

### 3. Observing State
```swift
if store.isLoading {
    ProgressView()
}
```

### 4. Running Effects
```swift
return .run { send in
    await send(.actionName)
}
```

---

## Resources

- **TCA Documentation:** https://pointfreeco.github.io/swift-composable-architecture/
- **Point-Free Videos:** https://www.pointfree.co/collections/composable-architecture
- **GitHub:** https://github.com/pointfreeco/swift-composable-architecture
- **Examples:** https://github.com/pointfreeco/swift-composable-architecture/tree/main/Examples

---

## Migration Checklist

- [x] Added TCA dependency to project.yml
- [x] Created ChatFeature reducer
- [x] Converted ChatViewModel to ChatFeature.State
- [x] Created Action enum for all user interactions
- [x] Implemented Reducer with business logic
- [x] Updated ChatView to use Store
- [x] Added dependency injection for AIService
- [x] Made models Equatable for TCA
- [x] Updated app entry point with Store

---

## Next Steps

### Enhance Testing
1. Add unit tests for ChatFeature
2. Test all actions and state mutations
3. Mock AI service for deterministic tests

### Add More Features
1. Create SettingsFeature reducer
2. Add MessageHistoryFeature
3. Implement ConversationListFeature

### Advanced Patterns
1. Add navigation with TCA
2. Implement persistence layer
3. Add analytics tracking
4. Create shared state between features

---

**Updated:** March 17, 2026  
**Architecture:** The Composable Architecture (TCA)  
**Version:** TCA 1.15.0+
