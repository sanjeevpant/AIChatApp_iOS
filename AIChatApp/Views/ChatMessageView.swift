//
//  ChatMessageView.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import SwiftUI

struct ChatMessageView: View {
    let message: ChatMessage
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(message.text)
                .padding(12)
                .background {
                    message.role == .user ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1)
                }
                .cornerRadius(12)
            
            if let movies = message.movies {
                ForEach(movies){ movie in
                    MovieView(movie: movie)
                }
            }
            
            if let places = message.places {
                PlacesView(places: places)
            }
        }
        .preferredColorScheme(.light)
    }
}
