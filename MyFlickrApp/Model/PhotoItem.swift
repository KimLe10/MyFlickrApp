//
//  PhotoItem.swift
//  MyFlickrApp
//
//  Created by Kim Le on 3/27/26.
//

/*
 Create a user interface with a search bar at the top and a list or grid below it to display thumbnail images. The user should be able to enter text into the search bar and see a list or grid of images whose tags match the search string. The search string can be a single word (such as “porcupine”) or comma-separated words (such as “forest, bird”). As the user changes the text in the search bar, update the list or grid of images.
 Fetch the list of images using this API from Flickr:
 https://api.flickr.com/services/feeds/photos_public.gne?format=json&nojsoncallback=1&tags=porcupine
 
 Criteria:
 The search results should be updated after each keystroke or change to the search string.
 Each item in the search results must display the image (or thumbnail).
 When a user taps on an image, show a detail view containing:
 • The image
 • The title
 • The width and height of the image
 • One or more other pieces of information from the JSON response
 The user interface must remain responsive to user interaction at all times.
 The user interface should be attractive and follow Apple’s HIG.
 
 Extra Credits:
 Support landscape orientation
 • Dynamic text support
 • VoiceOver support
 • Add unit or UI tests
 • Add a button in the detail view to share the image and metadata
 • Animate the image transition from the list or grid view to the detail view
 */


import Foundation


struct FlickrResponse: Decodable{
    let title: String
    let link: String
    let description: String
    let modified: String
    let generator: String
    let items: [Photo]
}


struct Photo: Decodable, Identifiable{
    let title: String //
    let link: String //
    let media: Media //
    let date_taken: String
    let description: String
    let published: String
    let author: String //
    let author_id: String
    let tags: String
    
    var id: String { link }
}

struct Media: Decodable{
    let m: String
}
