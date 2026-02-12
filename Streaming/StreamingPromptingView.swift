//
//  StoryPreview.swift
//  AppleFoundationDemo
//
//  Created by Matthew USDIN on 11/02/2026.
//


//
//  StreamingPromptingView.swift
//  AppleFoundationDemo
//
//  Created by Matthew USDIN on 10/02/2026.
//

import SwiftUI
import FoundationModels

// MARK: - Generated model

@Generable
struct StoryPreview {
    var title: String
    var introduction: String
    var moral: String
}

// MARK: - View

struct StreamingPromptingView: View {

    @State private var selectedSeed: StorySeed = storySeeds[0]
    @State private var partial: StoryPreview.PartiallyGenerated? = nil
// StoryPreview.PartiallyGenerated c'est comme ->
//    struct PartiallyGenerated {
//        var title: String?
//        var introduction: String?
//        var moral: String?
//    }

    @State private var isLoading = false
    @State private var errorMessage: String?

    private var titleValue: String { partial?.title ?? "" }
    private var introValue: String { partial?.introduction ?? "" }
    private var moralValue: String { partial?.moral ?? "" }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {

                Picker("Seed", selection: $selectedSeed) {
                    ForEach(storySeeds) { seed in
                        Text(seed.title).tag(seed)
                    }
                }
                .pickerStyle(.menu)

                if isLoading {
                    ProgressView("Streaming...")
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }

                VStack(alignment: .leading, spacing: 12) {
                    if let title = partial?.title {
                        Text(title)
                            .font(.title2.bold())
                            .transition(.opacity)
                    }

                    if let intro = partial?.introduction {
                        Text(intro)
                            .transition(.opacity)
                    }

                    if let moral = partial?.moral {
                        Text("Morale : \(moral)")
                            .italic()
                            .transition(.opacity)
                    }
                }
                .animation(.easeInOut, value: titleValue)
                .animation(.easeInOut, value: introValue)
                .animation(.easeInOut, value: moralValue)

                Button("Générer en streaming") {
                    Task { await generateStreaming() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading)

            }
            .padding()
            .navigationTitle("Streaming Demo")
        }
    }

    @MainActor
    private func generateStreaming() async {
        partial = nil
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
        Écris une courte histoire pour enfants.

        Âge : \(selectedSeed.ageRange)
        Thème : \(selectedSeed.theme)
        Personnage principal : \(selectedSeed.mainCharacter)

        Histoire douce, positive et adaptée aux enfants.
        """

        do {
            /// Ne reçoit pas des `tokens` mais des snapshot successifs
            for try await snapshot in session.streamResponse(
                to: prompt,
                generating: StoryPreview.self
            ) {
                partial = snapshot.content
                print("** partial", partial ?? "")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
