//
//  Place.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import Foundation
import FoundationModels

@Generable
struct Place: Identifiable {
    let id: UUID = UUID()
    
    @Guide(description: "Place name")
    let name: String
    @Guide(description: "Place address")
    let address: String
    @Guide(description: "Place latitude location coordinate")
    let latitude: Double
    @Guide(description: "Place longitude location coordinate")
    let longitude: Double
}
