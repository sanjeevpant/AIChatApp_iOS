//
//  PlaceResponse.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import FoundationModels

@Generable
struct PlaceResponse {
    @Guide(description: "A brief 1-2 sentence summary of the movies found.")
    let text: String
    
    @Guide(description: "List of places")
    let places: [Place]
}
