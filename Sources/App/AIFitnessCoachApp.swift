import SwiftUI
import RevenueCat

@main
struct AIFitnessCoachApp: App {
    init() {
        if let key = Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String,
           !key.isEmpty, !key.hasPrefix("REPLACE_WITH") {
            Purchases.logLevel = .error
            Purchases.configure(withAPIKey: key)
        }
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
        }
    }
}
