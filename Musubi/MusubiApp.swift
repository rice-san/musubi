//
//  MusubiApp.swift
//  Musubi
//
//  Created by Royston Martha on 12/11/22.
//

import SwiftUI
import SwiftData

@main
struct MusubiApp: App {
    
    var sharedModelContainer: ModelContainer {
        let schema = Schema([
            Words.self,
            Kanji.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
    @State private var word = Words(word: "巡回監督", readings: ["じゅん", "かい", "かん", "とく"], meaning: "circuit overseer")
    
    var body: some Scene {
        WindowGroup {
            //WordCard(word: word, key: word.key, yomi: word.yomi, meaning: word.meaning)
            WordView(word: $word)
                .modelContainer(for: [
                    Words.self,
                    Kanji.self
                ])
        }
    }
}
