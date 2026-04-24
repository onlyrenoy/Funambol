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

struct Board: Codable {
    let grid = 3
    let totalTiles = 9
    
    var tiles: [Tile]
    
    init(tiles: [Tile]) {
        self.tiles = tiles
    }
}
