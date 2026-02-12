//
//  StorySeed.swift
//  AppleFoundationDemo
//
//  Created by Matthew USDIN on 10/02/2026.
//

import Foundation

struct StorySeed: Identifiable, Hashable {
    let id = UUID()
    let ageRange: String
    let theme: String
    let mainCharacter: String

    var title: String {
           "\(ageRange) • \(theme) • \(mainCharacter)"
       }
}
let storySeeds: [StorySeed] = [
    .init(ageRange: "3–5", theme: "animaux", mainCharacter: "un petit ours"),
    .init(ageRange: "6–8", theme: "aventure", mainCharacter: "une pirate courageuse"),
    .init(ageRange: "8–10", theme: "magie", mainCharacter: "un apprenti sorcier")
]
