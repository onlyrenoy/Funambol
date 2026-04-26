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
        let board = Board.newGame()
        
        XCTAssertEqual(board.tiles.count, 9)
        XCTAssertFalse(board.isSolved)
    }
    
    
    
    func testBoardHasNineTilesIsSolved() {
        var board = Board.newGame()
        
        board.tiles = tiles
        
        XCTAssertEqual(board.tiles.count, 9)
        XCTAssertTrue(board.isSolved)
    }
    
    func testSwapTwoTiles() {
        var board = Board.newGame()
        
        let sourceTile = board.tiles[0].id
        let targerTile = board.tiles[8].id
        
        let didSwap = board.swap(tile: sourceTile, with: targerTile)
        
        XCTAssertTrue(didSwap)
        XCTAssertFalse(board.isSolved)
    }
    
    @MainActor
    func testInitialState() async {
        let viewModel = PuzzleViewModel()

        XCTAssertEqual(viewModel.board.tiles.count, Board.totalTiles)
        XCTAssertFalse(viewModel.isPuzzleComplete)

        guard case .idle = viewModel.state else {
            XCTFail("Expected initial state to be idle")
            return
        }
    }
}
