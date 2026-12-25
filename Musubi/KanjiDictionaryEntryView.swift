//
//  KanjiDictionaryEntryView.swift
//  Musubi
//
//  Created by Royston Martha on 11/13/26.
//

import SwiftUI
import SwiftData

struct KanjiDictionaryEntryView: View {
    var kanji: Kanji
    
    @State private var editingOnyomi = false
    @State private var editingKunyomi = false
    
    @State private var newOnyomi = ""
    @State private var newKunyomi = ""
    
    @FocusState private var onBox: Bool
    @FocusState private var kunBox: Bool
    @FocusState private var meaningBox: Bool
    
    @State private var meaningBoxText = ""
    
    var body: some View {
        ScrollView {
            VStack {
                RenderedKanji(kanji: kanji, forceText: true, scaleBy: 2)
                    .onTapGesture {
                        abandonChanges()
                    }
                if !editingOnyomi {
                    HStack {
                        Text("On-yomi")
                        ForEach(Array(kanji.on).sorted(), id: \.self) { on in
                            Text(on).backgroundStyle(.secondary)
                        }
                        Button("+") {
                            abandonChanges()
                            editingOnyomi = true
                            onBox = true
                        }
                    }
                }else{
                    HStack {
                        Text("On-yomi")
                        ForEach(Array(kanji.on).sorted(), id: \.self) { on in
                            Text(on).backgroundStyle(.secondary)
                        }
                        TextField("...", text: $newOnyomi)
                            .fixedSize(horizontal: true, vertical: false)
                            .focused($onBox)
                            .submitLabel(.done)
                            .onSubmit {
                                if newOnyomi.isKana {
                                    print("Attempt to enter new onyomi reading: \(newOnyomi)")
                                    kanji.on.insert(newOnyomi.forceToKatakana())
                                }
                                if !newOnyomi.isEmpty {
                                    onBox = true
                                }else{
                                    onBox = false
                                    editingOnyomi = false
                                }
                                newOnyomi = ""
                                
                            }
                    }
                }
                HStack {
                    if !editingKunyomi {
                        Text("Kun-yomi")
                        ForEach(Array(kanji.kun).sorted(), id: \.self) { kun in
                            Text(kun).backgroundStyle(.secondary)
                        }
                        Button("+") {
                            abandonChanges()
                            editingKunyomi = true
                            kunBox = true
                        }
                    } else {
                        HStack {
                            Text("Kun-yomi")
                            ForEach(Array(kanji.kun).sorted(), id: \.self) { kun in
                                Text(kun).backgroundStyle(.secondary)
                            }
                            TextField("...", text: $newKunyomi)
                                .fixedSize(horizontal: true, vertical: false)
                                .focused($kunBox)
                                .submitLabel(.done)
                                .onSubmit {
                                    if newKunyomi.isKana {
                                        print("Attempt to enter new kunyomi reading: \(newKunyomi)")
                                        kanji.kun.insert(newKunyomi.forceToHiragana())
                                    }
                                    if !newKunyomi.isEmpty {
                                        kunBox = true
                                        
                                    }else{
                                        kunBox = false
                                        editingKunyomi = false
                                    }
                                    newKunyomi = ""
                                }
                        }
                    }
                }
                
                HStack {
                    Text("Meaning: ")
                    TextField("...", text: $meaningBoxText)
                        .fixedSize(horizontal: true, vertical: false)
                        .focused($meaningBox)
                        .submitLabel(.done)
                        .onSubmit {
                            if !meaningBoxText.isEmpty {
                                kanji.meaning = meaningBoxText
                            }
                        }
                        .onAppear {
                            meaningBoxText = kanji.meaning
                        }
                }
            }
        }
    }
    
    private func abandonChanges() {
        newOnyomi = ""
        newKunyomi = ""
        editingOnyomi = false
        editingKunyomi = false
    }
}

#Preview {
    //KanjiDictionaryEntryView()
}
