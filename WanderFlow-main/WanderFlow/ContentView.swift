import SwiftUI

enum Tab {
    case home, map, chat, profile
}

struct ContentView: View {
    @State private var selection: Tab = .home
    @StateObject private var routeStore = RoutePlanStore()
    @StateObject private var tripPreferenceStore = TripPreferenceStore()
    @State private var showOnboarding = false
    @AppStorage("appearance.isDarkMode") private var isDarkMode = false
    
    var body: some View {
        ZStack {
            LiquidBackground()
            
            TabView(selection: $selection) {
                NavigationStack {
                    HomeView(selection: $selection)
                }
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(Tab.home)
                
                NavigationStack {
                    MapView()
                }
                .tabItem {
                    Label("Map", systemImage: "map.fill")
                }
                .tag(Tab.map)
                
                NavigationStack {
                    ChatView()
                }
                .tabItem {
                    Label("AI Guide", systemImage: "sparkles")
                }
                .tag(Tab.chat)
                
                NavigationStack {
                    ProfileView()
                }
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(Tab.profile)
            }
            .tint(Color("BrandPrimary"))
            .environmentObject(routeStore)
            .environmentObject(tripPreferenceStore)
        }
        .onChange(of: routeStore.mapTabJumpToken) { _, token in
            guard token > 0 else { return }
            selection = .map
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .onAppear {
            if !UserRepository.shared.exists() {
                showOnboarding = true
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView(onFinish: {
                showOnboarding = false
            }, onBack: nil)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
