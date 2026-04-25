//
//  ImageLoader.swift
//  Funambol
//
//  Created by Renoy Chowdhury on 25/04/26.
//

import UIKit

struct LoadedImage {
    let image: UIImage
    
    init(image: UIImage) {
        self.image = image
    }
}

protocol ImageLoader {
    func loadImage() async throws -> LoadedImage
}

struct BaseImageLoader: ImageLoader {
    let remoteURL: URL
    
    init(remoteURL: URL = URL(string: "https://picsum.photos/1024")!) {
        self.remoteURL = remoteURL
    }
    
    func loadImage() async throws -> LoadedImage {
        let image = try await loadRemoteImage()
        return LoadedImage(image: image)
    }
    
    func loadRemoteImage() async throws -> UIImage {
        let (data, response): (Data, URLResponse)
        
        do {
            (data, response) = try await URLSession.shared.data(from: remoteURL)
        } catch {
            throw ImageErrors.requestFailed
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ImageErrors.badResponse
        }
        
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw ImageErrors.statusCode
        }
        
        guard let image = UIImage(data: data) else {
            throw ImageErrors.invalidImageData
        }
        
        return image
    }
    
    
}

enum ImageErrors: Error {
    case requestFailed
    case badResponse
    case statusCode
    case invalidImageData
    
    var errorDescription: String? {
        switch self {
        case .requestFailed:
            return "Unable to load the image."
        case .badResponse:
            return "invalid response."
        case .statusCode:
            return "The image request failed."
        case .invalidImageData:
            return "invalid image."
        }
    }
}
