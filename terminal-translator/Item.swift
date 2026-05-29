//
//  Item.swift
//  terminal-translator
//
//  Created by Gabriel Arruda on 29/05/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
