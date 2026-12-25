//
//  ServiceFunctions.swift
//  Musubi
//
//  Created by Royston Martha on 12/13/22.
//

import Foundation


extension String {
    /// Determines if a string is only Japanese characters
    var isJapanese : Bool {
        return self.range(of: #"^[\p{Han}\p{Hiragana}\p{Katakana}]+$"#, options: .regularExpression) != nil
    }
    // Determine if a string is only hiragana
    var isHiragana: Bool {
        return self.range(of: "^\\p{Hiragana}+$", options: .regularExpression) != nil
    }
    
    // Determine if a string is only hiragana or katakana
    var isKana: Bool {
        return self.range(of: #"^[\p{Hiragana}\p{Katakana}]+$"#, options: .regularExpression) != nil
    }
    
    /// Returns true if the string is only kanji
    var isKanji: Bool {
        return self.isJapanese && !self.isKana
    }
    
    
    /// Intelligently splits a string of kana into strings per each mora.
    var splitIntoMorae: [String] {
        get{
            if self.isKana {
                let smallKana: Set<Character> = ["ょ", "ゃ", "ゅ", "ョ", "ャ", "ュ", "ぁ", "ぉ", "ぃ", "ぇ", "ァ", "ィ", "ェ", "ォ"] // Set of small characters
                var result: [String] = []
                var current: String = ""
                for c in Array(self) {
                    if !current.isEmpty {
                        print("current is not empty")
                        if smallKana.contains(c) {
                            current.append(c)
                            print("contains small kana, current is now \(current)")
                            result.append(current)
                            current = ""
                        }else{
                            result.append(current)
                            print("contains no small kana, current is now \(current)")
                            current = String(c)
                        }
                    }else{
                        current = String(c)
                    }
                }
                
                result.append(current) // Add on the last lost mora
                return result
            }else{
                return []
            }
        }
    }

    /// Converts Hiragana characters in the string to their Katakana equivalents.
    /// Non-Hiragana characters are left unchanged.
    func forceToKatakana() -> String {
        // Unicode ranges: Hiragana 0x3041–0x3096 (common letters), small/voiced marks extend further.
        // Katakana equivalent range starts at 0x30A1. The typical offset is 0x60.
        let offset: UInt32 = 0x60
        var scalars: [UnicodeScalar] = []
        for scalar in self.unicodeScalars {
            let v = scalar.value
            // Basic hiragana block excluding punctuation: 0x3041–0x3096
            if v >= 0x3041 && v <= 0x3096 {
                if let converted = UnicodeScalar(v + offset) {
                    scalars.append(converted)
                    continue
                }
            }
            // Prolonged sound mark for kana (ー) stays as is; other chars pass through
            scalars.append(scalar)
        }
        return String(String.UnicodeScalarView(scalars))
    }
    
    /// Converts Katakana characters in the string to their Hiragana equivalents.
    /// Non-Katakana characters are left unchanged.
    func forceToHiragana() -> String {
        // Unicode ranges: Katakana 0x30A1–0x30F6 (common letters)
        // Hiragana equivalent range starts at 0x3041. The typical offset is 0x60.
        let offset: UInt32 = 0x60
        var scalars: [UnicodeScalar] = []
        for scalar in self.unicodeScalars {
            let v = scalar.value
            // Basic katakana block excluding punctuation: 0x30A1–0x30F6
            if v >= 0x30A1 && v <= 0x30F6 {
                if let converted = UnicodeScalar(v - offset) {
                    scalars.append(converted)
                    continue
                }
            }
            // Prolonged sound mark for kana (ー) stays as is; other chars pass through
            scalars.append(scalar)
        }
        return String(String.UnicodeScalarView(scalars))
    }

    /// Returns a copy of the string where the first kana character is converted to its rendaku (voiced) form, if applicable.
    /// If the first character isn't kana or doesn't have a rendaku equivalent, the string is returned unchanged.
    /// Examples: か→が, さ→ざ, た→だ, は→ば, つ→づ, ち→ぢ (and katakana counterparts)
    func withInitialRendaku() -> String {
        guard !self.isEmpty else { return self }

        // Work on scalars to preserve combining marks
        var scalars = Array(self.unicodeScalars)

        // Find the index of the first kana base character (skip any leading non-kana or combining marks)
        var firstIndex: Int? = nil
        for (i, s) in scalars.enumerated() {
            let v = s.value
            // Hiragana base letters (common): 0x3041–0x3096; Katakana base letters: 0x30A1–0x30F6
            if (v >= 0x3041 && v <= 0x3096) || (v >= 0x30A1 && v <= 0x30F6) {
                firstIndex = i
                break
            }
        }
        guard let idx = firstIndex else { return self }

        let first = scalars[idx]
        let v = first.value

        // Define maps for special cases that don't follow a simple dakuten addition
        let hiraSpecial: [UInt32: UInt32] = [
            0x3061: 0x3062, // ち -> ぢ
            0x3064: 0x3065  // つ -> づ
        ]
        let kataSpecial: [UInt32: UInt32] = [
            0x30C1: 0x30C2, // チ -> ヂ
            0x30C4: 0x30C5  // ツ -> ヅ
        ]

        // Helper to apply dakuten by selecting from unvoiced/voiced pairs
        func mapDakuten(h: [UInt32], hv: [UInt32], k: [UInt32], kv: [UInt32]) -> UnicodeScalar? {
            if let j = h.firstIndex(of: v) { return UnicodeScalar(hv[j]) }
            if let j = k.firstIndex(of: v) { return UnicodeScalar(kv[j]) }
            return nil
        }

        // Unvoiced -> Voiced pairs (hiragana/katakana)
        let hKa: [UInt32]  = [0x304B, 0x304D, 0x304F, 0x3051, 0x3053] // か き く け こ
        let hGa: [UInt32]  = [0x304C, 0x304E, 0x3050, 0x3052, 0x3054] // が ぎ ぐ げ ご
        let kKa: [UInt32]  = [0x30AB, 0x30AD, 0x30AF, 0x30B1, 0x30B3] // カ キ ク ケ コ
        let kGa: [UInt32]  = [0x30AC, 0x30AE, 0x30B0, 0x30B2, 0x30B4] // ガ ギ グ ゲ ゴ

        let hSa: [UInt32]  = [0x3055, 0x3057, 0x3059, 0x305B, 0x305D] // さ し す せ そ
        let hZa: [UInt32]  = [0x3056, 0x3058, 0x305A, 0x305C, 0x305E] // ざ じ ず ぜ ぞ
        let kSa: [UInt32]  = [0x30B5, 0x30B7, 0x30B9, 0x30BB, 0x30BD] // サ シ ス セ ソ
        let kZa: [UInt32]  = [0x30B6, 0x30B8, 0x30BA, 0x30BC, 0x30BE] // ザ ジ ズ ゼ ゾ

        let hTa: [UInt32]  = [0x305F, 0x3066, 0x3068]                 // た て と (exclude ち つ special)
        let hDa: [UInt32]  = [0x3060, 0x3067, 0x3069]                 // だ で ど
        let kTa: [UInt32]  = [0x30BF, 0x30C6, 0x30C8]                 // タ テ ト
        let kDa: [UInt32]  = [0x30C0, 0x30C7, 0x30C9]                 // ダ デ ド

        let hHa: [UInt32]  = [0x306F, 0x3072, 0x3075, 0x3078, 0x307B] // は ひ ふ へ ほ
        let hBa: [UInt32]  = [0x3070, 0x3073, 0x3076, 0x3079, 0x307C] // ば び ぶ べ ぼ
        let kHa: [UInt32]  = [0x30CF, 0x30D2, 0x30D5, 0x30D8, 0x30DB] // ハ ヒ フ ヘ ホ
        let kBa: [UInt32]  = [0x30D0, 0x30D3, 0x30D6, 0x30D9, 0x30DC] // バ ビ ブ ベ ボ

        var replacement: UnicodeScalar? = nil

        // Handle small kana by leaving them unchanged if they are the first base letter
        // (rendaku applies to the consonant of the first mora; small vowels like ぁ don't voice)
        let smallKana: Set<UInt32> = [0x3041,0x3043,0x3045,0x3047,0x3049, 0x30A1,0x30A3,0x30A5,0x30A7,0x30A9]
        if smallKana.contains(v) {
            return self
        }

        // Special cases first (ち/ツ and つ/ツ)
        if let mapped = hiraSpecial[v] ?? kataSpecial[v] {
            replacement = UnicodeScalar(mapped)
        }

        if replacement == nil {
            // Try k-/g-, s-/z-, t-/d- (excluding chi/tsu), h-/b-
            replacement = mapDakuten(h: hKa, hv: hGa, k: kKa, kv: kGa)
                ?? mapDakuten(h: hSa, hv: hZa, k: kSa, kv: kZa)
                ?? mapDakuten(h: hTa, hv: hDa, k: kTa, kv: kDa)
                ?? mapDakuten(h: hHa, hv: hBa, k: kHa, kv: kBa)
        }

        guard let voiced = replacement else { return self }
        scalars[idx] = voiced
        return String(String.UnicodeScalarView(scalars))
    }

    /// Returns both the original string and, if applicable, a variant with the initial kana voiced (rendaku).
    /// If no rendaku form exists, returns just `[self]`.
    func includingRendakuVariant() -> [String] {
        let voiced = self.withInitialRendaku()
        if voiced == self { return [self] }
        return [self, voiced]
    }
}
extension Character {
    /// Returns true if character is a hiragana character
    var isHiragana: Bool {
        return self.unicodeScalars.first!.value >= 0x3040 && self.unicodeScalars.first!.value <= 0x309F
    }
    
    /// Returns true if character is a katakana character
    var isKatakana: Bool {
        return self.unicodeScalars.first!.value >= 0x30A0 && self.unicodeScalars.first!.value <= 0x30FF
    }
    
    /// Returns true is character is a hiragana or katakana character.
    var isKana: Bool {
        return self.isHiragana || self.isKatakana
    }
    
    /// Returns true if character is a kanji/hanja character
    var isKanji: Bool {
        return self.unicodeScalars.first!.value >= 0x4E00 && self.unicodeScalars.first!.value <= 0x9FFF
    }
}

