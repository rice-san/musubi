//
//  ServiceFunctions.swift
//  Musubi
//
//  Created by Royston Martha on 12/13/22.
//

import Foundation


extension String {
    // Determine if a string is Japanese characters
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
    
    var isKanji: Bool {
        return self.isJapanese && !self.isKana
    }
    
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
}
extension Character {
    // XCode AI generation might actually be scary intuitive...
    var isHiragana: Bool {
        return self.unicodeScalars.first!.value >= 0x3040 && self.unicodeScalars.first!.value <= 0x309F
    }
    
    var isKatakana: Bool {
        return self.unicodeScalars.first!.value >= 0x30A0 && self.unicodeScalars.first!.value <= 0x30FF
    }
    
    var isKana: Bool {
        return self.isHiragana || self.isKatakana
    }
    
    var isKanji: Bool {
        return self.unicodeScalars.first!.value >= 0x4E00 && self.unicodeScalars.first!.value <= 0x9FFF
    }
}

