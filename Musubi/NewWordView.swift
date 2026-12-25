//
//  NewWordView.swift
//  Musubi
//
//  Created by Royston Martha on 11/6/26.
//

import SwiftUI
import SwiftData

struct NewWordView: View {
    @Environment(\.modelContext) private var modelContext
    
    @State private var wordText : String = ""
    @State private var wordMeaning : String = ""
    @Binding var shouldShow: Bool
    @FocusState private var isFocused : Bool
    @FocusState private var meaningFocused : Bool
    
    func addKanji(text: String, meaning: String, in context: ModelContext) {
        let descriptor = FetchDescriptor<Kanji>(
            predicate: #Predicate<Kanji> { kanji in
                kanji._kanji == text.normalizedKanjiKey
            }
        )
        
        do {
            let items = try context.fetch(descriptor)
            if items.isEmpty {
                print("Attempt to add: \(text)")
                let new = Kanji(key: text.normalizedKanjiKey, meaning: meaning)
                context.insert(new)
                try context.save()
            } else {
                print("Kanji already exists")
            }
        } catch {
            print("Unable to update kanji \(error)")
        }
    }
    
    func addWord(text: String, meaning: String, in context: ModelContext) {
        let descriptor = FetchDescriptor<Word>(
            predicate: #Predicate<Word> { word in
                word._word == text
                &&
                word.meaning.first == meaning
            }
        )
        
        do {
            let items = try context.fetch(descriptor)
            if items.isEmpty {
                let new = Word(word: text, readings: [], meaning: meaning, specialReading: false, shouldRunUpdates: false)
                context.insert(new)
                new.rebuildKanji(in: context)
                try context.save()
            }
        } catch {
            print("Unable to update word \(error)")
        }
    }
    
    func resetView() {
        wordText = ""
        wordMeaning = ""
        isFocused = false
    }
    
    var body: some View {
        ScrollView{
            VStack(alignment: .center){
                Spacer()
                Spacer()
                TextField("Type here...", text: $wordText)
                    .focused($isFocused)
                    .frame(alignment: .center)
                    .multilineTextAlignment(.center)
                    .font(.largeTitle)
                Divider()
                    .padding(.bottom)
                TextField("Enter meaning...", text: $wordMeaning)
                    .focused($meaningFocused)
                    .frame(alignment: .center)
                    .multilineTextAlignment(.center)
                Spacer()
                HStack {
                    if #available(iOS 26.0, *) {
                        Spacer()
                        Button("New Kanji", action: {
                            addKanji(text: wordText, meaning: wordMeaning, in: modelContext)
                            resetView()
                            shouldShow = false
                        })
                        .buttonStyle(.glassProminent)
                        .disabled((wordText.count > 1 || !wordText.isKanji) || wordText.count < 1)
                        Spacer()
                        Button("New Word", action: {
                            addWord(text: wordText, meaning: wordMeaning, in: modelContext)
                            resetView()
                            shouldShow = false
                        })
                        .buttonStyle(.glassProminent)
                        .disabled(wordText.isEmpty)
                        
                        Spacer()
                    } else {
                        // Fallback on earlier versions
                        Button("New Kanji", action: {})
                            .buttonStyle(.bordered)
                        Spacer()
                        Button("New Word", action: {})
                            .buttonStyle(.bordered)
                    }
                    
                }.padding()
            }.containerRelativeFrame(.vertical)
        }
        .scrollDismissesKeyboard(.immediately)
        .onAppear {
            // Focus when the overlay appears
            DispatchQueue.main.async {
                self.isFocused = true
            }
        }
    }
    

}




#Preview {
    //NewWordView()
}

