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
    
    static func newGame() -> Board {
        let tiles = shuffledOrder().map { Tile(originalIndex: $0) }
        return Board(tiles: tiles)
    }
    
    mutating func swap(tile: UUID, with targetTile: UUID) -> Bool {
        guard tile != targetTile,
              let tile = tiles.firstIndex(where: {$0.id == tile}),
              let target = tiles.firstIndex(where: {$0.id == targetTile}),
                !isCorrectTilePosition(at: tile),
                !isCorrectTilePosition(at: target) else { return false }
        
        tiles.swapAt(tile, target)
        return true
    }
    
    func isCorrectTilePosition(at index: Int) -> Bool {
        tiles[index].originalIndex == index
    }
    
    private static func shuffledOrder() -> [Int] {
        var order = Array(0..<totalTiles)

        repeat {
            order.shuffle()
        } while order.enumerated().contains(where: { index, value in
            index == value
        })

        return order
    }
    
}
