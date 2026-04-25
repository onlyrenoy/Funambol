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
    static let grid = 3
    static let totalTiles = 9
    
    var tiles: [Tile]
    
    init(tiles: [Tile]) {
        self.tiles = tiles
    }
    
    var isSolved: Bool {
        tiles.enumerated().allSatisfy { index, tile in
            tile.originalIndex == index
        }
    }
    
    func newGame() -> Board {
        let boardTiles = Board(tiles: [])
        if tiles.count > 0 {
            var order = Array(0..<tiles.count)
            repeat {
                order.shuffle()
            } while order.enumerated().contains(where: { index, val in
                index == val
            })

            let tiles = order.map { Tile(originalIndex: $0) }
            
            return Board(tiles: tiles)
        }
        return boardTiles
    }
    
    mutating func swap(tile: UUID, with targetTile: UUID) -> Bool {
        guard let tile = tiles.firstIndex(where: {$0.id == tile}),
              let target = tiles.firstIndex(where: {$0.id == targetTile}) else { return false }
        
        tiles.swapAt(tile, target)
        return true
    }
    
}
