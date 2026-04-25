//
//  MainScreen.swift
//  Funambol
//
//  Created by Renoy Chowdhury on 25/04/26.
//

import SwiftUI

struct MainScreen: View {
    @Bindable var viewModel: PuzzleViewModel
    
    var body: some View {
        GeometryReader { geometry in
            let layout = LayoutMetrics(geometry: geometry)
            
            ZStack {
                Color.black
                VStack {
                    switch viewModel.state {
                    case .idle, .loading:
                        loadingState(boardSide: layout.boardSide)
                    case .content(let image):
                        BoardView(board: viewModel.board,
                                  image: image,
                                  boardSide: layout.boardSide,
                                  onSwap: viewModel.swapTile(source:target:))
                    case .error(let imageErrors):
                        failedState(error: imageErrors,
                                    boardSide: layout.boardSide)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, layout.horizontalPadding)
                .padding(.vertical, layout.verticalPadding)
            }
            .task {
                await viewModel.loadImage()
            }
            .ignoresSafeArea()
        }
    }
    
    private func loadingState(boardSide: CGFloat) -> some View {
        VStack {
            ProgressView()
                .controlSize(.large)
                .tint(.white)
        }
        .frame(width: boardSide, height: boardSide)
    }
    
    func failedState(error: ImageErrors,
                     boardSide: CGFloat) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.yellow)

            Text(error.localizedDescription)
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .padding(.horizontal, 24)

            Button {
                Task {
                    await viewModel.loadImage()
                }
            } label: {
                Label("Retry", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Color.white, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(width: boardSide, height: boardSide)
    }
}

#Preview {
    
    let tiles = [Tile(originalIndex: 0),
                 Tile(originalIndex: 1),
                 Tile(originalIndex: 2),
                 Tile(originalIndex: 3),
                 Tile(originalIndex: 4),
                 Tile(originalIndex: 5),
                 Tile(originalIndex: 6),
                 Tile(originalIndex: 7),
                 Tile(originalIndex: 8),]
    
    MainScreen(viewModel: PuzzleViewModel(board: Board(tiles: tiles),
                                          imageLoader: BaseImageLoader()))
}

private struct LayoutMetrics {
    let boardSide: CGFloat
    let horizontalPadding: CGFloat
    let verticalPadding: CGFloat
    let controlTopPadding: CGFloat
    let controlTrailingPadding: CGFloat

    init(geometry: GeometryProxy) {
        let isLandscape = geometry.size.width > geometry.size.height
        let safeArea = geometry.safeAreaInsets
        let horizontalPadding: CGFloat = isLandscape ? 24 : 0
        let verticalPadding: CGFloat = isLandscape ? 16 : 88
        let availableWidth = geometry.size.width - safeArea.leading - safeArea.trailing - horizontalPadding * 2
        let availableHeight = geometry.size.height - safeArea.top - safeArea.bottom - verticalPadding * 2

        self.boardSide = max(0, min(availableWidth, availableHeight))
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.controlTopPadding = safeArea.top + 8
        self.controlTrailingPadding = safeArea.trailing + 16
    }
}
