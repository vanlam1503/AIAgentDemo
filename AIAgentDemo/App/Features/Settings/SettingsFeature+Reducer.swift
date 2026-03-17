//
//  SettingsFeature+Reducer.swift
//  AIAgentDemo
//
//  TCA Reducer Implementation for Settings Feature
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

@Reducer
struct SettingsFeature {
    @Dependency(\.keychainManager) var keychainManager
    @Dependency(\.dismiss) var dismiss
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            // MARK: - User Actions
            case let .apiKeyChanged(apiKey):
                state.configuration.apiKey = apiKey
                return .none
                
            case let .providerChanged(provider):
                state.configuration.provider = provider
                // Reset model when provider changes
                state.configuration.model = provider.defaultModel
                return .none
                
            case let .modelChanged(model):
                state.configuration.model = model
                return .none
                
            case let .temperatureChanged(temperature):
                state.configuration.temperature = temperature
                return .none
                
            case let .maxTokensChanged(maxTokens):
                state.configuration.maxTokens = maxTokens
                return .none
                
            case .toggleAPIKeyVisibility:
                state.isAPIKeyVisible.toggle()
                return .none
                
            case .saveButtonTapped:
                return .send(.saveConfiguration)
                
            case .dismissButtonTapped:
                return .send(.delegate(.dismiss))
                
            // MARK: - Internal Actions
            case .saveConfiguration:
                let configuration = state.configuration
                return .run { send in
                    await keychainManager.saveAPIKey(configuration.apiKey)
                    await send(.configurationSaved)
                }
                
            case .configurationSaved:
                state.showingSaveConfirmation = true
                return .concatenate(
                    .send(.delegate(.configurationUpdated(state.configuration))),
                    .run { _ in
                        try await Task.sleep(for: .seconds(1.5))
                    }
                    .cancellable(id: CancelID.saveConfirmation),
                    .run { _ in
                        await dismiss()
                    }
                )
                
            case .loadConfiguration:
                return .run { send in
                    if let apiKey = await keychainManager.loadAPIKey() {
                        var config = AIConfiguration.default
                        config.apiKey = apiKey
                        await send(.configurationLoaded(config))
                    } else {
                        await send(.configurationLoaded(nil))
                    }
                }
                
            case let .configurationLoaded(configuration):
                if let configuration = configuration {
                    state.configuration = configuration
                }
                return .none
                
            // MARK: - Delegate Actions
            case .delegate:
                return .none
            }
        }
    }
    
    enum CancelID {
        case saveConfirmation
    }
}
