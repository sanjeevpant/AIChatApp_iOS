//
//  AIChatAppApp.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import SwiftUI
import FoundationModels

//@main
//struct AIChatAppApp: App {
//    @State private var chatEngine: ChatEngine
//
//    init() {
//
//        let movieTool = MovieTool(httpClient: HTTPClient())
//
//                let session = LanguageModelSession(tools: [movieTool]) {
//                    """
//                    You are a helpful general-purpose assistant.
//
//                    TOOL USAGE:
//                    - Use 'searchMoviesByTitle' only when user asks about movies, films or TV shows.
//                    - Answer general question without using this tool.
//                    """
//                }
//
//                _chatEngine = State(initialValue: ChatEngine(session: session))
//    }
//
//    var body: some Scene {
//        WindowGroup {
//            ChatScreen()
//                .environment(chatEngine)
//        }
//    }
//}


@main
struct AIChatAppApp: App {
    @State private var chatEngine: ChatEngine
    
    init() {
        let movieStore = MovieResultsStore()
        let movieTool = MovieTool(httpClient: HTTPClient(), store: movieStore)
        let locationManager = LocationManager()
        let placeStore = PlaceResultsStore()
        let placeTool = PlaceTool(locationManager: locationManager, store: placeStore)
        
        _chatEngine = State(initialValue: ChatEngine(
            classifier: IntentClassifier(),
            movieStore: movieStore,
            placeStore: placeStore,
            makeGeneralSession: {
                LanguageModelSession {
                    """
                    You are a helpful general-purpose assistant.
                    """
                }
            },
            makeMovieSession: {
                LanguageModelSession(tools: [movieTool]) {
                    """
                    You are a movie search assistant.
                    Call `searchMoviesByTitle` once for the user's requested movie, then write a brief 1-2 sentence summary of the results.
                    """
                }
            },
            makePlaceSession: {
                LanguageModelSession(tools: [placeTool]) {
                    """
                    You help user find point of interests.
                    Use this place to search for real world points of interest such as restaurants, gyms, cafes, park, museums, landmarks, stores, hotels and other physical devices.
                    """
                }
            }
        ))
    }
    
    var body: some Scene {
        WindowGroup {
            ChatScreen()
                .environment(chatEngine)
        }
    }
}
