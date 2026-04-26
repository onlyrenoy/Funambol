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

    @MainActor
    func testLoadImageBadResponseSetsErrorState() async {
        let viewModel = PuzzleViewModel(imageLoader: FakeImageLoader(result: .failure(ImageErrors.badResponse)))

        await viewModel.loadImage()

        assertErrorState(viewModel.state, equals: .badResponse)
    }

    @MainActor
    func testLoadImageStatusCodeSetsErrorState() async {
        let viewModel = PuzzleViewModel(imageLoader: FakeImageLoader(result: .failure(ImageErrors.statusCode)))

        await viewModel.loadImage()

        assertErrorState(viewModel.state, equals: .statusCode)
    }

    @MainActor
    func testLoadImageInvalidImageDataSetsErrorState() async {
        let viewModel = PuzzleViewModel(imageLoader: FakeImageLoader(result: .failure(ImageErrors.invalidImageData)))

        await viewModel.loadImage()

        assertErrorState(viewModel.state, equals: .invalidImageData)
    }

    @MainActor
    func testRestartGameResetsPuzzleCompletion() async {
        let viewModel = PuzzleViewModel(board: almostSolvedBoard())
        viewModel.isPuzzleComplete = true

        viewModel.restartGame()

        XCTAssertEqual(viewModel.board.tiles.count, Board.totalTiles)
        XCTAssertFalse(viewModel.board.isSolved)
        XCTAssertFalse(viewModel.isPuzzleComplete)
    }

    @MainActor
    func testSwapTileSetsPuzzleCompleteWhenBoardBecomesSolved() async {
        let board = almostSolvedBoard()
        let viewModel = PuzzleViewModel(board: board)
        let sourceTile = board.tiles[0].id
        let targetTile = board.tiles[1].id

        viewModel.swapTile(source: sourceTile, target: targetTile)

        XCTAssertTrue(viewModel.board.isSolved)
        XCTAssertTrue(viewModel.isPuzzleComplete)
    }

    private func almostSolvedBoard() -> Board {
        var tiles = self.tiles
        tiles.swapAt(0, 1)
        return Board(tiles: tiles)
    }

    private func assertErrorState(_ state: PuzzleViewModel.ViewState,
                                  equals expectedError: ImageErrors,
                                  file: StaticString = #filePath,
                                  line: UInt = #line) {
        guard case .error(let error) = state else {
            XCTFail("Expected error state", file: file, line: line)
            return
        }

        switch (error, expectedError) {
        case (.requestFailed, .requestFailed),
             (.badResponse, .badResponse),
             (.statusCode, .statusCode),
             (.invalidImageData, .invalidImageData):
            break
        default:
            XCTFail("Expected \(expectedError), got \(error)", file: file, line: line)
        }
    }
}

private struct FakeImageLoader: ImageLoader {
    let result: Result<LoadedImage, Error>

    func loadImage() async throws -> LoadedImage {
        try result.get()
    }
}
