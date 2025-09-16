//
//  ContentView.swift
//  WPFeed
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            WPPostsView()
                .tabItem {
                    Label("Noticias", systemImage: "newspaper")
                }

            BooksView()
                .tabItem {
                    Label("Libros", systemImage: "book")
                }
        }
    }
}

#Preview {
    ContentView()
}

