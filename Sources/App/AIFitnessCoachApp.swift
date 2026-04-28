import SwiftUI
import RevenueCat

@main
struct AIFitnessCoachApp: App {
    init() {
        Purchases.logLevel = .error
        Purchases.configure(withAPIKey: "appl_placeholder_revenuecat_key")
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
        }
    }
}
