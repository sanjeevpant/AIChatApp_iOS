//
//  ChatResponse.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import Foundation
import FoundationModels

@Generable
struct ChatResponse {

    @Guide(description: "The assistant's response to the user")
    let text: String
    
    @Guide(description: "The movies list searched")
    let movies: [Movie]?
}
