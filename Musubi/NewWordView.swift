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
    @FocusState private var isFocused : Bool
    
    var body: some View {
        VStack(alignment: .center){
            Spacer()
            TextField("...", text: $wordText)
                .focused($isFocused)
                .frame(alignment: .center)
                .multilineTextAlignment(.center)
                .font(.largeTitle)
            Spacer()
            HStack {
                if #available(iOS 26.0, *) {
                    Spacer()
                    Button("New Kanji", action: {
                        modelContext.insert(Kanji(key: wordText))
                    })
                        .buttonStyle(.glassProminent)
                        .disabled((wordText.count > 1 || !wordText.isKanji) || wordText.count < 1)
                    Spacer()
                    Button("New Word", action: {
                        modelContext.insert(Word(word: wordText))
                    })
                        .buttonStyle(.glassProminent)
                        .disabled(wordText.count < 1)
                    Spacer()
                } else {
                    // Fallback on earlier versions
                    Button("New Kanji", action: {})
                        .buttonStyle(.bordered)
                    Spacer()
                    Button("New Word", action: {})
                        .buttonStyle(.bordered)
                }
                
            }
            Spacer()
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
    NewWordView()
}
