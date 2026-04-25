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
    let isCorrectPosition: Bool

    @State private var correctBorderProgress: CGFloat = 0
    @State private var correctBorderOpacity: Double = 0
    @State private var correctBorderAnimationID = 0
    
    var body: some View {
        tileImage
            .frame(width: tileSide, height: tileSide)
            .background(Color.black)
            .overlay(correctPositionBorder)
            .contentShape(Rectangle())
            .draggable(tile.id.uuidString)
            .onChange(of: isCorrectPosition) { _, newValue in
                if newValue {
                    animateCorrectPositionBorder()
                } else {
                    correctBorderProgress = 0
                    correctBorderOpacity = 0
                }
            }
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

    private var correctPositionBorder: some View {
        Rectangle()
            .trim(from: 0, to: correctBorderProgress)
            .stroke(Color.white, lineWidth: 3)
            .opacity(correctBorderOpacity)
            .padding(1.5)
    }

    private func animateCorrectPositionBorder() {
        correctBorderAnimationID += 1
        let animationID = correctBorderAnimationID

        correctBorderProgress = 0
        correctBorderOpacity = 1

        withAnimation(.easeOut(duration: 0.45)) {
            correctBorderProgress = 1
        }

        withAnimation(.easeOut(duration: 0.25).delay(0.55)) {
            correctBorderOpacity = 0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            guard animationID == correctBorderAnimationID else { return }
            correctBorderProgress = 0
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
