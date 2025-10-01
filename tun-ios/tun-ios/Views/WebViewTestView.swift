//
//  WebViewTestView.swift
//  tun-ios
//
//  Created by Assistant on 2025-09-19.
//

import SwiftUI
import WebKit

struct WebViewTestView: View {
    @StateObject private var viewModel = OrderImportViewModel()
    @State private var keyboardHeight: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 0) {
            Text("WebView Test")
                .font(.headline)
                .padding()
            
            WebViewContainer(webView: viewModel.getWebView())
                .edgesIgnoringSafeArea(.all)
                .padding(.bottom, keyboardHeight)
            
            Button("Load Test URL") {
                viewModel.loadURL("https://www.apple.com")
            }
            .padding()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
            if let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                withAnimation(.easeInOut(duration: 0.25)) {
                    keyboardHeight = frame.height
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.easeInOut(duration: 0.25)) {
                keyboardHeight = 0
            }
        }
    }
}

#Preview {
    WebViewTestView()
}