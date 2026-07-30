//
//  PhotosGridView.swift
//  MyFlickrApp
//
//  Created by Kim Le on 3/27/26.
//

import SwiftUI

struct PhotosGridView: View {
    @StateObject private var viewModel = PhotosViewModel()
    
    private let columns = [
            GridItem(.adaptive(minimum: 100), spacing: 2)
        ]
    
    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .loading:
                    ProgressView("Loading Photos...")
                          
                case .loaded(let photos):
                    if photos.isEmpty {
                        ContentUnavailableView.search(text: viewModel.searchText)
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 2) {
                                ForEach(photos) { photo in
                                    NavigationLink(destination: PhotoDetailView(photo: photo)) {
                                        AsyncImage(url: URL(string: photo.media.m)) { img in
                                            img.resizable()
                                               .frame(minWidth: 0, maxWidth: .infinity)
                                               .aspectRatio(1, contentMode: .fill)
                                        } placeholder: {
                                            Color.gray.opacity(0.1)
                                        }
                                        .clipped()
                                    }
                                }
                            }
                            .padding(.horizontal, 2)
                        }
                    }
                                    
                case .error(let message):
                    VStack {
                        Text("Uh oh!").font(.headline)
                        Text(message).foregroundColor(.red)
                        Button("Retry"){
                            Task { await viewModel.updatePhotos() }
                        }
                    }
                }
            }
            .navigationTitle("Flickr")
            .searchable(text: $viewModel.searchText, placement: .navigationBarDrawer(displayMode: .always))
            .task { await viewModel.updatePhotos() }
            .refreshable { await viewModel.updatePhotos() }
        }
    }
}

#Preview {
    PhotosGridView()
}
