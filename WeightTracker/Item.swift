//
//  Item.swift
//  WeightTracker
//
//  Created by Coby Herba on 12/2/26.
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
