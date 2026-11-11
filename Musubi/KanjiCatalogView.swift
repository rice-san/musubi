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
    
    let columns = [
        GridItem(.adaptive(minimum: 60, maximum: 80), spacing: 16)
    ]
    
    var body: some View {
        ScrollView{
            ForEach(characters) { character in
                LazyVGrid(columns: columns, spacing: 16) {
                    RenderedKanji(kanji: character)
                }
            }
        }
    }
}

struct KanjiCatalogEntryView : View {
    var kanji: Kanji
    
    var body: some View {
        
    }
}

#Preview {
    KanjiCatalogView()
}
