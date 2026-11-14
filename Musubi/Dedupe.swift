import Foundation
import SwiftData

// Periodically run this to self-heal any duplicate Kanji.
// Reassigns relationships to a single canonical Kanji and deletes duplicates.
func dedupeKanji(in context: ModelContext) throws {
    let all = try context.fetch(FetchDescriptor<Kanji>())
    let grouped = Dictionary(grouping: all, by: { $0._kanji })

    for (_, group) in grouped where group.count > 1 {
        // Choose a canonical record to keep (earliest created wins)
        let keep = group.sorted(by: { $0.created < $1.created }).first!
        for dup in group.dropFirst() {
            // Repoint relationships from dup -> keep
            for word in dup.relatedWords {
                if !word.kanji.contains(keep) {
                    word.kanji.append(keep)
                }
                if let idx = word.kanji.firstIndex(of: dup) {
                    word.kanji.remove(at: idx)
                }
            }
            // Delete the duplicate
            context.delete(dup)
        }
    }
    if context.hasChanges {
        try context.save()
    }
}

// Initial Run Kanji

func restoreKanji(in context: ModelContext) throws {
    let all = try context.fetch(FetchDescriptor<Word>())
    for word in all {
        word.rebuildKanji(in: context)
    }
}
