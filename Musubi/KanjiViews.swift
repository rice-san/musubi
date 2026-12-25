//
//  KanjiViews.swift
//  Musubi
//
//  Created by Royston Martha on 10/27/26.
//

import SwiftUI
import SwiftData

fileprivate let headerDefault : CGFloat = 60
fileprivate let textDefault : CGFloat = 18

/// View that disaplys a kanji character, either handdrawn or regular
struct RenderedKanji: View {
    @ScaledMetric fileprivate var scaledHeaderSize : CGFloat = headerDefault
    @ScaledMetric fileprivate var scaledTextSize: CGFloat = textDefault
    var kanji: Kanji
    var forceText = false
    var scaleBy : CGFloat = 1
    
    var body: some View {
        if (kanji.drawingData != nil && !forceText) {
            // Rendering here
        } else {
            Text(String(kanji.literal))
                .frame(width: scaledHeaderSize*scaleBy, height: scaledHeaderSize*scaleBy)
                .font(.system(size: scaledHeaderSize*scaleBy))
        }
    }
}

/// View that displays a kanji character, with a reading alongside it.
struct SingleKanjiView: View {
    @ScaledMetric fileprivate var scaledHeaderSize : CGFloat = headerDefault
    @ScaledMetric fileprivate var scaledTextSize: CGFloat = textDefault
    var character : String
    var reading : String
    var vertical = true
    
    var wordScaling : CGFloat = 1
    var readingScaling: CGFloat = 1
    
    var body: some View {
        if vertical {
            HStack(spacing: scaledTextSize*readingScaling*0.2) {
                Text(String(character.first!)).frame(width: scaledHeaderSize*wordScaling, height: scaledHeaderSize*wordScaling, alignment: .center)
                    .font(.system(size: scaledHeaderSize*wordScaling))
                Text(reading).frame(width: scaledTextSize*readingScaling)
                    .font(.system(size: scaledTextSize*readingScaling))
                    //.border(.red)
            }
        } else {
            VStack(spacing: scaledTextSize*readingScaling*0.2) {
                Text(reading).frame(height: scaledTextSize*readingScaling)
                    .font(.system(size: scaledTextSize*readingScaling))
                    //.border(.red)
                Text(String(character.first!)).frame(width: scaledHeaderSize*wordScaling, height: scaledHeaderSize*wordScaling, alignment: .center)
                    .font(.system(size: scaledHeaderSize*wordScaling))
            }
        }
    }
}

/// Displays just a word with an option to display it vertically or not
struct WordView: View {
    
    var isVertical = true
    @ScaledMetric fileprivate var scaledHeaderSize : CGFloat
    var scaling : CGFloat = 1
    
    var word: Word
    
    var body: some View {
        if isVertical {
            VStack {
                Text(word.literal)
                    .frame(width: scaledHeaderSize*scaling)
                    .font(.system(size: scaledHeaderSize*scaling))
            }
        }else{
            HStack {
                Text(word.literal)
                    .frame(height: scaledHeaderSize*scaling)
                    .font(.system(size: scaledHeaderSize*scaling))
            }
        }
    }
}

/// View for displaying a word along with its entered reading.
struct WordWithReadingView: View {
    
    @ScaledMetric fileprivate var scaledHeaderSize : CGFloat = headerDefault
    @ScaledMetric fileprivate var scaledTextSize: CGFloat = textDefault
    
    var word: Word
    
    var isVertical = true
    
    var wordScaling : CGFloat = 1
    var readingScaling: CGFloat = 1
    
    var body: some View {
        if word.specialReading {
            if isVertical {
                HStack(alignment: .center) {
                    Text(word.literal).frame(width: scaledHeaderSize*wordScaling)
                        .font(.system(size: scaledHeaderSize*wordScaling))
                    Text(word.reading)
                        .frame(width: scaledTextSize*readingScaling)
                        .font(.system(size: scaledTextSize*readingScaling))
                }
            }else{
                VStack(alignment: .center) {
                    Text(word.reading)
                        .frame(height: scaledTextSize*readingScaling)
                        .font(.system(size: scaledTextSize*readingScaling))
                    Text(word.literal).frame(height: scaledHeaderSize*wordScaling)
                        .font(.system(size: scaledHeaderSize*wordScaling))
                }
            }
        }else{
            if isVertical {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(zip(word.characters,word.renderedReading)), id: \.0) { pair in
                        SingleKanjiView(character: pair.0, reading: pair.1, wordScaling: wordScaling, readingScaling: readingScaling).padding(.zero)
                            //.border(.cyan)
                    }
                }
            }else{
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(Array(zip(word.characters,word.renderedReading)), id: \.0) { pair in
                        SingleKanjiView(character: pair.0, reading: pair.1, vertical: false, wordScaling: wordScaling, readingScaling: readingScaling)
                            .padding(.zero)
                            //.border(.cyan)
                    }
                }
            }
        }
    }
}

#Preview {
    SingleKanjiView(character: "感", reading: "かん")
}


enum KanjiOrderScheme : Int {
    case entryOrder = 0
    case jouyou
    case jlpt
}
