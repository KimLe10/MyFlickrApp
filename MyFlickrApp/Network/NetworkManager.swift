//
//  NetworkManager.swift
//  MyFlickrApp
//
//  Created by Kim Le on 3/27/26.
//

import Foundation
import Combine

enum NetworkError: Error, LocalizedError {
    case invalidURL, noData, serverError
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The URL provided was invalid."
        case .noData: return "No data was received from the server."
        case .serverError: return "The server encountered an error."
        }
    }
}

protocol PhotoService {
    func fetchPhoto(with tags: String) -> AnyPublisher<[Photo], Error>
}

final class NetworkManager: PhotoService {
    func fetchPhoto(with tags: String) -> AnyPublisher<[Photo], Error> {
        let encodedTag = tags.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "https://api.flickr.com/services/feeds/photos_public.gne?format=json&nojsoncallback=1&tags=\(encodedTag)")
        else {
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            //.print()
            .decode(type: FlickrResponse.self, decoder: JSONDecoder())
            .map(\.items)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
