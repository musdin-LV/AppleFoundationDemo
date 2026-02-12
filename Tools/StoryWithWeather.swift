//
//  StoryWithWeather.swift
//  AppleFoundationDemo
//
//  Created by Matthew USDIN on 12/02/2026.
//

import SwiftUI
import FoundationModels

// MARK: - Generated Model

@Generable
struct StoryWithWeather {
    var title: String
    var introduction: String
    var weatherIntegration: String
    var ending: String
}

// MARK: - View

struct ToolCallingWeatherView: View {

    @State private var city: String = "Paris"
    @State private var partial: StoryWithWeather.PartiallyGenerated?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private var titleValue: String { partial?.title ?? "" }
    private var introValue: String { partial?.introduction ?? "" }
    private var weatherValue: String { partial?.weatherIntegration ?? "" }
    private var endingValue: String { partial?.ending ?? "" }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {

                TextField("City (e.g. Paris)", text: $city)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)

                if isLoading {
                    ProgressView("Generating story...")
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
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

                    if let weather = partial?.weatherIntegration {
                        Text(weather)
                            .foregroundStyle(.blue)
                            .transition(.opacity)
                    }

                    if let ending = partial?.ending {
                        Text(ending)
                            .italic()
                            .transition(.opacity)
                    }

                    if partial == nil && !isLoading && errorMessage == nil {
                        ContentUnavailableView(
                            "No Story Yet",
                            systemImage: "cloud.sun",
                            description: Text("Entrer la nom d'une ville et générer une histoire basée sur la ville")
                        )
                    }
                }
                .animation(.easeInOut, value: titleValue)
                .animation(.easeInOut, value: introValue)
                .animation(.easeInOut, value: weatherValue)
                .animation(.easeInOut, value: endingValue)

                Button("Générer une histoire avec la météo de la ville") {
                    Task { await generateStory() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading || city.isEmpty)

            }
            .padding()
            .navigationTitle("Tool Calling Demo")
        }
    }

    @MainActor
    private func generateStory() async {

        partial = nil
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        let availability = SystemLanguageModel.default.availability
        guard case .available = availability else {
            errorMessage = "Model unavailable: \(availability)"
            return
        }

        // Inject tool here 👇
        let session = LanguageModelSession(
            model: .default,
            tools: [GetWeatherTool()]
        )

        let prompt = """
        Écris une courte histoire pour enfants en français.

        La météo doit fortement influencer l'ambiance de l'histoire.

        Si tu as besoin de connaître la météo réelle,
        tu DOIS appeler l'outil getWeather.

        Ville : \(city)
        """

        do {
            for try await snapshot in session.streamResponse(
                to: prompt,
                generating: StoryWithWeather.self
            ) {
                partial = snapshot.content
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
