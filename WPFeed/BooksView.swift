//
//  BooksView.swift
//  WPFeed
//

import SwiftUI

@MainActor
final class BooksVM: ObservableObject {
    @Published var books: [PoliteiaBook] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            books = try await WPAPI.fetchBooks()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct BooksView: View {
    @StateObject private var vm = BooksVM()

    var body: some View {
        navigationWrapper
            .task { await vm.load() }
    }

    @ViewBuilder
    private var navigationWrapper: some View {
        if #available(iOS 16.0, *) {
            NavigationStack { contentView }
                .navigationTitle("Libros")
        } else {
            NavigationView {
                contentView
                    .navigationTitle("Libros")
            }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        if vm.isLoading {
            ProgressView("Cargando…")
        } else if let err = vm.errorMessage {
            Text("Error: \(err)").foregroundStyle(.red)
        } else if vm.books.isEmpty {
            Text("No hay libros.").foregroundStyle(.secondary)
        } else {
            List(vm.books) { book in
                VStack(alignment: .leading) {
                    Text(book.title).font(.headline)
                    Text(book.author).font(.subheadline)
                    Text("\(book.year)").font(.footnote)
                }
                .padding(.vertical, 4)
            }
        }
    }
}

#Preview {
    BooksView()
}

