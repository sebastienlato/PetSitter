//
//  PetSitterApp.swift
//  PetSitter
//
//  Created by Sebastien Lato on 2026-12-11.
//

import SwiftUI
import UIKit

@main
struct PetSitterApp: App {
    @State private var store = PetStore()

    init() {
        StorageLocation.cleanExports()

        // Rounded, warm navigation titles everywhere.
        let ink = UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: 0xF8EFE7) : UIColor(hex: 0x2A1C13) }
        let appearance = UINavigationBar.appearance()
        if let large = UIFont.systemFont(ofSize: 34, weight: .bold).fontDescriptor.withDesign(.rounded) {
            appearance.largeTitleTextAttributes = [.font: UIFont(descriptor: large, size: 34), .foregroundColor: ink]
        }
        if let inline = UIFont.systemFont(ofSize: 17, weight: .semibold).fontDescriptor.withDesign(.rounded) {
            appearance.titleTextAttributes = [.font: UIFont(descriptor: inline, size: 17), .foregroundColor: ink]
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}
