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

// For Testing editingWord can be set to true.
// TODO: Build full word editing view
// TODO: Editing reading of words with special readings?
// TODO: Check the edits and only update the timestamp when real changes are made.
struct WordDictionaryEntryView: View {
    @AppStorage("preferVerticalScript") var isVertical = true
    @ScaledMetric private var scaledHeaderSize : CGFloat = headerDefault
    @ScaledMetric private var scaledTextSize: CGFloat = textDefault
    
    @State var editingWord : Bool = false
    
    @State var word: Word
    @State private var selectedIndex: Int? = nil
    
    @State private var selectedMeaningIndex: Int? = nil
    @State private var addingMeaning : Bool = false
    @FocusState private var addingMeaningFocus : Bool
    @State private var addedMeaning : String = ""
    
    @State private var editingSpecialReading = false
    @State private var specialText = ""
    @FocusState private var specialReadingFocus: Bool
    
    var wordScaling : CGFloat = 1
    var readingScaling: CGFloat = 1
    
    var body: some View {
        ScrollView {
            VStack {
                VStack {
                    if editingWord {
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
                                                    word.edited = .now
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
                                }.toolbar {
                                    ToolbarItem(placement: .primaryAction) {
                                        Button(action: {
                                            // TODO: Implement new word action
                                            selectedIndex = nil
                                            withAnimation(.spring(duration:0.4, bounce: 0.1)){
                                                editingWord = false
                                            }
                                            word.edited = .now
                                        }) {
                                            Label("Done", systemImage: "checkmark")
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
                                                    word.edited = .now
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
                                }.toolbar {
                                    ToolbarItem(placement: .primaryAction) {
                                        Button(action: {
                                            // TODO: Implement new word action
                                            selectedIndex = nil
                                            withAnimation(.spring(duration:0.4, bounce: 0.1)){
                                                editingWord = false
                                            }
                                            selectedIndex = nil
                                            word.edited = .now
                                        }) {
                                            Label("Done", systemImage: "checkmark")
                                        }
                                    }
                                }
                            }
                        }else{
                            if isVertical {
                                VStack(alignment: .leading, spacing: 0) {
                                    ForEach(Array(zip(word.characters.indices, word.characters)), id: \.0) { index, character in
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
                                }.toolbar {
                                    ToolbarItem(placement: .primaryAction) {
                                        Button(action: {
                                            // TODO: Implement new word action
                                            selectedIndex = nil
                                            withAnimation(.spring(duration:0.4, bounce: 0.1)){
                                                editingWord = false
                                            }
                                            word.edited = .now
                                        }) {
                                            Label("Done", systemImage: "checkmark")
                                        }
                                    }
                                }
                            }else{
                                HStack(alignment: .bottom, spacing: 0) {
                                    ForEach(Array(zip(word.characters.indices, word.characters)), id: \.0) { index, character in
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
                                }.toolbar {
                                    ToolbarItem(placement: .primaryAction) {
                                        Button(action: {
                                            // TODO: Implement new word action
                                            selectedIndex = nil
                                            withAnimation(.spring(duration:0.4, bounce: 0.1)){
                                                editingWord = false
                                            }
                                            word.edited = .now
                                        }) {
                                            Label("Done", systemImage: "checkmark")
                                        }
                                    }
                                }
                            }
                        }
                    }else{
                        if isVertical {
                            VStack{
                                HStack {
                                    VStack(alignment: .leading) {
                                        List{
                                            Section("Meanings"){
                                                ForEach(Array(zip(word.meaning.indices, word.meaning)), id: \.0) { index, meaning in
                                                    WordMeaningListView(word: $word, index: index, meaning: meaning, selectedIndex: $selectedMeaningIndex)
                                                }
                                                .onDelete(perform: deleteMeaning)
                                                if !addingMeaning {
                                                    Button(action: {
                                                        print("Switched to adding Meaning")
                                                        withAnimation(.spring(duration: 0.3, bounce: 0.2)) {
                                                            addingMeaning = true
                                                        }
                                                        print("\(addingMeaning)")
                                                    }){
                                                        Text("New Meaning")
                                                    }
                                                }else{
                                                    TextField("New meaning...", text: $addedMeaning)
                                                        .focused($addingMeaningFocus)
                                                        .onSubmit {
                                                            if !addedMeaning.isEmpty && !(word.meaning.contains(addedMeaning)) {
                                                                word.meaning.append(addedMeaning)
                                                            }
                                                            withAnimation(.spring(duration: 0.3, bounce: 0.2)) {
                                                                addingMeaning = false
                                                            }
                                                            addingMeaningFocus = false
                                                            addedMeaning = ""
                                                        }
                                                }
                                            }
                                        }
                                    }
                                    WordWithReadingView(word: word, isVertical: isVertical)
                                        .onLongPressGesture(perform: {
                                            withAnimation(.spring(duration:0.4, bounce: 0.1)){
                                                editingWord = true
                                            }
                                        })
                                    
                                }
                            }
                        }else{
                            VStack {
                                WordWithReadingView(word: word, isVertical: isVertical)
                                    .onLongPressGesture(perform: {
                                        withAnimation(.spring(duration:0.4, bounce: 0.1)){
                                            editingWord = true
                                        }
                                    })
                                HStack {
                                    //TODO: Allow multiple readings
                                    List{
                                        Section("Meanings"){
                                            ForEach(Array(zip(word.meaning.indices, word.meaning)), id: \.0) { index, meaning in
                                                WordMeaningListView(word: $word, index: index, meaning: meaning, selectedIndex: $selectedMeaningIndex)
                                            }
                                            .onDelete(perform: deleteMeaning)
                                            if !addingMeaning {
                                                Button(action: {
                                                    withAnimation(.spring(duration: 0.3, bounce: 0.2)) {
                                                        print("Switched to adding Meaning")
                                                        addingMeaning = true
                                                    }
                                                }){
                                                    Text("New Meaning")
                                                }
                                            }else{
                                                TextField("New meaning...", text: $addedMeaning)
                                                    .focused($addingMeaningFocus)
                                                    .onSubmit {
                                                        if !addedMeaning.isEmpty && !(word.meaning.contains(addedMeaning)) {
                                                            word.meaning.append(addedMeaning)
                                                        }
                                                        withAnimation(.spring(duration: 0.3, bounce: 0.2)) {
                                                            addingMeaning = false
                                                        }
                                                        addingMeaningFocus = false
                                                        addedMeaning = ""
                                                    }
                                            }
                                        }
                                    }
                                }
                                
                            }
                        }
                    }
                    
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Last edited: \(word.edited.formatted())")
                        .foregroundStyle(.secondary)
                    Text("Created: \(word.created.formatted())")
                        .foregroundStyle(.secondary)
                }
            }
            .containerRelativeFrame(.vertical)
        }
        
    }
    
    private func deleteMeaning(at offsets: IndexSet) {
        word.meaning.remove(atOffsets: offsets)
    }
}

struct AReadingView : View {
    var reading : String
    
    var body: some View {
        
    }
}

struct WordMeaningListView: View {
    @Binding var word: Word
    var index : Array.Index
    @State var meaning : String
    
    @FocusState var editing : Bool
    
    @Binding var selectedIndex: Int?
    
    @ScaledMetric private var textSize = textDefault
    
    var wordScaling : CGFloat = 1
    var readingScaling: CGFloat = 1
    
    var body: some View {
        let isExpanded = (selectedIndex == index)
        HStack{
            Text("\(index+1)")
                .foregroundStyle(.secondary)
            if isExpanded {
                TextField("New meaning...", text: $meaning)
                    .focused($editing)
                    .onSubmit {
                        if !meaning.isEmpty && !(word.meaning.contains(meaning)) {
                            word.meaning[index] = meaning
                        }
                        meaning = word.meaning[index] // Reset the text if a bad entry was performed.
                        editing = false
                        selectedIndex = nil
                    }
            }else{
                Button(action: {
                    selectedIndex = index
                    editing = true
                }) {
                    Text(meaning)
                }.buttonStyle(.plain)
            }
        }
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
                            withAnimation(.spring(duration: 0.4, bounce: 0.6)){
                                selectedIndex = nil
                            }
                        } else {
                            withAnimation(.spring(duration: 0.4, bounce: 0.6)){
                                selectedIndex = index
                            }
                        }
                }
                .buttonStyle(.plain)

                if isExpanded {
                    // Show all readings when expanded (including rendaku variants)
                    let onExpanded: [String] = Array(Set(kanji.on.flatMap { $0.includingRendakuVariant() })).sorted()
                    let kunExpanded: [String] = Array(Set(kanji.kun.flatMap { $0.includingRendakuVariant() })).sorted()

                    ForEach(onExpanded, id: \.self) { on in
                        Button("\(on)") {
                            word.readings[index] = on
                        }
                        .tint(current == on ? .accentColor : .secondary)
                        .font(.system(size: readingScaling*textSize))
                        .frame(width: readingScaling*textSize)
                    }
                    ForEach(kunExpanded, id: \.self) { kun in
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
                            .fixedSize(horizontal: false, vertical: true)
                            
                    }
                    .frame(width: readingScaling*textSize)
                    .font(.system(size: readingScaling*textSize))
                    .foregroundStyle(.primary)
                }
            }
        } else {
            VStack(alignment: .center, spacing: 6) {
                if isExpanded {
                    // Show all readings when expanded (including rendaku variants)
                    NavigationLink {
                        KanjiDictionaryEntryView(kanji: kanji)
                    } label: {
                        Text("+")
                    }
                    let kunExpanded: [String] = Array(Set(kanji.kun.flatMap { $0.includingRendakuVariant() })).sorted()
                    let onExpanded: [String] = Array(Set(kanji.on.flatMap { $0.includingRendakuVariant() })).sorted()

                    ForEach(kunExpanded, id: \.self) { kun in
                        Button("\(kun)") {
                            word.readings[index] = kun
                        }
                        .tint(current == kun ? .accentColor : .secondary)
                        .font(.system(size: readingScaling*textSize))
                        .frame(height: readingScaling*textSize)
                    }
                    ForEach(onExpanded, id: \.self) { on in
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
                            
                    }
                    .font(.system(size: readingScaling*textSize))
                    .frame(height: readingScaling*textSize)
                    .foregroundStyle(.primary)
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

