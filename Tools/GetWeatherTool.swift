import Foundation
import FoundationModels

struct GetWeatherTool: Tool {

    let name = "getWeather"
    let description = "Retrieve the current weather for a given city"

    @Generable
    struct Arguments {
        @Guide(description: "City name (e.g. Paris, London, Tokyo)")
        var city: String
    }

    func call(arguments: Arguments) async throws -> GeneratedContent {

        let city = arguments.city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? arguments.city
        let url = URL(string: "https://wttr.in/\(city)?format=j1")!

        let (data, _) = try await URLSession.shared.data(from: url)

        struct Response: Decodable {
            struct CurrentCondition: Decodable {
                let temp_C: String
                let weatherDesc: [Desc]
            }
            struct Desc: Decodable {
                let value: String
            }
            let current_condition: [CurrentCondition]
        }

        let decoded = try JSONDecoder().decode(Response.self, from: data)
        guard let current = decoded.current_condition.first else {
            throw URLError(.badServerResponse)
        }

        let outputString = """
        Current temperature: \(current.temp_C)°C.
        Condition: \(current.weatherDesc.first?.value ?? "Unknown").
        """

        print("🌤 Tool called for city:", arguments.city)
        print("🌤 Tool output:", outputString)

        // Return natural language content
        return GeneratedContent(outputString)
    }
}
