//
//  NotCleanPromptingView.swift
//  AppleFoundationDemo
//
//  Created by Matthew USDIN on 10/02/2026.
//

import SwiftUI
import FoundationModels

// MARK: - DTO (JSON decoding)

private struct StoryTitleSuggestionsDTO: Decodable {
    let titles: [String]
}

// MARK: - Naive JSON extraction (intentionally fragile)

private func extractFirstJSONData(from raw: String) throws -> Data {
    let cleaned = raw
        .replacingOccurrences(of: "```json", with: "")
        .replacingOccurrences(of: "```", with: "")
        .trimmingCharacters(in: .whitespacesAndNewlines)

    guard
        let start = cleaned.firstIndex(of: "{"),
        let end = cleaned.lastIndex(of: "}")
    else {
        throw NSError(
            domain: "NotCleanPrompting",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: "No JSON object found"]
        )
    }

    let jsonString = String(cleaned[start...end])
    return Data(jsonString.utf8)
}

// MARK: - SwiftUI View

struct NotCleanPromptingView: View {

    @State private var rawResponse: String = ""
    @State private var decodedTitles: [String] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {

                if isLoading {
                    ProgressView("Génération en cours...")
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                if !rawResponse.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("RAW Response")
                            .font(.headline)
                        ScrollView {
                            Text(rawResponse)
                                .font(.system(.footnote, design: .monospaced))
                        }
                        .frame(height: 120)
                    }
                }

                if !decodedTitles.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Decoded Titles")
                            .font(.headline)

                        ForEach(decodedTitles, id: \.self) { title in
                            Text("• \(title)")
                        }
                    }
                }

                Button("Générer (JSON sale)") {
                    Task { await generate() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading)
            }
            .padding()
            .navigationTitle("Not Clean Prompting")
        }
    }

// MARK: - Generate

    @MainActor
    private func generate() async {
        rawResponse = ""
        decodedTitles = []
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        let availability = SystemLanguageModel.default.availability
        guard case availability = .available else {
            errorMessage = "Model unavailable: \(availability)"
            return
        }

        let session = LanguageModelSession(model: .default)

        let prompt = """
        Génère une liste de suggestions de titres pour une histoire pour enfants.

        IMPORTANT:
        - Réponds STRICTEMENT au format JSON
        - Une seule clé: "titles"
        - PAS de préambule
        - PAS d'explication
        - PAS de backticks

        Exemple:
        {"titles": ["Titre 1", "Titre 2", "Titre 3"]}
        """

        do {
            let response = try await session.respond(to: prompt)

            rawResponse = response.content

            let data = try extractFirstJSONData(from: response.content)
            let dto = try JSONDecoder().decode(
                StoryTitleSuggestionsDTO.self,
                from: data
            )

            decodedTitles = dto.titles

        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
