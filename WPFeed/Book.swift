//
//  Book.swift
//  WPFeed
//

import Foundation

struct PoliteiaBook: Identifiable, Decodable {
    let id: Int
    let title: String
    let author: String
    let year: Int
}

