//
//  HTTPClient.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//
import Foundation

class HTTPClient {
    
    func fetchData<T: Decodable>(urlString: String) async throws -> T {
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        do {
            let (data,response) = try await URLSession.shared.data(for: URLRequest(url: url))
            guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            let decodedData = try JSONDecoder().decode(T.self, from: data)
            return decodedData
        }
        catch {
            throw error
        }
    }
}
