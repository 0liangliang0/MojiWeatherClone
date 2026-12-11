import SwiftUI

struct ContentView: View {
    @StateObject private var cityManager = CityManager.shared
    @StateObject private var locationManager = LocationManager()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                MainWeatherView()
            }
            .tabItem {
                Label("天气", systemImage: "cloud.sun.fill")
            }
            .tag(0)

            NavigationStack {
                CityListView()
            }
            .tabItem {
                Label("城市", systemImage: "building.2.fill")
            }
            .tag(1)

            NavigationStack {
                WeatherMapView()
            }
            .tabItem {
                Label("地图", systemImage: "map.fill")
            }
            .tag(2)

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("设置", systemImage: "gearshape.fill")
            }
            .tag(3)
        }
        .accentColor(.white)
        .onAppear {
            locationManager.requestLocationPermission()
            if cityManager.cities.isEmpty {
                cityManager.cities = City.presets
                cityManager.selectedCity = City.presets.first
            }
            setupTabBarAppearance()
        }
    }

    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

// MARK: - 城市管理器

@MainActor
class CityManager: ObservableObject {
    static let shared = CityManager()

    @Published var cities: [City] {
        didSet { saveCities() }
    }
    @Published var selectedCity: City? {
        didSet { saveSelectedCity() }
    }

    private let citiesKey = "saved_cities"
    private let selectedKey = "selected_city"

    // 使用 App Group 共享 UserDefaults，让 Widget 也能读取选中城市
    private var defaults: UserDefaults {
        UserDefaults(suiteName: "group.com.weatherclone.shared") ?? .standard
    }

    init() {
        // 在 init 中不能访问 self 的计算属性，使用局部常量
        let store = UserDefaults(suiteName: "group.com.weatherclone.shared") ?? .standard

        if let data = store.data(forKey: citiesKey),
           let decoded = try? JSONDecoder().decode([City].self, from: data) {
            self.cities = decoded
        } else {
            self.cities = City.presets
        }

        if let data = store.data(forKey: selectedKey),
           let decoded = try? JSONDecoder().decode(City.self, from: data) {
            self.selectedCity = decoded
        } else {
            self.selectedCity = self.cities.first
        }
    }

    func addCity(_ city: City) {
        guard !cities.contains(where: { $0.name == city.name && abs($0.latitude - city.latitude) < 0.01 }) else { return }
        cities.append(city)
    }

    func removeCity(_ city: City) {
        cities.removeAll { $0.id == city.id }
        if selectedCity?.id == city.id {
            selectedCity = cities.first
        }
    }

    func moveCity(from source: IndexSet, to destination: Int) {
        cities.move(fromOffsets: source, toOffset: destination)
    }

    private func saveCities() {
        if let data = try? JSONEncoder().encode(cities) {
            defaults.set(data, forKey: citiesKey)
        }
    }

    private func saveSelectedCity() {
        if let city = selectedCity, let data = try? JSONEncoder().encode(city) {
            defaults.set(data, forKey: selectedKey)
        }
    }
}
