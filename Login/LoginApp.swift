//
//  LoginApp.swift
//  Login
//
//  Created by Daniela Sanchez Avila on 02/10/25.
//

import SwiftUI
import CoreData

@main
struct LoginApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
