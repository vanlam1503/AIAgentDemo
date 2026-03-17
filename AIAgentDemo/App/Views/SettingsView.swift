//
//  SettingsView.swift
//  AIAgentDemo
//
//  TCA-based Settings View
//  Created on March 17, 2026.
//

import SwiftUI
import ComposableArchitecture

struct SettingsView: View {
    @Bindable var store: StoreOf<SettingsFeature>
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Model", selection: $store.configuration.model.sending(\.modelChanged)) {
                        ForEach(store.configuration.provider.models) { model in
                            Text(model.name).tag(model)
                        }
                    }
                } header: {
                    Text("Model")
                }
                
                Section {
                    HStack {
                        if store.isAPIKeyVisible {
                            TextField("API Key", text: $store.configuration.apiKey.sending(\.apiKeyChanged))
                                .textContentType(.password)
                                #if os(iOS)
                                .autocapitalization(.none)
                                #endif
                                .font(.system(.body, design: .monospaced))
                        } else {
                            SecureField("API Key", text: $store.configuration.apiKey.sending(\.apiKeyChanged))
                                .textContentType(.password)
                                #if os(iOS)
                                .autocapitalization(.none)
                                #endif
                                .font(.system(.body, design: .monospaced))
                        }
                        
                        Button {
                            store.send(.toggleAPIKeyVisibility)
                        } label: {
                            Image(systemName: store.isAPIKeyVisible ? "eye.slash" : "eye")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Button("Save API Key") {
                        store.send(.saveButtonTapped)
                    }
                    .disabled(!store.isAPIKeyValid)
                    
                    if store.showingSaveConfirmation {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("API Key Saved!")
                                .foregroundColor(.green)
                        }
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                } header: {
                    Text("Authentication")
                } footer: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your API key is stored securely in Keychain")
                        Link("Get OpenAI API Key →", destination: URL(string: "https://platform.openai.com/api-keys")!)
                    }
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Temperature")
                            Spacer()
                            Text(String(format: "%.1f", store.configuration.temperature))
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $store.configuration.temperature.sending(\.temperatureChanged), in: 0...2, step: 0.1)
                    }
                    
                    Stepper("Max Tokens: \(store.configuration.maxTokens)",
                            value: $store.configuration.maxTokens.sending(\.maxTokensChanged),
                            in: 100...4000,
                            step: 100)
                    
                } header: {
                    Text("Advanced")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        store.send(.dismissButtonTapped)
                    }
                }
            }
            .onAppear {
                store.send(.loadConfiguration)
            }
        }
    }
}

#Preview {
    SettingsView(
        store: Store(initialState: SettingsFeature.State(configuration: .default)) {
            SettingsFeature()
        }
    )
}
