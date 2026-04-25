//
//  FunambolApp.swift
//  Funambol
//
//  Created by Renoy Chowdhury on 24/04/26.
//

import SwiftUI

@main
struct FunambolApp: App {
    var body: some Scene {
        WindowGroup {
            MainScreen(viewModel: PuzzleViewModel())
        }
    }
}
