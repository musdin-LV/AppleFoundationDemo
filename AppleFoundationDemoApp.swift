//
//  AppleFoundationDemoApp.swift
//  AppleFoundationDemo
//
//  Created by Matthew USDIN on 09/02/2026.
//

import SwiftUI

// MARK: - Root menu

struct DemoMenuView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Simple demo") {
                    NavigationLink("Interact with object prompting") {
                        InteractWithObjectPromptingView()
                    }

                    NavigationLink("Not Clean Prompting (JSON)") {
                        NotCleanPromptingView()
                    }

                    NavigationLink("Clean Prompting (@Generable + @Guide)") {
                        CleanPromptingView()
                    }
                }

                 Section("Streaming") {
                     NavigationLink("Partial results (PartiallyGenerated)") {
                         StreamingPromptingView()
                     }
                 }

                 Section("Tools") {
                     NavigationLink("Tool Calling (Weather)") {
                         ToolCallingWeatherView()
                     }
                 }
            }
            .navigationTitle("Foundation Models Demo")
            .listStyle(.insetGrouped)
        }
    }
}

@main
struct AppleFoundationDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoMenuView()
        }
    }
}
