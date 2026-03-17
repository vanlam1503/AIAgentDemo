//
//  AppView.swift
//  AIAgentDemo
//
//  Root App View with TCA Store
//  Created on March 17, 2026.
//

import SwiftUI
import ComposableArchitecture

struct AppView: View {
    @Bindable var store: StoreOf<AppFeature>
    
    var body: some View {
        NavigationStack {
            ChatView(store: store.scope(state: \.chat, action: \.chat))
                .navigationTitle("AI Chat")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            store.send(.openSettings)
                        } label: {
                            Image(systemName: "gearshape")
                        }
                    }
                    
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            store.send(.chat(.clearMessagesButtonTapped))
                        } label: {
                            Image(systemName: "trash")
                        }
                        .disabled(store.chat.messages.isEmpty)
                    }
                }
                .sheet(
                    item: $store.scope(state: \.settings, action: \.settings)
                ) { settingsStore in
                    SettingsView(store: settingsStore)
                }
        }
    }
}

#Preview {
    AppView(
        store: Store(initialState: AppFeature.State()) {
            AppFeature()
        }
    )
}
