//
//  PhotosViewModel.swift
//  MyFlickrApp
//
//  Created by Kim Le on 3/27/26.
//

import Foundation
import Combine

enum ViewState {
    case loading
    case loaded([Photo])
    case error(String)
}

final class PhotosViewModel: ObservableObject {
    @Published var state: ViewState = .loading
    @Published var searchText: String = ""
    
    private var cancellables = Set<AnyCancellable>()
    private var service: PhotoService
    
    init(service: PhotoService = NetworkManager()){
        self.service = service
        createSearchBinding()
    }

    deinit {
        // Force all active timers and network calls to stop immediately
        cancellables.forEach { $0.cancel() }
        cancellables.removeAll()
    }

    private func createSearchBinding() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] searchWord in
                Task { [weak self] in
                    await self?.updatePhotos(with: searchWord)
                }
            }
            .store(in: &cancellables)
    }
    
    @MainActor
    func updatePhotos(with tags: String? = nil) async {
        let query = tags ?? (searchText.isEmpty ? "flowers" : searchText)
        state = .loading
        
        do {
            let photos = try await service.fetchPhoto(with: query)
                .values
                .first(where: { _ in true })

            guard let photos = photos else {
                self.state = .error("No data found")
                return
            }
            self.state = .loaded(photos)
        } catch {
            self.state = .error(error.localizedDescription)
        }
    }
}
