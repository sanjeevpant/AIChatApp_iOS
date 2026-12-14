//
//  Intent.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import Foundation
import FoundationModels

@Generable
enum Intent: String {
    case general = "General"
    case movies = "Movie"
    case places = "Places"
}


@Generable
struct IntentResult {
    @Guide(description: "Set to 'movies' if the user is searching for, asking about, or naming a movie, film, or cinema title. Set to 'general' for all other topics.")
    var intent: Intent
}
