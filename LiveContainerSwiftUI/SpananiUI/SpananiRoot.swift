import SwiftUI
import UIKit

public struct SpananiRoot: View {
    @ObservedObject public var model: StoreModel
    @AppStorage("spanani.onboarded") private var onboarded = false
    @State private var selectedTab: Int
    @State private var selectedAppForDetail: StoreItem?
    private let initialDetail: Int?
    private let initialSubmit: Bool

    public init(
        model: StoreModel,
        initialTab: Int = 0,
        initialDetail: Int? = nil,
        initialSubmit: Bool = false
    ) {
        self.model = model
        self.initialDetail = initialDetail
        self.initialSubmit = initialSubmit
        _selectedTab = State(initialValue: initialSubmit ? 0 : initialTab)
        SpananiFont.register()

        if let detail = initialDetail,
           model.apps.indices.contains(detail) {
            _selectedAppForDetail = State(initialValue: model.apps[detail])
        }
    }

    public var body: some View {
        ZStack {
            Color.paper
                .ignoresSafeArea()

            if model.isLiveContainer {
                // LC hosts this as a normal root view (full safe area), so no GeometryReader; .id forces a fresh tab view per selection
                tabContent
                    .id(selectedTab)
            } else {
                GeometryReader { geo in
                    tabContent
                        .padding(.top, missingTopInset(geo.safeAreaInsets.top))
                }
            }

            VStack {
                Spacer()
                SpananiTabBar(selection: $selectedTab)
            }

            GeometryReader { geo in
                VStack {
                    if let toast = model.toast {
                        InstallToastCard(item: toast) {
                            model.dismissToast()
                            selectedTab = 1
                        } onDismiss: { model.dismissToast() }
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
                .padding(.top, 8 + missingTopInset(geo.safeAreaInsets.top))
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: model.toast?.id)
            }
        }
        .environmentObject(model)
        .onAppear {
            if selectedAppForDetail == nil,
               let detail = initialDetail,
               model.apps.indices.contains(detail) {
                selectedAppForDetail = model.apps[detail]
            }
            openPendingApp()
        }
        .task {
            await model.checkStoreUpdate()
        }
        .onChange(of: model.openAppID) { openPendingApp() }
        .onChange(of: model.apps.count) { openPendingApp() }
        .onChange(of: onboarded) { openPendingApp() }
        .fullScreenCover(isPresented: Binding(get: { !onboarded }, set: { if !$0 { onboarded = true } })) {
            OnboardingView { onboarded = true }
                .environmentObject(model)
        }
        .sheet(item: $selectedAppForDetail) { app in
            AppDetailView(app: app)
                .environmentObject(model)
                .presentationDragIndicator(.visible)
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { model.lastError != nil },
                set: { if !$0 { model.lastError = nil } }
            )
        ) {
            Button("OK") {
                model.lastError = nil
            }
        } message: {
            if let error = model.lastError {
                Text(error)
            }
        }
    }

    // Opens the app from a sidestore://app link once it is loaded and the onboarding is done.
    private func openPendingApp() {
        guard onboarded, let id = model.openAppID,
              let app = model.apps.first(where: { $0.id == id }) else { return }
        model.openAppID = nil
        selectedTab = 0
        selectedAppForDetail = app
    }

    // On the device the overlay can arrive without the top safe area (content under the Dynamic Island): add only what is missing.
    private func missingTopInset(_ safeTop: CGFloat) -> CGFloat {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let statusBar = scene?.statusBarManager?.statusBarFrame.height ?? 0
        return max(0, statusBar - safeTop)
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case 0:
            DiscoverView(
                selectedApp: $selectedAppForDetail,
                initialSubmit: initialSubmit,
                onNavigateToTab: { tabIndex in
                    selectedTab = tabIndex
                }
            )
        case 1:
            MyAppsView(
                selectedApp: $selectedAppForDetail,
                onNavigateToTab: { tabIndex in
                    selectedTab = tabIndex
                }
            )
        case 2:
            SourcesView()
        case 3:
            SettingsView()
        default:
            DiscoverView(
                selectedApp: $selectedAppForDetail,
                initialSubmit: initialSubmit,
                onNavigateToTab: { tabIndex in
                    selectedTab = tabIndex
                }
            )
        }
    }
}

private struct InstallToastCard: View {
    let item: InstalledItem
    let onView: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            SpAppIconView(
                tint: item.tint,
                symbol: item.symbol,
                iconURL: item.iconURL,
                image: item.iconImage,
                size: 44
            )

            VStack(alignment: .leading, spacing: 2) {
                Text("\(item.name) is ready")
                    .font(.brand(16, .semibold))
                    .foregroundColor(.ink)
                    .lineLimit(1)

                Text("Installed on your iPhone")
                    .font(.system(size: 13))
                    .foregroundColor(.inkSoft)
            }

            Spacer(minLength: 8)

            SwiftUI.Button(action: onView) {
                Text("View")
                    .font(.brand(15, .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 34)
                    .background(Color.brand)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.black.opacity(0.35))
                    .offset(x: 4, y: 4)

                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.paperRaised)
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.paperSunk, lineWidth: 1.5)
        )
        .contentShape(Rectangle())
        .onTapGesture(perform: onDismiss)
    }
}
