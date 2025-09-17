//
//  WPAPI.swift
//  WPFeed
//

import Foundation

enum WPAPI {
    // URL base (Local usa router con dominio .local)
    static let baseURL = "http://nupoliteia.local"

    // MARK: - Libros
    static var booksURL: URL {
        URL(string: "\(baseURL)/wp-json/politeia/v1/books")!
    }

    static func fetchBooks() async throws -> [PoliteiaBook] {
        let (data, resp) = try await URLSession.shared.data(from: booksURL)

        guard let http = resp as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        // 🔹 DEBUG: imprime la respuesta cruda en consola
        if let raw = String(data: data, encoding: .utf8) {
            print("📚 JSON recibido desde \(booksURL): \(raw)")
        }

        return try JSONDecoder().decode([PoliteiaBook].self, from: data)
    }

    static func addBook(title: String, author: String, year: Int) async throws {
        guard let url = URL(string: "\(baseURL)/wp-json/politeia/v1/books") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "title": title,
            "author": author,
            "year": year
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            let err = String(data: data, encoding: .utf8) ?? "Error desconocido"
            throw URLError(.badServerResponse, userInfo: ["response": err])
        }
    }

    // MARK: - Noticias
    static let postsURL = URL(string: "https://wordpress.org/news/wp-json/wp/v2/posts?_embed&per_page=10")!

    static func latestPosts() async throws -> [WPPost] {
        let (data, resp) = try await URLSession.shared.data(from: postsURL)
        guard let http = resp as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode([WPPost].self, from: data)
    }
}

