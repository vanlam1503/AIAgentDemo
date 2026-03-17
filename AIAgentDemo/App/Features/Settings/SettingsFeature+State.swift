//
//  SettingsFeature+State.swift
//  AIAgentDemo
//
//  TCA State Definition for Settings Feature
//  Created on March 17, 2026.
//

import Foundation
import ComposableArchitecture

extension SettingsFeature {
    @ObservableState
    struct State: Equatable {
        var configuration: AIConfiguration
        var isAPIKeyVisible: Bool = false
        var showingSaveConfirmation: Bool = false
        
        // Validation
        var isAPIKeyValid: Bool {
            !configuration.apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
}
