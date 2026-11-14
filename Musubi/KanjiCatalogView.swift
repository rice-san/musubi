//
//  KanjiCatalogView.swift
//  Musubi
//
//  Created by Royston Martha on 11/10/26.
//

import SwiftUI
import SwiftData

struct KanjiCatalogView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Kanji.created, order:.reverse) private var characters: [Kanji]
    
    @State private var showNewSheet = false
    
    let columns = [
        GridItem(.adaptive(minimum: 100), spacing: 16)
    ]
    
    var body: some View {
        NavigationStack{
            if characters.isEmpty {
                Text("No Kanji Learned")
                    .foregroundStyle(.gray)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: { showNewSheet.toggle()}) {
                                Label("Add Item", systemImage: "plus")
                                
                            }
                        }
                    }
            } else {
                ScrollView{
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(characters) { character in
                            NavigationLink {
                                KanjiDictionaryEntryView(kanji: character)
                            } label: {
                                KanjiCatalogEntryView(kanji: character)
                            }.buttonStyle(.plain)
                        }
                    }.toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: { showNewSheet.toggle()}) {
                                Label("Add Item", systemImage: "plus")
                                
                            }
                        }
                    }
                }
            }
        }.sheet(isPresented: $showNewSheet, onDismiss: {showNewSheet = false}) {
            NewWordView(shouldShow: $showNewSheet)
        }
    }
}

struct KanjiCatalogEntryView : View {
    var kanji: Kanji
    
    var body: some View {
        VStack(alignment: .center) {
            HStack {
                Text("#")
                Spacer()
                Text("\(Int(kanji.completeness))")
            }
            RenderedKanji(kanji: kanji)
            Text(kanji.meaning)
        }.frame(maxWidth: 100, maxHeight: 120)
    }
}

#Preview {
    KanjiCatalogView()
}
