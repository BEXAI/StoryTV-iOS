//
//  StoryTVApp.swift
//  StoryTV
//
//  Modified by StoryTV.ai iOS Setup for WebView integration
//

import SwiftUI

@main
struct StoryTVApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            WebViewControllerRepresentable()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

// SwiftUI Wrapper for UIKit WebViewController
struct WebViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        let webViewController = WebViewController()
        let navigationController = UINavigationController(rootViewController: webViewController)
        return navigationController
    }
    
    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        // No updates needed for static web content
    }
}
