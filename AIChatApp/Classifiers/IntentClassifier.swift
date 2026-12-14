//
//  IntentClassifier.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import Foundation
import FoundationModels

struct IntentClassifier {
    
    func classify(_ prompt: String) async throws -> Intent {
        //        let session = LanguageModelSession {
        //            """
        //               Classify the user's request into exactly one category.
        //
        //               general:
        //               Anything that is not specifically a movie search.
        //
        //               movies:
        //               Request to search for movies, films or showtimes.
        //
        //               Examples:
        //                    "What is the population of india?" -> general
        //                    "Where is india in asia?" -> general
        //                    "Find batman moveis" -> movies
        //            """
        //        }
        //        let response = try await session.respond(to: prompt, generating: Intent.self)
        //        return response.content
        
        // Create a fresh, lightweight session for classification so chat history doesn't pollute it
        let session = LanguageModelSession {
                """
                You are a strict intent router. Classify the user's message into either `movies` or `general` or `places`.
                
                Rules:
                - Choose `movies` ONLY when the user wants to search for, find, look up, or list specific movie titles, release years, or posters from a movie database.
                - Choose `places` Only when the user wants to search for real world points of interest such as restaurants, gyms, cafes, park, museums, landmarks, stores, hotels and other physical devices.
                - Choose `general` for everything else, including general knowledge, coding, greetings, and open-ended movie trivia (such as asking who directed a film or what a movie is about) unless they ask to search/find titles.
                
                Examples:
                "What is the population of India?" -> general
                "Who directed Inception?" -> general
                "Explain the ending of Interstellar" -> general
                "Find gyms around my location" -> places
                "Find cafes around my location" -> places
                "Find park around my location" -> places
                "Find museums around my location" -> places
                "Find landmarks around my location" -> places
                "Find Batman movies" -> movies
                "Search for Terminator 2" -> movies
                "Show me movies from 1991" -> movies
                "Look up Avatar" -> movies
                """
        }
        
        // Use greedy sampling so classification is fast and deterministic
        let options = GenerationOptions(samplingMode: .greedy)
        
        let response = try await session.respond(
            to: prompt,
            generating: IntentResult.self,
            options: options
        )
        
        return response.content.intent
        
    }
    
}
