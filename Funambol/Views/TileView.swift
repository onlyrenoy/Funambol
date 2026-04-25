//
//  TileView.swift
//  Funambol
//
//  Created by Renoy Chowdhury on 25/04/26.
//
import SwiftUI
import UIKit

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
                .clipped()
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

        let rawSide = min(cgImage.width, cgImage.height)
        let side = (rawSide / gridSize) * gridSize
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
