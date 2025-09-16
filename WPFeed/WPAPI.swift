//
//  WPAPI.swift
//  WPFeed
//

import Foundation

enum WPAPI {
    // Endpoint de noticias
    static let postsURL = URL(string: "https://wordpress.org/news/wp-json/wp/v2/posts?_embed&per_page=10")!

    static func latestPosts() async throws -> [WPPost] {
        let (data, resp) = try await URLSession.shared.data(from: postsURL)
        guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode([WPPost].self, from: data)
    }

    // Endpoint de libros
    static let booksURL = URL(string: "http://nupoliteia.local/wp-json/politeia/v1/books")!

    static func fetchBooks() async throws -> [PoliteiaBook] {
        let (data, resp) = try await URLSession.shared.data(from: booksURL)
        guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode([PoliteiaBook].self, from: data)
    }
}

