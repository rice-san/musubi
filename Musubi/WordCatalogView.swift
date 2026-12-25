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
    
    @State private var showNewSheet = false
    
    @Query(sort: \Word.created, order:.reverse) private var words: [Word]
    
    var body: some View {
        NavigationStack {
            if words.isEmpty {
                Text("No Words Learned")
                    .foregroundStyle(.gray)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: { showNewSheet.toggle()}) {
                                Label("Add Item", systemImage: "plus")
                                
                            }
                        }
                    }
            }
            else{
                List {
                    ForEach(words) { word in
                        NavigationLink {
                            WordDictionaryEntryView(word: word)
                        } label: {
                            WordListItem(word: word).buttonStyle(.plain)
                        }
                    }
                }.toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showNewSheet.toggle()}) {
                            Label("Add Item", systemImage: "plus")
                            
                        }
                    }
                }
            }
        }.sheet(isPresented: $showNewSheet, onDismiss: {showNewSheet = false}) {
            NewWordView(shouldShow: $showNewSheet)
        }
    }
}

struct WordListItem: View{
    var word: Word
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                WordWithReadingView(word: word, isVertical: false, wordScaling: 0.5, readingScaling: 0.8)
                Text(word.meaning.first ?? "")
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
