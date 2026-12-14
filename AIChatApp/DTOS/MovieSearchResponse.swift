//
//  MovieSearchResponse.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import Foundation

struct MovieSearchResponse: Codable {
    let search: [MovieDTO]
    
    enum CodingKeys: String, CodingKey {
        case search = "Search"
    }
}

struct MovieDTO: Codable {
    let title: String
    let year: String
    let imdbID: String
    let type: String
    let poster: String
    
    enum CodingKeys: String, CodingKey {
        case title = "Title"
        case year = "Year"
        case type = "Type"
        case imdbID
        case poster = "Poster"
    }
}
