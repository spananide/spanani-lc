import SwiftUI

@main
struct PreviewApp: App {
    @StateObject private var model: StoreModel
    private let initialTab: Int
    private let initialDetail: Int?
    private let initialSubmit: Bool

    init() {
        // "-onboarding <page>" shows the onboarding; without it the screenshots skip it
        UserDefaults.standard.set(UserDefaults.standard.object(forKey: "onboarding") == nil, forKey: "spanani.onboarded")

        let tab = UserDefaults.standard.object(forKey: "tab") != nil ? UserDefaults.standard.integer(forKey: "tab") : 0
        initialTab = tab
        initialDetail = UserDefaults.standard.object(forKey: "detail") != nil ? UserDefaults.standard.integer(forKey: "detail") : nil
        initialSubmit = UserDefaults.standard.bool(forKey: "submit")

        let store = MainActor.assumeIsolated { () -> StoreModel in
            let model = DemoData.makeModel()
            model.isLiveContainer = true
            if UserDefaults.standard.object(forKey: "expires") != nil {
                model.storeExpiresAt = Date().addingTimeInterval(TimeInterval(UserDefaults.standard.integer(forKey: "expires")) * 3600)
            }
            if UserDefaults.standard.bool(forKey: "justInstalled"), let item = model.installed.last {
                model.newInstalls = [item.id]
                if tab != 1 { model.toast = item }
            }
            if let latest = UserDefaults.standard.string(forKey: "storeUpdate") {
                model.storeVersion = "0.13.0"
                model.latestStoreVersion = latest
            }
            return model
        }
        _model = StateObject(wrappedValue: store)
    }

    var body: some Scene {
        WindowGroup {
            SpananiRoot(
                model: model,
                initialTab: initialTab,
                initialDetail: initialDetail,
                initialSubmit: initialSubmit
            )
        }
    }
}
