# Enabling Swift Macros in Xcode

## The Issue

Xcode requires you to **trust** Swift macros before they can be used. TCA uses several macro packages that need to be enabled.

---

## Solution: Trust the Macros

### Method 1: In Xcode (Recommended)

1. **Close and Reopen Xcode**
   ```bash
   killall Xcode
   open AIAgentDemo.xcodeproj
   ```

2. **Xcode will show a dialog:**
   ```
   "AIAgentDemo" wants to use macros from the following packages:
   - ComposableArchitectureMacros
   - CasePathsMacros
   - DependenciesMacrosPlugin
   - PerceptionMacros
   ```

3. **Click "Trust & Enable"** for each macro package

4. **Build the project** (`⌘ + B`)

---

### Method 2: Manual Configuration

If the dialog doesn't appear, manually enable them:

1. **In Xcode, go to:**
   - Product → Scheme → Edit Scheme...
   - Or: Build Settings tab

2. **Search for:** `ENABLE_USER_SCRIPT_SANDBOXING`

3. **Set to:** `NO` (already done in project.yml)

4. **Clean Build Folder:**
   - Product → Clean Build Folder (`⌘ + Shift + K`)

5. **Restart Xcode:**
   ```bash
   killall Xcode
   open AIAgentDemo.xcodeproj
   ```

6. **Build again** (`⌘ + B`)

---

### Method 3: Terminal Fix

```bash
# Navigate to project
cd /Users/lamlv5/Desktop/OKR1_2026/AIAgentDemo

# Clean derived data
rm -rf ~/Library/Developer/Xcode/DerivedData/AIAgentDemo-*

# Regenerate project
xcodegen generate

# Reopen Xcode
killall Xcode
open AIAgentDemo.xcodeproj
```

Then click "Trust & Enable" when prompted.

---

## What These Macros Do

### 1. ComposableArchitectureMacros
- `@Reducer` - Creates reducer boilerplate
- `@ObservableState` - Makes state observable
- Generates action paths

### 2. CasePathsMacros
- `@CasePathable` - Creates key paths for enum cases
- Used by TCA for action routing

### 3. DependenciesMacrosPlugin
- `@Dependency` - Injects dependencies
- `@DependencyClient` - Creates testable clients

### 4. PerceptionMacros
- `@Perceptible` - SwiftUI observation
- Used for state changes

---

## Quick Fix Commands

```bash
# 1. Clean everything
cd /Users/lamlv5/Desktop/OKR1_2026/AIAgentDemo
rm -rf ~/Library/Developer/Xcode/DerivedData/AIAgentDemo-*
rm -rf .build

# 2. Regenerate
xcodegen generate

# 3. Restart Xcode
killall Xcode && sleep 2 && open AIAgentDemo.xcodeproj

# 4. When Xcode opens, click "Trust & Enable" for all macros

# 5. Build (⌘ + B)
```

---

## Verification

After enabling macros, verify they work:

```swift
// This should compile without errors:
@Reducer
struct TestFeature {
    @ObservableState
    struct State: Equatable {
        var count = 0
    }
    
    enum Action {
        case increment
    }
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .increment:
                state.count += 1
                return .none
            }
        }
    }
}
```

---

## Troubleshooting

### Still Getting Errors?

1. **Check Xcode version:**
   - TCA requires Xcode 15.0+
   - Check: Xcode → About Xcode

2. **Verify Swift version:**
   ```bash
   swift --version
   # Should be 5.9 or later
   ```

3. **Clean everything:**
   ```bash
   # Delete all caches
   rm -rf ~/Library/Developer/Xcode/DerivedData/*
   rm -rf ~/Library/Caches/org.swift.swiftpm/*
   
   # Regenerate
   cd /Users/lamlv5/Desktop/OKR1_2026/AIAgentDemo
   xcodegen generate
   ```

4. **Check package resolution:**
   - File → Packages → Reset Package Caches
   - File → Packages → Resolve Package Versions

---

## Why This Happens

Swift macros can execute code during compilation, so Xcode requires explicit user permission for security reasons. This is a one-time setup per project.

---

## After Enabling

Once macros are enabled:
- ✅ TCA will compile successfully
- ✅ `@Reducer` and `@ObservableState` will work
- ✅ Dependency injection will function
- ✅ You can build and run the app

---

**Status:** Configuration updated. Now restart Xcode and trust the macros! 🚀

**Updated:** March 17, 2026
