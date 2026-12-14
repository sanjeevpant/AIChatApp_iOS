//
//  ChatScreen.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import SwiftUI

struct ChatScreen: View {
    @Environment(ChatEngine.self) private var chatEngine
    @FocusState private var isPromptFocused: Bool
    @State private var prompt: String = ""
    
    
    var body: some View {
        VStack {
            ScrollViewReader { proxy in
                List {
                    ForEach(chatEngine.chatMessages) { chatMessage in
                        ChatMessageView(message: chatMessage)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                    
                    Color.clear
                        .frame(height: 1)
                        .id("BottomID")
                        .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
                // 1. Smooth animation when a new message bubble is added
                .onChange(of: chatEngine.chatMessages.count) {
                    withAnimation(.easeOut(duration: 0.25)) {
                        proxy.scrollTo("BottomID", anchor: .bottom)
                    }
                }
                // 2. Instant, non-animated pinning while tokens stream in
                .onChange(of: chatEngine.chatMessages.last?.text) {
                    proxy.scrollTo("BottomID", anchor: .bottom)
                }
            }
            
            Divider()
            
            HStack(spacing: 12) {
                TextField("Ask anything...", text: $prompt, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(1...5)
                    .focused($isPromptFocused)
                
                Button {
                    isPromptFocused = false
                    Task {
                        await sendPrompt()
                    }
                } label: {
                    Image(systemName: "arrow.up")
                        .fontWeight(.bold)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.circle)
                .disabled(prompt.isEmpty)
            }
            
            
        }
        .padding()
        .preferredColorScheme(.light)
    }
    
    private func sendPrompt() async {
        let question = self.prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else {
            return
        }
        prompt = ""
        
        do {
            try await chatEngine.sendPrompt(question)
        } catch {
            debugPrint("Error recevied \(error.localizedDescription)")
        }
    }
}

