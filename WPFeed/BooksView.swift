//
//  BooksView.swift
//  WPFeed
//

import SwiftUI

// MARK: - ViewModel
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
            let result = try await WPAPI.fetchBooks()
            print("✅ Libros recibidos: \(result)")
            books = result
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Error al cargar libros: \(error)")
        }
    }
}

// MARK: - View
struct BooksView: View {
    @StateObject private var vm = BooksVM()
    @State private var showingAddBook = false

    var body: some View {
        Group {
            if #available(iOS 16.0, *) {
                NavigationStack {
                    contentView
                        .navigationTitle("Libros")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button {
                                    showingAddBook = true
                                } label: {
                                    Label("Añadir", systemImage: "plus")
                                }
                            }
                        }
                }
                .sheet(isPresented: $showingAddBook, onDismiss: {
                    Task { await vm.load() }
                }) {
                    NavigationStack {
                        AddBookView()
                    }
                }
            } else {
                NavigationView {
                    contentView
                        .navigationTitle("Libros")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button {
                                    showingAddBook = true
                                } label: {
                                    Label("Añadir", systemImage: "plus")
                                }
                            }
                        }
                }
                .sheet(isPresented: $showingAddBook, onDismiss: {
                    Task { await vm.load() }
                }) {
                    NavigationView {
                        AddBookView()
                    }
                }
            }
        }
        .task {
            await vm.load()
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
                VStack(alignment: .leading, spacing: 4) {
                    Text(book.title).font(.headline)
                    Text(book.author).font(.subheadline)
                    Text("\(book.year)").font(.footnote).foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
    }
}

#Preview {
    BooksView()
}

