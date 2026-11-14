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
    
    var body: some View {
        ScrollView {
            VStack {
                RenderedKanji(kanji: kanji, forceText: true, scaleBy: 2)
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
                                    print("Attempt to enter new kunyomi reading: \(newOnyomi)")
                                    kanji.on.insert(newOnyomi.forceToKatakana())
                                }
                                //onBox = false
                                editingOnyomi = false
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
                                    //kunBox = false
                                    editingKunyomi = false
                                    newKunyomi = ""
                                }
                        }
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
