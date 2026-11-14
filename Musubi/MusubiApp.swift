//
//  MusubiApp.swift
//  Musubi
//
//  Created by Royston Martha on 12/11/22.
//

import SwiftUI
import SwiftData
import Foundation


@main
struct MusubiApp: App {
    init() {
        UserDefaults.standard.register(defaults: [
            "preferVerticalScript" : true,
            "preferHandDrawnKanji" : true,
            "trackPitchAccent" : false,
            //"kanjiOrderingScheme" : KanjiOrderScheme.entryOrder
        ])
    }
    
    
    var sharedModelContainer: ModelContainer {
        let schema = Schema([
            Word.self,
            Kanji.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            let context = container.mainContext
            
            let sampleItems: Array<Word> = [
                Word(word: "巡回監督", readings: ["じゅん","かい","かん","とく"], meaning: "circuit overseer"),
                Word(word: "敬語", readings: ["けい","ご"], meaning: "honorific speech"),
                Word(word: "愛しい", readings: ["いと","し","い"], meaning: "lovable"),
                Word(word: "しゅんかん", readings: ["し","ゅ","ん","か","ん"], meaning: "an instant"),
                Word(word: "知らぬ間に", readings: ["し","ら","ぬ","ま","に"], meaning: "before you know it")
                 
            ]
            
            for item in sampleItems {
                context.insert(item)
            }
            try restoreKanji(in: container.mainContext)
            try dedupeKanji(in: container.mainContext)
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
    @State private var word = Word(word: "巡回監督", readings: ["じゅん", "かい", "かん", "とく"], meaning: "circuit overseer")
    
    
    var body: some Scene {
        WindowGroup {
            //WordCard(word: word, key: word.key, yomi: word.yomi, meaning: word.meaning)
            /*WordView(word: $word)
                .modelContainer(for: [
                    Word.self,
                    Kanji.self
                ])
             */
            //SingleKanjiView(character: "感", reading: "かん")
            MusubiView()
                .modelContainer(sharedModelContainer)
        }
    }
}

