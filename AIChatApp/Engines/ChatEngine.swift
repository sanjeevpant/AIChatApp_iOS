//
//  ChatEngine.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import Foundation
import Observation
import FoundationModels

@Observable
class ChatEngine {
    
    
    // -->>>> Uncomment this to use for tool implementation <<<<------- //
    //    private let session: LanguageModelSession
    //    private(set) var chatMessages: [ChatMessage]
    //
    //    init(session: LanguageModelSession, chatMessage: [ChatMessage] = []) {
    //        self.session = session
    //        self.chatMessages = chatMessage
    //    }
    //
    //    func sendPrompt(_ prompt: String) async throws {
    //
    //        chatMessages.append(ChatMessage(role: .user, text: prompt))
    //
    //        let assistantMessage = ChatMessage(role: .assistant, text: "")
    //        chatMessages.append(assistantMessage)
    //
    //        let stream = session.streamResponse(to: prompt, generating: ChatResponse.self)
    //
    //        for try await partialStream in stream {
    //
    //            guard let index = chatMessages.firstIndex(where: { message in
    //                message.id == assistantMessage.id
    //            }) else {
    //                continue
    //            }
    //            chatMessages[index].text = partialStream.content.text ?? ""
    //            chatMessages[index].movies = partialStream.content.movies ?? []
    //        }
    //
    //    }
    
    
    // -->>>> Tool Classification <<<<------- //
    private let classifier: IntentClassifier
    private let movieStore: MovieResultsStore
    private let placeStore: PlaceResultsStore
    private(set) var chatMessages: [ChatMessage] = []
    private let makeGeneralSession: () -> LanguageModelSession
    private let makeMovieSession: () -> LanguageModelSession
    private let makePlaceSession: () -> LanguageModelSession
    private var generalSession: LanguageModelSession
    private var movieSession: LanguageModelSession
    private var placeSession: LanguageModelSession
    
    init(
        classifier: IntentClassifier,
        movieStore: MovieResultsStore,
        placeStore: PlaceResultsStore,
        chatMessages: [ChatMessage] = [],
        makeGeneralSession: @escaping () -> LanguageModelSession,
        makeMovieSession: @escaping () -> LanguageModelSession,
        makePlaceSession: @escaping () -> LanguageModelSession,
    ) {
        self.classifier = classifier
        self.movieStore = movieStore
        self.placeStore = placeStore
        self.chatMessages = chatMessages
        self.generalSession = makeGeneralSession()
        self.movieSession = makeMovieSession()
        self.placeSession = makePlaceSession()
        
        self.makeGeneralSession = makeGeneralSession
        self.makeMovieSession = makeMovieSession
        self.makePlaceSession = makePlaceSession
    }
    
    func sendPrompt(_ prompt: String) async throws {
        
        chatMessages.append(ChatMessage(role: .user, text: prompt))
        
        let assistantMessage = ChatMessage(role: .assistant, text: "")
        chatMessages.append(assistantMessage)
        
        let intent = try await classifier.classify(prompt)
        debugPrint("The intent is \(intent.rawValue)")
        
        switch intent {
        case .general:
            try await sendGeneral(prompt, assistantMessageID: assistantMessage.id)
        case .movies:
            try await sendMovie(prompt, assistantMessageID: assistantMessage.id)
        case .places:
            try await sendPlace(prompt, assistantMessageID: assistantMessage.id)
        }
    }
    
    func sendGeneral(_ prompt: String, assistantMessageID: UUID) async throws {
        do {
            try await generateGeneralResponse(prompt, assistantMessageId: assistantMessageID)
        } catch LanguageModelError.contextSizeExceeded {
            generalSession = makeGeneralSession()
            try await generateGeneralResponse(prompt, assistantMessageId: assistantMessageID)
        }
    }
    
    func sendMovie(_ prompt: String, assistantMessageID: UUID) async throws {
        do {
            try await generateMovieResponse(prompt, assistantMessageId: assistantMessageID)
        } catch LanguageModelError.contextSizeExceeded {
            movieSession = makeMovieSession()
            try await generateMovieResponse(prompt, assistantMessageId: assistantMessageID)
        }
    }
    
    func sendPlace(_ prompt: String, assistantMessageID: UUID) async throws {
        do {
            try await generatePlaceResponse(prompt, assistantMessageId: assistantMessageID)
        } catch LanguageModelError.contextSizeExceeded {
            movieSession = makeMovieSession()
            try await generatePlaceResponse(prompt, assistantMessageId: assistantMessageID)
        }
    }
    
    private func generateGeneralResponse(_ prompt: String, assistantMessageId: UUID) async throws {
        let stream = self.generalSession.streamResponse(to: prompt, generating: GeneralResponse.self)
        
        for try await partialResponse in stream {
            guard let index = chatMessages.firstIndex(where: { $0.id == assistantMessageId }) else { continue }
            chatMessages[index].text = partialResponse.content.text ?? ""
        }
    }
    
    private func generateMovieResponse(_ prompt: String, assistantMessageId: UUID) async throws {
        await MainActor.run {
            movieStore.movies = []
        }
        
        let stream = self.movieSession.streamResponse(to: prompt, generating: MovieResponse.self)
        
        for try await partialResponse in stream {
            guard let index = chatMessages.firstIndex(where: { $0.id == assistantMessageId }) else { continue }
            chatMessages[index].text = partialResponse.content.text ?? ""
            chatMessages[index].movies = movieStore.movies
        }
    }
    
    private func generatePlaceResponse(_ prompt: String, assistantMessageId: UUID) async throws {
        await MainActor.run {
            placeStore.places = []
        }
        let stream = self.placeSession.streamResponse(to: prompt, generating: PlaceResponse.self)
        
        for try await partialResponse in stream {
            guard let index = chatMessages.firstIndex(where: { $0.id == assistantMessageId }) else { continue }
            chatMessages[index].text = partialResponse.content.text ?? ""
            chatMessages[index].places = placeStore.places
        }
    }
}
