//
//  WordCatalogView.swift
//  Musubi
//
//  Created by Royston Martha on 11/6/26.
//

import SwiftUI
import SwiftData

struct WordCatalogView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Word.created, order:.reverse) private var words: [Word]
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(words) { word in
                    WordListItem(word: word)
                }
            }.toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { }) {
                        Label("Add Item", systemImage: "plus")
                    }
                }
            }
        }
    }
}

struct WordListItem: View{
    var word: Word
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                WordWithReadingView(isVertical: false, word: word, wordScaling: 0.5, readingScaling: 0.8)
                Text(word.meaning)
            }
            Spacer()
            Gauge(value: Double(word.completeness), in: 0.0...10.0) {
                Text("LVL")
            } currentValueLabel: {
                Text("\(Int(word.completeness))")
            }.gaugeStyle(.accessoryCircular)
        }
    }
}

#Preview {
    WordCatalogView()
}
