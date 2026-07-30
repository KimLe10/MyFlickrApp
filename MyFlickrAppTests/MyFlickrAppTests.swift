//
//  MyFlickrAppTests.swift
//  MyFlickrAppTests
//
//  Created by Kim Le on 3/27/26.
//

import XCTest
import Combine
@testable import MyFlickrApp


final class MyFlickrAppTests: XCTestCase {

    var viewModel: PhotosViewModel!
    var fakeNetworkManager: FakeNetworkManager!

    override func setUpWithError() throws {
        fakeNetworkManager = FakeNetworkManager()
        viewModel = PhotosViewModel(service: fakeNetworkManager)
    }

    override func tearDownWithError() throws {
        viewModel = nil
        fakeNetworkManager = nil
        try super.tearDownWithError()
    }

    @MainActor
    func testFetchPhotos_WhenExpectingCorrectResults() async throws {
        fakeNetworkManager.testPath = "PhotosTest"
        await viewModel.updatePhotos(with: "flowers")

        guard case .loaded(let photos) = viewModel.state else {
            XCTFail("Expected .loaded, got \(viewModel.state)")
            return
        }
        XCTAssertEqual(photos.count, 3)
        XCTAssertEqual(photos[0].title, "Red Tulip")
        XCTAssertEqual(photos[0].media.m, "https://live.staticflickr.com/example/1001_m.jpg")
    }

    @MainActor
    func testFetchPhotos_WhenExpectingEmptyResults() async throws {
        fakeNetworkManager.testPath = "PhotosTestEmpty"
        await viewModel.updatePhotos(with: "xyzzynotfound")

        guard case .loaded(let photos) = viewModel.state else {
            XCTFail("Expected .loaded([]) for a well-formed but empty response, got \(viewModel.state)")
            return
        }
        XCTAssertTrue(photos.isEmpty)
    }

    @MainActor
    func testFetchPhotos_WhenExpectingError() async throws {
        fakeNetworkManager.testPath = "ThisFixtureDoesNotExist"
        await viewModel.updatePhotos(with: "anything")

        guard case .error(let message) = viewModel.state else {
            XCTFail("Expected .error for a missing/unreadable fixture, got \(viewModel.state)")
            return
        }
        XCTAssertFalse(message.isEmpty)
    }

    @MainActor
    func testSearchTextBinding_DebouncesAndTriggersFetch() async throws {
        fakeNetworkManager.testPath = "PhotosTest"
        viewModel.searchText = "tulip"

        // The binding debounces for 300ms before calling updatePhotos; wait past that.
        try await Task.sleep(nanoseconds: 500_000_000)

        guard case .loaded(let photos) = viewModel.state else {
            XCTFail("Expected search text change to debounce and land in .loaded, got \(viewModel.state)")
            return
        }
        XCTAssertEqual(photos.count, 3)
    }
}
