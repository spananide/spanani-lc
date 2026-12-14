import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var model: StoreModel
    let onFinish: () -> Void

    @State private var page: Int

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
        let initial = min(max(UserDefaults.standard.integer(forKey: "onboarding"), 0), 2)
        _page = State(initialValue: initial)
    }

    private var starterApps: [StoreItem] {
        let pool = model.featured + model.apps.filter { !$0.isFeatured }
        // apps the user doesn't have yet first
        let notInstalled = pool.filter { model.state(for: $0) == .idle }
        return Array((notInstalled + pool.filter { model.state(for: $0) != .idle }).prefix(3))
    }

    var body: some View {
        ZStack {
            Color.paper
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()

                    SwiftUI.Button {
                        Haptics.selection()
                        onFinish()
                    } label: {
                        Text("Skip")
                            .font(.brand(15, .semibold))
                            .foregroundColor(.inkSoft)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 4)
                    }
                    .buttonStyle(.plain)
                    .opacity(page == 2 ? 0 : 1)
                    .disabled(page == 2)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                TabView(selection: $page) {
                    welcomePage
                        .tag(0)

                    sevenDaysPage
                        .tag(1)

                    starterPicksPage
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                VStack(spacing: 18) {
                    HStack(spacing: 6) {
                        ForEach(0..<3, id: \.self) { index in
                            Capsule()
                                .fill(index == page ? Color.brand : Color.paperSunk)
                                .frame(width: index == page ? 20 : 6, height: 6)
                                .animation(.spring(response: 0.3), value: page)
                        }
                    }

                    SwiftUI.Button {
                        if page < 2 {
                            Haptics.selection()
                            withAnimation {
                                page += 1
                            }
                        } else {
                            Haptics.notify(.success)
                            onFinish()
                        }
                    } label: {
                        Text(page < 2 ? "Next" : "Start")
                            .font(.brand(17, .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.brand)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                }
            }
        }
    }

    // MARK: - Pages

    private var welcomePage: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack {
                Mark3DTile(size: 160)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 260)

            Text("Welcome to spanani Store")
                .font(.brand(34, .extrabold))
                .foregroundColor(.ink)

            Text("Apps that aren't in the App Store, installed straight to your iPhone. Pick an app, tap Get, done.")
                .font(.system(size: 17))
                .foregroundColor(.inkSoft)
                .lineSpacing(3)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
    }

    private var sevenDaysPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack {
                expiryStickerCard
            }
            .frame(maxWidth: .infinity)
            .frame(height: 260)

            Text(model.isLiveContainer ? "Renew once a week" : "Apps run for 7 days")
                .font(.brand(34, .extrabold))
                .foregroundColor(.ink)

            Text(model.isLiveContainer
                 ? "Your free Apple ID keeps spanani Store running for 7 days. Before it ends, connect your iPhone and run spanani Installer on your PC again. Your apps and data stay."
                 : "A free Apple ID signs apps for 7 days. Refresh them in My Apps before the countdown ends and they keep working.")
                .font(.system(size: 17))
                .foregroundColor(.inkSoft)
                .lineSpacing(3)

            HStack(spacing: 12) {
                Text("Remind me before apps expire")
                    .font(.brand(16, .semibold))
                    .foregroundColor(.ink)

                Spacer()

                Toggle(
                    "",
                    isOn: Binding(
                        get: { model.remindersEnabled },
                        set: { model.setReminders($0) }
                    )
                )
                .labelsHidden()
                .tint(.brand)
            }
            .padding(14)
            .background(Color.paperRaised)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.paperSunk, lineWidth: 1)
            )

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
    }

    private var expiryStickerCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Next expiry")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.inkSoft)

                Text("7d 0h")
                    .font(.brand(64, .extrabold))
                    .foregroundColor(.success)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }

            if !model.isLiveContainer {
                HStack(spacing: 6) {
                    Capsule()
                        .fill(Color.brand)
                        .frame(height: 8)
                    Capsule()
                        .fill(Color.brand)
                        .frame(height: 8)
                    Capsule()
                        .fill(Color.paperSunk)
                        .frame(height: 8)
                }
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.black.opacity(0.35))
                    .offset(x: 5, y: 5)

                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.paperRaised)
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.paperSunk, lineWidth: 1.5)
        )
    }

    private var starterPicksPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Start with these")
                .font(.brand(34, .extrabold))
                .foregroundColor(.ink)
                .padding(.top, 16)

            Text("Three picks to try first. You can install more anytime.")
                .font(.system(size: 17))
                .foregroundColor(.inkSoft)
                .lineSpacing(3)

            if starterApps.isEmpty {
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(.brand)

                    Text("Loading apps…")
                        .font(.system(size: 15))
                        .foregroundColor(.inkSoft)
                }
                .padding(.top, 8)
            } else {
                VStack(spacing: 12) {
                    ForEach(starterApps) { app in
                        HStack(spacing: 12) {
                            SpAppIconView(
                                tint: app.tint,
                                symbol: app.symbol,
                                iconURL: app.iconURL,
                                size: 56
                            )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(app.name)
                                    .font(.brand(17, .semibold))
                                    .foregroundColor(.ink)
                                    .lineLimit(1)

                                Text(app.subtitle)
                                    .font(.system(size: 13))
                                    .foregroundColor(.inkSoft)
                                    .lineLimit(1)
                            }

                            Spacer(minLength: 8)

                            InstallButton(state: model.state(for: app)) {
                                if case .installed = model.state(for: app) { return }
                                model.install(app)
                            }
                        }
                        .padding(12)
                        .background(Color.paperRaised)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.paperSunk, lineWidth: 1)
                        )
                    }
                }
                .padding(.top, 4)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
    }
}
