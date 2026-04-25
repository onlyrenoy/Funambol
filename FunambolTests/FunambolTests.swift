//
//  FunambolTests.swift
//  FunambolTests
//
//  Created by Renoy Chowdhury on 24/04/26.
//

import XCTest
@testable import Funambol

final class FunambolTests: XCTestCase {

    var tiles: [Tile] {
        var tiles: [Tile] = []
        for tile in 0...8 {
            tiles.append(Tile(originalIndex: tile))
        }
        
        return tiles
    }
    
    func testBoardHasNineTilesNotSolved() {
        let board = Board(tiles: tiles).newGame()
        
        XCTAssertEqual(board.tiles.count, 9)
        XCTAssertFalse(board.isSolved)
    }
    
    
    
    func testBoardHasNineTilesIsSolved() {
        var board = Board(tiles: tiles).newGame()
        
        board.tiles = tiles
        
        XCTAssertEqual(board.tiles.count, 9)
        XCTAssertTrue(board.isSolved)
    }
    
    func testSwapTwoTiles() {
        var board = Board(tiles: tiles).newGame()
        
        let sourceTile = board.tiles[0].id
        let targerTile = board.tiles[8].id
        
        let didSwap = board.swap(tile: sourceTile, with: targerTile)
        
        XCTAssertTrue(didSwap)
        XCTAssertFalse(board.isSolved)
    }
}
