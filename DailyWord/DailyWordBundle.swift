//
//  DailyWordBundle.swift
//  DailyWord
//
//  Created by Royston Martha on 7/8/26.
//

import WidgetKit
import SwiftUI

@main
struct DailyWordBundle: WidgetBundle {
    var body: some Widget {
        DailyWord()
        DailyWordControl()
    }
}
