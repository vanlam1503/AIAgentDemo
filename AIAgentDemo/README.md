# AIAgentDemo - AI Chat Application

**Platform:** iOS 17.0+  
**Framework:** SwiftUI + The Composable Architecture (TCA)  
**Architecture:** TCA with Modular Features  
**Status:** ✅ Ready to Build and Run

---

## 🎯 TCA Modular Architecture

This project uses **The Composable Architecture** with a **fully modularized structure**:
- ✅ Feature-based modules (Chat, Settings, App)
- ✅ Split files for State/Action/Reducer/Dependencies
- ✅ Type-safe composition and state management
- ✅ Dependency injection for testability
- ✅ Clear separation of concerns

📚 **See [TCA_MODULAR_ARCHITECTURE.md](TCA_MODULAR_ARCHITECTURE.md) for complete guide**

---

## 🚀 Quick Start

### Open and Run
```bash
# Project is already open in Xcode!
# Or open it manually:
open AIAgentDemo.xcodeproj
```

### Build and Run
1. Select `AIAgentDemo` scheme
2. Choose `iPhone 15` simulator
3. Press `⌘ + R`

### Configure
1. Tap ⚙️ Settings
2. Enter OpenAI API key
3. Select model
4. Start chatting!

---

## ✨ Features

- ✅ Real-time AI chat with streaming responses
- ✅ Secure API key storage (Keychain)
- ✅ Multiple AI models (GPT-4o, GPT-4o Mini)
- ✅ Clean SwiftUI interface
- ✅ Error handling
- ✅ Message history
- ✅ Copy message functionality
- ✅ Dark mode support

---

## 📁 Project Structure

```
App/
├── AIAgentDemoApp.swift       # App entry point
├── Models/                     # Data models
│   ├── Message.swift
│   └── AIProvider.swift
├── Services/                   # Business services
│   ├── AIService.swift
│   ├── OpenAIService.swift
│   └── KeychainManager.swift
├── ViewModels/                 # MVVM view models
│   └── ChatViewModel.swift
├── Views/                      # SwiftUI views
│   ├── ChatView.swift
│   ├── MessageRow.swift
│   └── SettingsView.swift
├── Assets.xcassets/            # App resources
└── Info.plist                  # Configuration
```

---

## 🛠 Technical Details

### Architecture
- **Pattern:** MVVM (Model-View-ViewModel)
- **UI Framework:** SwiftUI
- **Concurrency:** Async/await
- **Networking:** URLSession with streaming
- **Security:** Keychain Services

### Key Technologies
- SwiftUI for declarative UI
- Combine for reactive programming
- Server-Sent Events (SSE) for streaming
- Protocol-oriented design
- @MainActor for thread safety

---

## 🔐 Security

- API keys stored in **Keychain** (encrypted)
- Never stored in UserDefaults or files
- Secure communication via HTTPS
- No logging of sensitive data

---

## 💰 Cost

### Development
- **Free** - All tools included with Xcode

### Runtime
- GPT-4o Mini: ~$0.01 per conversation
- GPT-4o: ~$0.05 per conversation

---

## 📚 Documentation

- **BUILD_INSTRUCTIONS.md** - Detailed build guide
- **COMPLETION.md** - Project completion status
- **project.yml** - XcodeGen configuration

---

## 🎯 Learning Value

This project demonstrates:
1. Real OpenAI API integration
2. Streaming response handling
3. SwiftUI best practices
4. MVVM architecture
5. Secure credential management
6. Modern async/await patterns
7. Protocol-oriented design

---

## 🔧 Requirements

- macOS 14.0+ (Sonoma)
- Xcode 15.0+
- iOS 17.0+ Simulator/Device
- OpenAI API Key

---

## 🎨 Customization

### Change Colors
Edit `ChatView.swift` and `MessageRow.swift`

### Add Features
- Message persistence (CoreData)
- Multiple conversations
- Voice input
- Export history

### Extend Services
Implement `AIService` protocol for other providers

---

## 🐛 Troubleshooting

### Build Errors
- Clean: `⌘ + Shift + K`
- Check deployment target: iOS 17.0+

### Runtime Issues
- Verify API key is valid
- Check internet connection
- Review error messages

---

## 📖 Code Examples

### Send Message
```swift
let viewModel = ChatViewModel()
await viewModel.sendMessage()
```

### Configure API
```swift
var config = AIConfiguration.default
config.apiKey = "sk-..."
config.model = .gpt4oMini
```

### Secure Storage
```swift
KeychainManager.shared.openAIKey = "sk-..."
let key = KeychainManager.shared.openAIKey
```

---

## 🎓 Resources

- [OpenAI API Docs](https://platform.openai.com/docs)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [Keychain Services](https://developer.apple.com/documentation/security/keychain_services)

---

## 📝 License

Internal research project - For educational purposes

---

## ✅ Status

- **Project Generation:** ✅ Complete
- **Source Code:** ✅ 11 Swift files
- **Documentation:** ✅ Complete
- **Build Status:** ✅ Ready
- **Test Status:** ⏳ Ready to test

---

**Created:** March 17, 2026  
**Version:** 1.0  
**Ready to use!** 🚀
