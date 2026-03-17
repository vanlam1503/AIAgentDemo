//
//  SettingsFeature+Action.swift
//  AIAgentDemo
//
//  TCA Action Definition for Settings Feature
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

extension SettingsFeature {
    @CasePathable
    enum Action: Equatable {
        // User Actions
        case apiKeyChanged(String)
        case providerChanged(AIProvider)
        case modelChanged(AIModel)
        case temperatureChanged(Double)
        case maxTokensChanged(Int)
        case toggleAPIKeyVisibility
        case saveButtonTapped
        case dismissButtonTapped
        
        // Internal Actions
        case saveConfiguration
        case configurationSaved
        case loadConfiguration
        case configurationLoaded(AIConfiguration?)
        
        // Delegate Actions
        case delegate(Delegate)
        
        enum Delegate: Equatable {
            case configurationUpdated(AIConfiguration)
            case dismiss
        }
    }
}
