//
//  CleanPromptingView.swift
//  AppleFoundationDemo
//
//  Created by Matthew USDIN on 10/02/2026.
//

import SwiftUI
import FoundationModels


// MARK: - Guided generation model

@Generable
struct StoryTitleSuggestions {
    @Guide(
        description: """
            Liste de titres courts d'histoires pour enfants.
            Les titres doivent être en français,
            sans emojis,
            sans guillemets.
            """,
        .count(4)
    )
    var titles: [String]
}

// MARK: - View

struct CleanPromptingView: View {

    @State private var selectedSeed: StorySeed = Self.storySeeds[0]
    @State private var titles: [String] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private static let storySeeds: [StorySeed] = [
        .init(ageRange: "3–5 ans", theme: "animaux", mainCharacter: "un petit ours"),
        .init(ageRange: "6–8 ans", theme: "aventure", mainCharacter: "une pirate courageuse"),
        .init(ageRange: "8–10 ans", theme: "magie", mainCharacter: "un apprenti sorcier")
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {

                Picker("Seed", selection: $selectedSeed) {
                    ForEach(Self.storySeeds) { seed in
                        Text(seed.title).tag(seed)
                    }
                }
                .pickerStyle(.menu)

                if isLoading {
                    ProgressView("Génération en cours...")
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                if titles.isEmpty && !isLoading && errorMessage == nil {
                    ContentUnavailableView(
                        "Aucun titre",
                        systemImage: "sparkles",
                        description: Text("Choisis un seed puis génère des titres.")
                    )
                } else {
                    List {
                        Section("Résultat") {
                            ForEach(titles, id: \.self) { title in
                                Text(title)
                            }
                        }
                    }
                }

                Button("Générer (Guided)") {
                    Task { await generateTitles() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading)

            }
            .padding()
            .navigationTitle("Clean Prompting")
        }
    }

    @MainActor
    private func generateTitles() async {
        titles = []
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        let availability = SystemLanguageModel.default.availability
        guard case .available = availability else {
            errorMessage = "Model unavailable: \(availability)"
            return
        }

        let session = LanguageModelSession(model: .default)

        let prompt = """
        Tu es un auteur d'histoires pour enfants.
        Génère des titres courts, joyeux et mémorables.

        Contexte:
        - Âge: \(selectedSeed.ageRange)
        - Thème: \(selectedSeed.theme)
        - Personnage principal: \(selectedSeed.mainCharacter)
        """

        do {
            let response = try await session.respond(
                to: prompt,
                generating: StoryTitleSuggestions.self
            )

            titles = response.content.titles
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
