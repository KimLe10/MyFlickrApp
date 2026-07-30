//
//  PhotoDetailView.swift
//  MyFlickrApp
//
//  Created by Kim Le on 3/27/26.
//

import SwiftUI

struct PhotoDetailView: View {
    let photo: Photo
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                AsyncImage(url: URL(string:photo.media.m)) { img in
                    img.resizable().scaledToFit()
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(maxHeight: 300)
                .cornerRadius(20)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("\(photo.title)").font(.largeTitle).bold()
                    Text("By: \(photo.author)").font(.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
        }
        .navigationTitle("Details")
    }
}
