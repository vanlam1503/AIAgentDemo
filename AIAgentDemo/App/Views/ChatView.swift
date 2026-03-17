//
//  ChatView.swift
//  AIAgentDemo
//
//  TCA-based Chat View
//  Created on March 17, 2026.
//

import SwiftUI
import ComposableArchitecture

struct ChatView: View {
    @Bindable var store: StoreOf<ChatFeature>
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(store.messages) { message in
                            MessageRow(message: message)
                                .id(message.id)
                                .contextMenu {
                                    Button {
                                        store.send(.copyMessageTapped(message))
                                        #if os(iOS)
                                        UIPasteboard.general.string = message.content
                                        #elseif os(macOS)
                                        NSPasteboard.general.clearContents()
                                        NSPasteboard.general.setString(message.content, forType: .string)
                                        #endif
                                    } label: {
                                        Label("Copy", systemImage: "doc.on.doc")
                                    }
                                }
                        }
                    }
                    .padding()
                }
                .onChange(of: store.messages.count) { oldCount, newCount in
                    if let lastMessage = store.messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            if let error = store.errorMessage {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Button("Dismiss") {
                        store.send(.inputTextChanged(""))
                    }
                    .font(.caption)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color.orange.opacity(0.1))
            }
            
            Divider()
            
            HStack(spacing: 12) {
                TextField(
                    "Type a message...",
                    text: $store.inputText.sending(\.inputTextChanged),
                    axis: .vertical
                )
                .textFieldStyle(.plain)
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(20)
                .lineLimit(1...5)
                .disabled(store.isLoading)
                .onSubmit {
                    store.send(.sendButtonTapped)
                }
                
                Button {
                    store.send(.sendButtonTapped)
                } label: {
                    Image(systemName: store.isLoading ? "stop.circle.fill" : "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundColor(store.canSendMessage ? .blue : .gray)
                }
                .disabled(!store.canSendMessage)
            }
            .padding()
        }
        .onAppear {
            store.send(.loadConfiguration)
        }
    }
}

#Preview {
    ChatView(
        store: Store(initialState: ChatFeature.State()) {
            ChatFeature()
        }
    )
}
