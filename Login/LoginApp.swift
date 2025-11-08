import SwiftUI
import CoreData

@main
struct LoginApp: App {
    let persistenceController = PersistenceController.shared
    @AppStorage("usuarioActivo") var usuarioActivo: String = ""
    
    var body: some Scene {
        WindowGroup {
            if usuarioActivo.isEmpty {
                LoginView()
            } else {
                ContentView()
            }
        }
        .environment(\.managedObjectContext, persistenceController.container.viewContext)
    }
}

