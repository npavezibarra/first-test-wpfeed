//
//  AddBookView.swift
//  WPFeed
//

import SwiftUI

struct AddBookView: View {
    @State private var title: String = ""
    @State private var author: String = ""
    @State private var year: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Añadir Nuevo Libro")) {
                    TextField("Título", text: $title)
                    TextField("Autor", text: $author)
                    TextField("Año", text: $year)
                        .keyboardType(.numberPad)
                }

                Button("Guardar") {
                    Task {
                        if let yearInt = Int(year) {
                            do {
                                try await WPAPI.addBook(title: title, author: author, year: yearInt)
                                print("Libro enviado correctamente ✅")
                            } catch {
                                print("Error al enviar libro: \(error.localizedDescription)")
                            }
                        } else {
                            print("El año no es válido ❌")
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .navigationTitle("Agregar Libro")
        }
    }
}

#Preview {
    AddBookView()
}
