//
//  Tile.swift
//  Funambol
//
//  Created by Renoy Chowdhury on 24/04/26.
//

import Foundation

struct Tile: Identifiable, Codable {
    let id: UUID
    let originalIndex: Int
    
    init(id: UUID = UUID(), originalIndex: Int) {
        self.id = id
        self.originalIndex = originalIndex
    }
}
