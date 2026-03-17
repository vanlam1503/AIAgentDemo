//
//  AIAgentDemoApp.swift
//  AIAgentDemo
//
//  App Entry Point with TCA
//  Created on March 17, 2026.
//

import SwiftUI
import ComposableArchitecture

@main
struct AIAgentDemoApp: App {
    let store = Store(initialState: AppFeature.State()) {
        AppFeature()
    }
    
    var body: some Scene {
        WindowGroup {
            AppView(store: store)
        }
        #if os(macOS)
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unified)
        #endif
    }
}
