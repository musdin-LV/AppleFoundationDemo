//
//  InteractWithObjectPrompting.swift
//  AppleFoundationDemo
//
//  Created by Matthew USDIN on 10/02/2026.
//

import SwiftUI
import FoundationModels

struct InteractWithObjectPromptingView: View {
    @State private var titles: [String] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    // @State private var session = LanguageModelSession() // session.isResponding

    private let seed = StorySeed(
        ageRange: "6–8",
        theme: "aventure",
        mainCharacter: "une pirate courageuse"
    )

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if isLoading {
                    ProgressView("Génération en cours...")
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }

                List(titles, id: \.self) { title in
                    Text(title)
                }

                Button("Générer des titres") {
                    Task {
                        await generateTitles()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading)
            }
            .padding()
            .navigationTitle("Histoires enfants")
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
        Propose 4 titres courts d’histoire pour enfants.
        Âge : \(seed.ageRange)
        Thème : \(seed.theme)
        Personnage principal : \(seed.mainCharacter)
        Réponds uniquement avec des titres séparés par des retours à la ligne.
        """

        do {
            let response = try await session.respond(to: prompt)
            titles = response.content
                .components(separatedBy: "\n")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
