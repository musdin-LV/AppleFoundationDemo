//
//  Prompting.swift
//  AppleFoundationDemo
//
//  Created by Matthew USDIN on 09/02/2026.
//

import FoundationModels
import Playgrounds

#Playground {
    let session = LanguageModelSession()
    let response = try await session.respond(
        to: "Donne moi une liste de noms pour histoire pour enfants. Réponds uniquement avec des titres")
    print(response.content)
}
