//
//  WPFeedApp.swift
//  WPFeed
//
//  Created by Nicolás Pavez on 15-09-25.
//

import SwiftUI

@main
struct WPFeedApp: App {
    var body: some Scene {
        WindowGroup {
            WPPostsView()   // <- our WP feed as the root view
        }
    }
}
