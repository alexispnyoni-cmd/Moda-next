import SwiftUI

struct ContentView: View {

    @StateObject private var store = AppStore()

    // User theme preference (System / Light / Dark)
    @AppStorage("theme_preference")
    private var themeRaw: String = ThemePreference.system.rawValue

    private var theme: ThemePreference {
        ThemePreference(rawValue: themeRaw) ?? .system
    }

    var body: some View {

        TabView {

            // Home
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }

            // Closet
            NavigationStack {
                ClosetView()
            }
            .tabItem {
                Label("Closet", systemImage: "tshirt")
            }

            // Style Me
            NavigationStack {
                StyleMeView()
            }
            .tabItem {
                Label("Style Me", systemImage: "sparkles")
            }

            // Planner
            NavigationStack {
                PlannerView()
            }
            .tabItem {
                Label("Planner", systemImage: "calendar")
            }

            // Moodboard
            NavigationStack {
                AvatarMoodboardView()
            }
            .tabItem {
                Label("Moodboard", systemImage: "person.crop.square")
            }
        }
        .background(
            ModaBackground()
                .ignoresSafeArea()
        )
        .preferredColorScheme(theme.preferredColorScheme)
        .environmentObject(store)
        .tint(.primary)
    }
}
