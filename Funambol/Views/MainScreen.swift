//
//  MainScreen.swift
//  Funambol
//
//  Created by Renoy Chowdhury on 25/04/26.
//

import SwiftUI

struct MainScreen: View {
    @Bindable var viewModel: PuzzleViewModel
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var isLandscape: Bool {
        verticalSizeClass == .compact
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack {
                switch viewModel.state {
                case .idle, .loading:
                    loadingState()
                        .frame(maxWidth: .infinity)
                        .aspectRatio(1, contentMode: .fit)
                case .content(let image):
                    BoardView(board: viewModel.board,
                              image: image,
                              onSwap: viewModel.swapTile(source:target:))
                        .frame(maxWidth: .infinity)
                        .aspectRatio(1, contentMode: .fit)
                case .error(let imageErrors):
                    failedState(error: imageErrors)
                        .frame(maxWidth: .infinity)
                        .aspectRatio(1, contentMode: .fit)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, isLandscape ? 24 : 0)
            .padding(.vertical, isLandscape ? 16 : 88)

            restartButton()
        }
        .task {
            await viewModel.loadImage()
        }
        .alert("Completed", isPresented: $viewModel.isPuzzleComplete) {
            Button("Shuffle again") {
                viewModel.restartGame()
            }

            Button("OK", role: .cancel) {}
        } message: {
            Text("You completed the puzzle.")
        }
    }

    private func restartButton() -> some View {
        VStack{
            Spacer()
            HStack {
                Spacer()
                Button {
                    viewModel.restartGame()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Color.white.opacity(0.10), in: Circle())
                }
            }
            .padding(40)
        }
    }

    private func loadingState() -> some View {
        VStack {
            ProgressView()
                .controlSize(.large)
                .tint(.white)
        }
    }

    private func failedState(error: ImageErrors) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.yellow)

            Text(error.errorDescription ?? "")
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
    }
}

#Preview {
    MainScreen(viewModel: PuzzleViewModel())
}

