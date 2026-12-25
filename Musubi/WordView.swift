//
//  WordView.swift
//  Musubi
//
//  Created by Royston Martha on 9/13/25.
//

import SwiftUI
import Observation

struct WordEntryView: View {
    // Accept a binding so we can replace the current Word with a newly created one.
    @Binding var word: Word

    @State private var editingWord = false
    @State private var editingReading = false

    // Local state for confirmation dialog
    @State private var pendingEditedText: String = ""
    @State private var showOverwriteCreateDialog = false

    init(word: Binding<Word>) {
        self._word = word
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        HStack(alignment: .top) {
                            // Right section: kanji and readings
                            VStack(alignment: .center, spacing: 12) {
                                Text(word.meaning.first ?? "")
                                    .font(.largeTitle)
                                    .bold()

                                Text("JLPT: \(word.jlptLevel)")
                                    .font(.title)
                                    .foregroundColor(.secondary)
                                Text("Strength: 5")
                                    .font(.title)
                                    .foregroundColor(.secondary)
                            }
                            .frame(minWidth: 200)
                            .padding(12)
                            Spacer()
                            WordRenderer(word: word, editWord: $editingWord, editReading: $editingReading)
                                .frame(maxWidth: 160)
                                .toolbar {
                                    ToolbarItem(placement: .topBarLeading) {
                                        Button(action: {
                                            // TODO: Implement back action
                                        }) {
                                            Label("Back", systemImage: "chevron.left")
                                        }
                                    }
                                    ToolbarItem(placement: .topBarTrailing) {
                                        Button(action: {
                                            // TODO: Implement new word action
                                        }) {
                                            Label("New Word", systemImage: "plus")
                                        }
                                    }
                                }
                            // Left section: meaning, JLPT, strength
                            
                        }
                        // ... add more sections if needed
                    }
                }

                // Lightweight overlay editor
                if editingWord {
                    WordEditSubView(
                        initialText: word.literal,
                        editingWord: $editingWord,
                        onSave: { newText in
                            // Overwrite existing (only used if you later choose to call onSave explicitly)
                            overwriteCurrentWord(with: newText)
                        },
                        onCreate: { newText in
                            // In Option C we want to confirm overwrite vs create when dirty on focus loss.
                            // We capture the text and show a dialog here.
                            pendingEditedText = newText
                            showOverwriteCreateDialog = true
                        },
                        onCancel: {
                            // Nothing to do; just closing overlay
                        }
                    )
                    .zIndex(2)
                    .transition(.opacity)
                    .toolbar{
                        ToolbarItem(placement: .cancellationAction) {
                            Button(action: {editingWord = false}) {
                                Label("Cancel", systemImage: "xmark")
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button(action: {showOverwriteCreateDialog = true}) {
                                Label("Confirm", systemImage: "checkmark")
                            }
                        }
                    }
                }
            }
        }
        // Confirmation dialog shown when the editor detects dirty text on focus loss
        .confirmationDialog(
            "Apply changes",
            isPresented: $showOverwriteCreateDialog,
            titleVisibility: .visible
        ) {
            Button("Overwrite Existing", role: .none) {
                overwriteCurrentWord(with: pendingEditedText)
                editingWord = false
            }
            Button("Create New", role: .none) {
                createAndSwitch(to: pendingEditedText)
                editingWord = false
            }
            Button("Cancel", role: .cancel) {
                editingWord = false
            }
        } message: {
            Text("Do you want to update the current word or create a new one?")
        }
    }

    private func overwriteCurrentWord(with text: String) {
        word.literal = text
    }

    private func createAndSwitch(to text: String) {
        let new = Word(word: text)
        // Rebind to the new instance so the view updates to show it.
        word = new
    }
}

struct WordRenderer: View {
    let word: Word
    @Binding var editWord: Bool
    @Binding var editReading: Bool
    var body: some View {
        let columns = [GridItem(.flexible()), GridItem(.flexible(minimum: CGFloat(12), maximum: CGFloat(16)))]
        if word.specialReading {
            LazyVGrid(columns: columns, alignment: .center, spacing: 8) {
                ForEach(Array(word.literal), id: \.self) { k in
                    Text(String(k))
                        .font(.largeTitle)
                        .fontWeight(.bold)
                }
                Text(word.reading)
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
            .padding()
        } else {
            // Show a grid of kanji with their readings below
            LazyVGrid(columns: columns, alignment: .center) {
                ForEach(Array(zip(Array(word.literal), word.renderedReading)), id: \.0) { pair in
                    Text(String(pair.0))
                        .font(.system(size: 64, design: .default))
                        .dynamicTypeSize(.large ... .accessibility5)
                        .onLongPressGesture {
                            // Start editing without mutating the model
                            editWord = true
                        }
                    Text(pair.1)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
        }
    }
}

struct WordEditSubView: View {
    let initialText: String
    @Binding var editingWord: Bool
    var onSave: (String) -> Void
    var onCreate: (String) -> Void
    var onCancel: () -> Void

    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    private var isDirty: Bool {
        !text.isEmpty && text != initialText
    }

    var body: some View {
        NavigationStack{
            VStack(alignment: .center, spacing: 24) {
                Spacer()
                TextField(initialText, text: $text)
                    .textFieldStyle(.plain)
                    .font(Font.largeTitle.bold())
                    .cornerRadius(24.0)
                    .multilineTextAlignment(.center)
                    .focused($isFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        // Treat Return like losing focus: if dirty ask parent to decide (via onCreate hook),
                        // else cancel.
                        handleCommitOrCancel()
                    }
                
                Text("Word")
                    .font(.caption)
                    .foregroundColor(Color(.systemGray))
                
                Spacer()
            }
            .scrollDismissesKeyboard(.immediately)
            .padding()
            .background(.ultraThinMaterial)
            .onAppear {
                text = initialText
                // Focus when the overlay appears
                DispatchQueue.main.async {
                    self.isFocused = true
                }
            }
            .onChange(of: isFocused) {
                if !isFocused {
                    // Lost focus: create path triggers confirmation in parent, cancel otherwise
                    handleCommitOrCancel()
                }
            }
        }
    }

    private func handleCommitOrCancel() {
        if isDirty {
            // In this flow, "create" means "there are changes" — the parent will show the confirmation dialog.
            onCreate(text)
        } else {
            onCancel()
            editingWord = false
        }
    }
}

#Preview {
    // Local default for testing
    @Previewable @State var previewWord = Word(word: "食べる", readings: ["た","べ","る"], meaning: "to eat; with longer text to check the wrapping of longitudinal")
    return WordEntryView(word: $previewWord)
}
