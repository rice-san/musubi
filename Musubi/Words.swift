//
//  Word.swift
//  Musubi
//
//  Created by Royston Martha on 9/12/25.
//

import Foundation
import PencilKit
import SwiftData

@Model
class Kanji: Hashable {
    
    init(key: String, meaning: String = "") {
        self._kanji = key.normalizedKanjiKey
        self.on = []
        self.kun = []
        self.meaning = meaning
    }
    
    // Date-Time Metadata
    var created = Date.now
    var edited = Date.now
    
    // A user drawn representation of the Kanji
    var drawingData: Data? // Data provided by dataRepresentation of PKDrawing
    
    var _kanji: String // Literal for itself
    var on: Set<String> // onyomi
    var kun: Set<String> // kunyomi
    var meaning = "" // general meaning of kanji
    @Relationship(deleteRule: .deny) var relatedWords: [Word] = [] 
    
    // Interesting metadata if in the future outside databases can be referenced
    var jlptLevel = JLPTLevel.none
    var jouyou = 0 // Zero means unknown/not jouyou
    
    var literal: Character {
        return _kanji.first!
    }
    
    // Hashable & Equatable conformance based on unique kanji literal
    static func == (lhs: Kanji, rhs: Kanji) -> Bool {
        return lhs._kanji == rhs._kanji
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(self._kanji)
    }
}
 
@Model class Word: Hashable {
    static func == (lhs: Word, rhs: Word) -> Bool {
        return lhs._word == rhs._word
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(self._word...self.reading) // Some words are the same kanji with multiple readings. This should roughly catch both.
    }
    
    // Date-Time Metadata
    var created = Date.now
    var edited = Date.now
    
    init(word: String) {
        self._word = word
        self._readings = Array.init(word.map { _ in "" })
    }
    
    // Raw Init
    init(word: String, readings: [String] = [], meaning: String = "", specialReading: Bool = false, shouldRunUpdates: Bool = false){
        self._word = word
        if readings.count > 0 {
            self._readings = readings
        }else{
            self._readings = Array.init(_word.map { _ in ""})
        }
        self.meaning[0] = meaning
        self.specialReading = specialReading
        if shouldRunUpdates {
            self.updateKanji()
            self.updateMora()
        }
    }
    
    // Internal Word Representations
    var _word: String  // Internal String Representation of Word
    private var _readings: [String] = [] // Array of Kanji Readings
    private var _mora: [String] = [] // An internal array to represent mora
    
    @Transient private var __readingComplete: Bool { // If any of the readings are an empty string, the reading is not complete. Otherwise they are.
        get {
            return !_readings.contains("") || ((_readings.first != "") && specialReading)
        }
    } // An internal value for tracking if a reading is complete
    
    
    // Return Characters of word as batch of strings
    var characters: Array<String> {
        get {
            _word.map { String($0) }
        }
    }

    // Alternate writings
    private var _alternates: [String] = []
    
    // All user defined fields - with no special checking done on these
    var meaning = [""]
    var partOfSpeech = PartOfSpeech.unknown
    var examples: [String] = []
    var tags: [String] = []
    
    // Interesting metadata if in the future outside databases can be referenced
    var jlptLevel = JLPTLevel.none
    
    // Reading and mora information
    var specialReading = false
    var moraCount: Int {
        get{
            return __readingComplete ? _mora.count : 0
        }
    }
    
    // Pitch Information
    var pitch: Int = -1 // Use dictionary style for pitch accent - 0 = heiban, 1 = atamadaka, 2-end-1 = nakadaka, end = odaka
    @Transient var pitchCategory: PitchCategory {
        get {
            if pitch < 0 {
                return .unknown
            }else if pitch == 0 {
                return .heiban
            }else if pitch == moraCount {
                return .odaka
            }else if pitch == 1 {
                return .atamadaka
            }else{
                return .nakadaka
            }
        }
    }
    
    // SRS Needed Stubs - see computed values and helper functions in SRS.swift
    var lastReviewed = Date.now
    var srsLevel: Int = 0
    var correctCount: Int = 0
    
    
    // COMPUTED VALUES/SETTERS
    // If they try to update the string
    var literal: String { // TODO: Improve readability
        get {
            return self._word
        }
        set(text) {
            guard text.isJapanese else{ return }
            // If the text is Japanese actually update the word
            // Update location in WordBank
            let oldWord = self._word
            let oldReading = self._readings
            
            if oldWord == text {
                return
            }
            
            self.clearKanji()
            self._word = text
            edited = Date.now
            
            let chars = Array(_word)
            let oldChars = Array(oldWord)
            
            let minCount = min(chars.count, oldWord.count)
            
            if specialReading {
                self._readings = Array.init(_word.map { _ in ""})
            }else{
                self._readings = Array.init(_word.map { _ in ""}) // Clear the readings
                for i in 0..<minCount { // This is set by character count. So - ちゅ is rendered as one character - and the readings should be such too.
                    let oldChar = oldChars[i]
                    let newChar = chars[i]
                    
                    // If a given kanji hasn't changed, keep the reading too.
                    if oldChar == newChar {
                        self._readings[i] = oldReading[i]
                        // Don't interact with kanji bank, no new kanji has been introduced or removed.
                    }else{
                        if newChar.isKana { // If this charcter is not kanji
                            self._readings[i] = String(chars[i]) // If the character is hiragana or kana - the reading is itself
                        }else{
                            self._readings[i] = "" // Add an empty string. We don't know the reading yet.
                        }
                    }
                }
                if chars.count > oldChars.count {
                    for i in oldChars.count..<chars.count {
                        if chars[i].isKana {
                            _readings[i] = String(chars[i])
                        } else {
                            _readings[i] = ""
                        }
                    }
                }
            }
            updateKanji() // This iterates all kanji, this can be excluded from the loop
            updateMora()
        }
    }
    
    // Working with the reading as a string
    var reading: String {
        get {
            return __readingComplete ? self._readings.joined() : ""
        }
        set(str) {
            if specialReading {  // Special reading means we can't pull from kanji readings. Set manually
                self._readings = []
                self._readings.append(str)
                self.updateMora()
                self.edited = Date.now
            }else{ // All non special readings should be pulled from the kanji. Can't.
                // Theoretically possible to use .splitIntoMorae to assign these readings to Kanji
            }
        }
    }
    
    // Working with readings as an array
    var readings: [String] {
        get {
            return self._readings
        }
        set {
            self._readings = newValue
            self.updateMora()
        }
    }
    
    // When rendering reading - no reading character is generated for non kanji characters
    var renderedReading: [String] {
        if specialReading {
            return [self._readings.joined()]
        }
        var ret : [String] = []
        let text = Array(self._word)
        for i in 0..<text.count {
            let char = text[i]
            if char.isKanji {
                ret.append(readings[i].forceToHiragana())
            }else{
                ret.append("")
            }
        }
        return ret
    }
    
    // Set a reading. This is always called externally and operates only for kanji characters
    func setReading(_ str: String, at: Int) {
        let chars = Array(_word) // Grapheme clusters
        precondition(at >= 0 && at < chars.count, "Index out of bounds in setReading")

        let char = chars[at]
        precondition(char.isKanji, "setReading called on non-kanji character")

        _readings[at] = str
    }
    
    // Return kanji as an array
    @Relationship(deleteRule: .noAction, inverse: \Kanji.relatedWords) var kanji: [Kanji] = []
    
    // Rebuild the kanji relationship using a provided context (fetch-or-insert)
    func rebuildKanji(in context: ModelContext) {
        kanji = []
        for char in Array(self._word) where char.isKanji {
            let search = String(char).normalizedKanjiKey
            let descriptor = FetchDescriptor<Kanji>(
                predicate: #Predicate<Kanji> { item in
                    item._kanji == search
                }
            )
            do {
                if let existing = try context.fetch(descriptor).first {
                    kanji.append(existing)
                } else {
                    let created = Kanji(key: search)
                    context.insert(created)
                    kanji.append(created)
                }
            } catch {
                print("Kanji fetch/insert failed: \(error)")
            }
        }
    }
    
    private func updateKanji() {
        guard let context = self.modelContext else {
            // No context yet; do not attempt to create/link Kanji
            kanji = []
            return
        }
        rebuildKanji(in: context)
    }
    
    private func clearKanji() {
        self.kanji.removeAll()
    }
    
    private func updateMora() {
        if __readingComplete{
            self._mora = self.reading.splitIntoMorae
        }else{
            self._mora = []
        }
    }
    
    init(word: String, readings: [String], meaning: String, partOfSpeech: PartOfSpeech, JLPTLevel: JLPTLevel) {
        self._word = word
        self._readings = readings
        self.meaning[0] = meaning
    }
}

enum PitchCategory: Int, Codable {
    case unknown = 0
    case heiban
    case atamadaka
    case nakadaka
    case odaka
}

enum PartOfSpeech: Int, Codable {
    case unknown = 0
    case noun
    case ichidanverb
    case godanverb
    case iadjective
    case nadjective
    case adverb
}

enum JLPTLevel: Int, Codable {
    case unknown = 0
    case n1 = 1
    case n2 = 2
    case n3 = 3
    case n4 = 4
    case n5 = 5
    case none = -1
}

extension Word {
    /// Returns the Kanji model corresponding to the character at the given index, if that character is a kanji and the relationship is available.
    func kanjiForCharacter(at index: Int) -> Kanji? {
        let chars = Array(_word)
        guard index >= 0 && index < chars.count else { return nil }
        let ch = chars[index]
        guard ch.isKanji else { return nil }
        let key = String(ch).normalizedKanjiKey
        return kanji.first { $0._kanji == key }
    }
}
