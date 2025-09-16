//
//  WPFeeds.swift
//  WPFeed
//

import SwiftUI
import Foundation

// MARK: - 1) Models (WordPress JSON with _embed)
struct WPPost: Identifiable, Decodable {
    let id: Int
    let date: String
    let link: String
    let title: Rendered
    let excerpt: Rendered
    let embedded: Embedded?

    enum CodingKeys: String, CodingKey {
        case id, date, link, title, excerpt
        case embedded = "_embedded"
    }

    struct Rendered: Decodable { let rendered: String }

    struct Embedded: Decodable {
        let featuredMedia: [Media]?
        enum CodingKeys: String, CodingKey { case featuredMedia = "wp:featuredmedia" }
    }

    struct Media: Decodable {
        let sourceURL: String?
        enum CodingKeys: String, CodingKey { case sourceURL = "source_url" }
    }
}

// MARK: - 2) ViewModel
@MainActor
final class PostsVM: ObservableObject {
    @Published var posts: [WPPost] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            posts = try await WPAPI.latestPosts()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - 3) Views
struct WPPostsView: View {
    @StateObject private var vm = PostsVM()

    var body: some View {
        navigationWrapper
            .task { await vm.load() }
    }

    @ViewBuilder
    private var navigationWrapper: some View {
        if #available(iOS 16.0, *) {
            NavigationStack { contentView }
                .navigationTitle("WP.org · Últimos 3")
        } else {
            NavigationView {
                contentView
                    .navigationTitle("WP.org · Últimos 3")
            }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        if vm.isLoading {
            ProgressView("Cargando…")
        } else if let err = vm.errorMessage {
            Text("Error: \(err)").foregroundStyle(.red)
        } else if vm.posts.isEmpty {
            Text("No hay posts.").foregroundStyle(.secondary)
        } else {
            ScrollView {
                LazyVStack(spacing: 16) {
                    // Encabezado fijo
                    Text("NOTICIAS")
                        .font(.system(size: 22, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 10)
                        .foregroundColor(.black)

                    ForEach(vm.posts) { p in
                        PostRow(post: p)
                            .padding(.horizontal, 16)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 12)
            }
            .background(Color.yellow) // Fondo global
            .ifAvailable(iOS16: { $0.scrollContentBackground(.hidden) })
            .refreshable { await vm.load() }
        }
    }
}

struct PostRow: View {
    let post: WPPost

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let urlStr = post.embedded?.featuredMedia?.first?.sourceURL,
               let url = URL(string: urlStr) {
                AsyncImage(url: url) { img in
                    img.resizable().scaledToFit()
                } placeholder: {
                    Rectangle().fill(Color.gray.opacity(0.2))
                }
                .frame(maxHeight: 200)
                .cornerRadius(8)
            }

            Text(stripHTML(post.title.rendered))
                .font(.headline)
                .foregroundColor(.white)

            Text(stripHTML(post.excerpt.rendered))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .foregroundColor(.white)

            if let url = URL(string: post.link) {
                Link("Abrir en el sitio →", destination: url)
                    .font(.footnote)
            }
        }
        .padding()
        .background(Color.black) // Fondo de la tarjeta
        .cornerRadius(16)
        .shadow(radius: 3)
    }
}

// MARK: - Helpers
private func stripHTML(_ s: String) -> String {
    s.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
     .replacingOccurrences(of: "&nbsp;", with: " ")
}

extension View {
    func ifAvailable<T: View>(iOS16: (Self) -> T) -> some View {
        if #available(iOS 16.0, *) { return AnyView(iOS16(self)) }
        return AnyView(self)
    }
}

#Preview {
    WPPostsView()
}

