//
//  MovieTool.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import Foundation
import FoundationModels
//
//struct MovieTool: Tool {
//    
//    let httpClient: HTTPClient
//    let name: String = "searchMoviesByTitle"
//    let description: String = "Fetches information specifically for movies, films, cinemas titles."
//    
//    func getMovieUrl(_ title: String) -> String {
//        let template = "https://omdbapi.com/?s=%@&y=1991&apikey=d3284d7e"
//        let url = String(format: template, title)
//        return url
//    }
//    
//    @Generable
//    struct Arguments {
//        @Guide(description: "The title of the movie")
//        let title: String
//    }
//    
//    func call(arguments: Arguments) async throws -> [Movie] {
//        let searchResponse: MovieSearchResponse = try await httpClient.fetchData(urlString: getMovieUrl(arguments.title))
//        let movies = searchResponse.search.map({ Movie(title: $0.title, year: $0.year, imdbID: $0.imdbID, type: $0.type, poster: $0.poster)})
//        return movies
//    }
//    
//}
//

enum APIKeyProvider {
    // Obfuscation example only: prevents casual plain-text searches in the binary,
    // not a substitute for a backend proxy.
    private static let obfuscatedKey: [UInt8] = [0x54, 0x03, 0x02, 0x08, 0x04, 0x54, 0x07, 0x45]
    private static let mask: UInt8 = 0x30

    static var omdbKey: String {
        String(bytes: obfuscatedKey.map { $0 ^ mask }, encoding: .utf8) ?? ""
    }
}

@MainActor
final class MovieResultsStore {
    var movies: [Movie] = []
}

struct MovieTool: Tool {
    let httpClient: HTTPClient
    let store: MovieResultsStore
    let name: String = "searchMoviesByTitle"
    let description: String = "Fetches information specifically for movies, films, cinema titles."
    
    func getMovieUrl(_ title: String) -> String {
        var components = URLComponents(string: "https://omdbapi.com")
        components?.queryItems = [
            URLQueryItem(name: "s", value: title),
            URLQueryItem(name: "apikey", value: APIKeyProvider.omdbKey)
        ]
        return components?.url?.absoluteString ?? "https://omdbapi.com"
    }
    
    @Generable
    struct Arguments {
        @Guide(description: "The title of the movie (minimum 3 characters)")
        let title: String
    }
    
    func call(arguments: Arguments) async throws -> String {
        let searchResponse: MovieSearchResponse = try await httpClient.fetchData(
            urlString: getMovieUrl(arguments.title)
        )
        
        let movies = searchResponse.search.map {
            Movie(
                title: $0.title,
                year: $0.year,
                imdbID: $0.imdbID,
                type: $0.type,
                poster: $0.poster
            )
        }
        
        // Deliver full Movie models (with poster URLs) directly to ChatEngine
        await MainActor.run {
            store.movies = movies
        }
        
        // Return only compact text to the LLM so it doesn't loop on long URLs
        let summary = movies.prefix(5)
            .map { "\($0.title) (\($0.year))" }
            .joined(separator: ", ")
        
        return summary.isEmpty ? "No movies found." : "Found movies: \(summary)"
    }
}
