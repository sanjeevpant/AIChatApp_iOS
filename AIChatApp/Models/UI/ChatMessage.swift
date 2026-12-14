//
//  ChatMessage.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//
import Foundation

struct ChatMessage: Identifiable {
    
    enum Role {
        case user
        case assistant // LLM
    }
    
    let id: UUID = UUID()
    let role: Role
    var text: String
    var movies: [Movie]?
    var places: [Place]?
}
