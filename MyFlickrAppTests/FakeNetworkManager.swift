//
//  FakeNetworkManager.swift
//  MyFlickrAppTests
//
//  Created by Kim Le on 3/27/26.
//

import Foundation
import Combine
@testable import MyFlickrApp


class FakeNetworkManager: PhotoService {
    var testPath: String = ""

    func fetchPhoto(with tags: String) -> AnyPublisher<[Photo], Error> {
        let bundle = Bundle(for: FakeNetworkManager.self)

        guard let urlObj = bundle.url(forResource: testPath, withExtension: "json") else {
            print("FILE NOT FOUND: \(testPath).json")
            return Fail(error: URLError(.fileDoesNotExist))
                .eraseToAnyPublisher()
        }
        do {
            let data = try Data(contentsOf: urlObj)
            let decoded = try JSONDecoder().decode(FlickrResponse.self, from: data)
            return Just(decoded.items)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } catch {
            return Fail(error: error).eraseToAnyPublisher()
        }
    }
}
