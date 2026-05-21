//
//  MusicPlayer0_0_1App.swift
//  MusicPlayer0.0.1
//
//  Created by Jose Daniel Espinoza Gomez on 21/05/26.
//

import SwiftUI
import CoreData

@main
struct MusicPlayerApp: App {
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            LoginView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
