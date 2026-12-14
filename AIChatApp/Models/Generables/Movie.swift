//
//  Movie.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import FoundationModels
import Foundation

@Generable
struct Movie: Identifiable {
    let id: UUID = UUID()
    @Guide(description: "Movie title")
    let title: String
    @Guide(description: "Movie released year")
    let year: String
    @Guide(description: "Movie imdbID")
    let imdbID: String
    @Guide(description: "Movie type")
    let type: String
    @Guide(description: "Movie description")
    let poster: String?
}
