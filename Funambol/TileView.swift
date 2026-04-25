//
//  TileView.swift
//  Funambol
//
//  Created by Renoy Chowdhury on 25/04/26.
//
import SwiftUI
import UIKit

struct BoardView: View {
    let board: Board
    let image: UIImage
    let boardSide: CGFloat
    let onSwap: (UUID, UUID) -> Void
    
    var body: some View {
        let tileSide = boardSide / CGFloat(Board.grid)
        let colums = Array(repeating: GridItem(.fixed(tileSide), spacing: 0),
                           count: Board.grid)
        
        LazyVGrid(columns: colums, spacing: 0) {
            ForEach(board.tiles) { tile in
                TileView(tile: tile,
                         image: image,
                         tileSide: tileSide)
                .dropDestination(for: String.self) { items, _ in
                    guard let item = items.first, let id = UUID(uuidString: item) else { return false }
                 
                    onSwap(id, tile.id)
                    return true
                }
            }
        }
        .frame(width: boardSide, height: boardSide)
    }
}

struct TileView: View {
    var tile: Tile
    let image: UIImage
    let tileSide: CGFloat
    
    var body: some View {
        tileImage
            .frame(width: tileSide, height: tileSide)
            .background(Color.black)
            .contentShape(Rectangle())
            .draggable(tile.id.uuidString)
    }
    
    @ViewBuilder
    var tileImage: some View {
        if let slice = image.puzzleSlice(at: tile.originalIndex, gridSize: 3) {
            Image(uiImage: slice)
                .resizable()
                .scaledToFit()
                .frame(width: tileSide, height: tileSide)
        } else {
            Color.black
        }
    }
}

extension UIImage {
    func puzzleSlice(at index: Int, gridSize: Int) -> UIImage? {
        guard let cgImage else {
            return nil
        }

        let side = min(cgImage.width, cgImage.height)
        let originX = (cgImage.width - side) / 2
        let originY = (cgImage.height - side) / 2

        let row = index / gridSize
        let column = index % gridSize

        let minX = originX + (side * column) / gridSize
        let maxX = originX + (side * (column + 1)) / gridSize
        let minY = originY + (side * row) / gridSize
        let maxY = originY + (side * (row + 1)) / gridSize

        let rect = CGRect(
            x: minX,
            y: minY,
            width: maxX - minX,
            height: maxY - minY
        )

        guard let slice = cgImage.cropping(to: rect) else {
            return nil
        }

        return UIImage(cgImage: slice, scale: scale, orientation: imageOrientation)
    }
}
