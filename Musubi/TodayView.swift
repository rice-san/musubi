//
//  TodayView.swift
//  Musubi
//
//  Created by Royston Martha on 11/12/26.
//

import SwiftUI

struct TodayView: View {
    @State private var showNewSheet = false
    var body: some View {
        NavigationStack{
            Text("Today's Goals")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showNewSheet.toggle()}) {
                            Label("Add Item", systemImage: "plus")
                            
                        }
                    }
                }
            }.sheet(isPresented: $showNewSheet, onDismiss: {showNewSheet = false}) {
                NewWordView(shouldShow: $showNewSheet)
        }
    }
}

#Preview {
    TodayView()
}
