//
//  ViewModel.swift
//  Funambol
//
//  Created by Renoy Chowdhury on 25/04/26.
//

import SwiftUI
import UIKit

@MainActor
@Observable
final class PuzzleViewModel {
    enum ViewState {
        case idle
        case loading
        case content(UIImage)
        case error(ImageErrors)

        var canStartLoading: Bool {
            switch self {
            case .idle, .error:
                return true
            case .loading, .content:
                return false
            }
        }
    }
    
    var board: Board
    var imageLoader: ImageLoader
    var image: UIImage?
    
    var state: ViewState = .idle
    
    var isPuzzleComplete = false
    
    init(board: Board = .newGame(),
         imageLoader: ImageLoader = BaseImageLoader()) {
        self.board = board
        self.imageLoader = imageLoader
    }
    
    func loadImage() async {
        state = .loading
        do {
            let result = try await imageLoader.loadImage()
            state = .content(result.image)
        } catch ImageErrors.requestFailed {
            if let fallbackImage = UIImage(named: "fallback") {
                state = .content(fallbackImage)
            } else {
                state = .error(.requestFailed)
            }
        } catch let error as ImageErrors {
            state = .error(error)
        } catch {
            state = .error(.requestFailed)
        }
        
    }
    
    func swapTile(source: UUID, target: UUID) {
        guard board.swap(tile: source, with: target) else { return }
        
        self.isPuzzleComplete = board.isSolved
    }
    
    func restartGame() {
        self.board = .newGame()
        self.isPuzzleComplete = false
    }
}
