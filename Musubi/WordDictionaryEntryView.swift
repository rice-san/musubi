//
//  WordDictionaryEntryView.swift
//  Musubi
//
//  Created by Royston Martha on 11/13/26.
//

import SwiftUI
import SwiftData

fileprivate let headerDefault : CGFloat = 60
fileprivate let textDefault : CGFloat = 18

// For Testing always in reading editing mode.
// TODO: Build full word editing view
// TODO: Editing reading of words with special readings?
struct WordDictionaryEntryView: View {
    @AppStorage("preferVerticalScript") var isVertical = true
    @ScaledMetric private var scaledHeaderSize : CGFloat = headerDefault
    @ScaledMetric private var scaledTextSize: CGFloat = textDefault
    
    @State var word: Word
    @State private var selectedIndex: Int? = nil
    
    @State private var editingSpecialReading = false
    @State private var specialText = ""
    @FocusState private var specialReadingFocus: Bool
    
    var wordScaling : CGFloat = 1
    var readingScaling: CGFloat = 1
    
    var body: some View {
        if word.specialReading {
            if isVertical {
                HStack(alignment: .center) {
                    Text(word.literal).frame(width: scaledHeaderSize*wordScaling)
                        .font(.system(size: scaledHeaderSize*wordScaling))
                    if editingSpecialReading {
                        TextField(word.reading, text: $specialText, axis: .vertical)
                            .focused($specialReadingFocus)
                            .frame(width:scaledTextSize*readingScaling)
                            .submitLabel(.done) // Changes the keyboard Return key label
                            .onChange(of: specialText) { oldValue, newValue in
                                if newValue.contains("\n") {
                                    specialText = newValue.replacingOccurrences(of: "\n", with: "")
                                    if specialText.isKana {
                                        word.reading = specialText.forceToHiragana()
                                    }
                                    editingSpecialReading = false
                                    specialReadingFocus = false
                                }
                            }
                            .onSubmit {
                                if specialText.isKana {
                                    word.reading = specialText.forceToHiragana()
                                }
                                editingSpecialReading = false
                                specialReadingFocus = false
                            }
                    }else{
                        Button{
                            editingSpecialReading = true
                            specialReadingFocus = true
                        } label: {
                            
                            Text(word.reading)
                                .frame(width: scaledTextSize*readingScaling)
                                .font(.system(size: scaledTextSize*readingScaling))
                        }
                    }
                }
            }else{
                VStack(alignment: .center) {
                    if editingSpecialReading {
                        TextField(word.reading, text: $specialText)
                            .focused($specialReadingFocus)
                            .submitLabel(.done) // Changes the keyboard Return key label
                            .frame(height:scaledTextSize*readingScaling)
                            .onSubmit {
                                if specialText.isKana {
                                    word.reading = specialText.forceToHiragana()
                                }
                                editingSpecialReading = false
                                specialReadingFocus = false
                            }
                    }else{
                        Button{
                            editingSpecialReading = true
                            specialReadingFocus = true
                        } label: {
                            
                            Text(word.reading)
                                .frame(height: scaledTextSize*readingScaling)
                                .font(.system(size: scaledTextSize*readingScaling))
                        }
                    }
                    Text(word.literal).frame(height: scaledHeaderSize*wordScaling)
                        .font(.system(size: scaledHeaderSize*wordScaling))
                }
            }
        }else{
            if isVertical {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(zip(word.characters.indices, word.characters)), id: \.1) { index, character in
                        if let k = word.kanjiForCharacter(at: index) {
                            KanjiReadingSelectorView(word: $word, index: index, kanji: k, selectedIndex: $selectedIndex, vertical: isVertical)
                        } else {
                            SingleKanjiView(
                                character: character,
                                reading: "",
                                vertical: isVertical,
                                wordScaling: wordScaling,
                                readingScaling: readingScaling
                            )
                            .padding(.zero)
                        }
                    }
                }
            }else{
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(Array(zip(word.characters.indices, word.characters)), id: \.1) { index, character in
                        if let k = word.kanjiForCharacter(at: index) {
                            KanjiReadingSelectorView(word: $word, index: index, kanji: k, selectedIndex: $selectedIndex, vertical: isVertical)
                        } else {
                            SingleKanjiView(
                                character: character,
                                reading: "",
                                vertical: isVertical,
                                wordScaling: wordScaling,
                                readingScaling: readingScaling
                            )
                            .padding(.zero)
                        }
                    }
                }
            }
        }    }
}

struct AReadingView : View {
    var reading : String
    
    var body: some View {
        
    }
}

struct KanjiReadingSelectorView: View {
    @Binding var word: Word
    var index : Array.Index
    var kanji : Kanji
    
    @Binding var selectedIndex: Int?
    
    @ScaledMetric private var textSize = textDefault
    
    var wordScaling : CGFloat = 1
    var readingScaling: CGFloat = 1
    var vertical = true
    
    var body: some View {
        let current = word.readings[index]
        let isExpanded = (selectedIndex == index)
        if vertical {
            HStack(alignment: .center, spacing: 6) {
                // Tapping the kanji toggles expansion
                RenderedKanji(kanji: kanji, scaleBy: wordScaling).onTapGesture {
                        if selectedIndex == index {
                            selectedIndex = nil
                        } else {
                            selectedIndex = index
                        }
                }
                .buttonStyle(.plain)

                if isExpanded {
                    // Show all readings when expanded
                    ForEach(Array(kanji.on).sorted(), id: \.self) { on in
                        Button("\(on)") {
                            word.readings[index] = on
                        }
                        .tint(current == on ? .accentColor : .secondary)
                        .font(.system(size: readingScaling*textSize))
                        .frame(width: readingScaling*textSize)
                    }
                    ForEach(Array(kanji.kun).sorted(), id: \.self) { kun in
                        Button("\(kun)") {
                            word.readings[index] = kun
                        }
                        .tint(current == kun ? .accentColor : .secondary)
                        .font(.system(size: readingScaling*textSize))
                        .frame(width: readingScaling*textSize)
                    }
                    NavigationLink {
                        KanjiDictionaryEntryView(kanji: kanji)
                    } label: {
                        Text("+")
                    }
                } else {
                    // Show only the current reading when collapsed; tap to expand
                    Button(action: { selectedIndex = index }) {
                        Text(current.forceToHiragana())
                            .font(.system(size: readingScaling*textSize))
                            .frame(width: readingScaling*textSize)
                            .foregroundStyle(.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        } else {
            VStack(alignment: .center, spacing: 6) {
                if isExpanded {
                    // Show all readings when expanded
                    NavigationLink {
                        KanjiDictionaryEntryView(kanji: kanji)
                    } label: {
                        Text("+")
                    }
                    ForEach(Array(kanji.kun).sorted(), id: \.self) { kun in
                        Button("\(kun)") {
                            word.readings[index] = kun
                        }
                        .tint(current == kun ? .accentColor : .secondary)
                        .font(.system(size: readingScaling*textSize))
                        .frame(height: readingScaling*textSize)
                    }
                    ForEach(Array(kanji.on).sorted(), id: \.self) { on in
                        Button("\(on)") {
                            word.readings[index] = on
                        }
                        .tint(current == on ? .accentColor : .secondary)
                        .font(.system(size: readingScaling*textSize))
                        .frame(height: readingScaling*textSize)
                    }
                } else {
                    // Show only the current reading when collapsed; tap to expand
                    Button(action: { selectedIndex = index }) {
                        Text(current.forceToHiragana())
                            .font(.system(size: readingScaling*textSize))
                            .frame(height: readingScaling*textSize)
                            .foregroundStyle(.primary)
                    }
                    .buttonStyle(.plain)
                }

                // Tapping the kanji toggles expansion
                RenderedKanji(kanji: kanji, scaleBy: wordScaling).onTapGesture {
                        if selectedIndex == index {
                            selectedIndex = nil
                        } else {
                            selectedIndex = index
                        }
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    //WordDictionaryEntryView()
}

