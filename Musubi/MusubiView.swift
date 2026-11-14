//
//  MusubiView.swift
//  Musubi
//
//  Created by Royston Martha on 11/5/26.
//

import SwiftUI
import SwiftData
import Foundation

// Top Level View for the app.

struct MusubiView: View {
    @Environment(\.modelContext) private var modelContext
    var specialWord = Word(word: "今日", readings: ["きょう"], meaning: "today", specialReading: true)
    
    var body: some View {
        TabView{
            Tab("Today", systemImage: "calendar"){
                //WordWithReadingView(word: specialWord)
                TodayView()
            }
            Tab("Words", systemImage: "book") {
                WordCatalogView()
            }
            Tab("Kanji", image: "kanji-icon") {
                //WordWithReadingView(word: Word(word: "しゃら間", readings: ["し","ゃ","ら","かん"], meaning: ""))
                KanjiCatalogView()
            }
        }
        .task {
            do {
                try dedupeKanji(in: modelContext)
            } catch {
                print("Dedupe failed: \(error)")
            }
        }
    }
}

#Preview {
    MusubiView()
}
