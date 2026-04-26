//
//  BoardView.swift
//  Funambol
//
//  Created by Renoy Chowdhury on 25/04/26.
//
import SwiftUI
import UIKit

struct BoardView: View {
    let board: Board
    let image: UIImage
    let onSwap: (UUID, UUID) -> Void
    
    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: Board.grid)

        LazyVGrid(columns: columns, spacing: 0) {
            ForEach(Array(board.tiles.enumerated()), id: \.element.id) { index, tile in
                TileView(tile: tile,
                         image: image,
                         isCorrectPosition: board.isCorrectTilePosition(at: index))
                .dropDestination(for: String.self) { items, _ in
                    guard let item = items.first,
                          let id = UUID(uuidString: item) else { return false }

                    onSwap(id, tile.id)
                    return true
                }
            }
        }
    }
}
