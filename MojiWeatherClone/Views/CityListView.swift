import SwiftUI

struct CityListView: View {
    @StateObject private var cityManager = CityManager.shared
    @StateObject private var locationManager = LocationManager()
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var searchResults: [GeocodingResult] = []
    @State private var searchError: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color(hex: "1B2A4A"), Color(hex: "2C5364")]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 搜索栏
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white.opacity(0.6))
                    TextField("搜索城市", text: $searchText)
                        .foregroundColor(.white)
                        .textFieldStyle(.plain)
                        .onChange(of: searchText) { _, newValue in
                            Task { await search(newValue) }
                        }
                    if !searchText.isEmpty {
                        Button { searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal, 16)
                .padding(.top, 8)

                if !searchText.isEmpty {
                    // 搜索结果
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(searchResults) { result in
                                Button {
                                    let city = result.toCity
                                    cityManager.addCity(city)
                                    cityManager.selectedCity = city
                                    searchText = ""
                                    dismiss()
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(result.name)
                                                .font(.system(size: 15))
                                                .foregroundColor(.white)
                                            Text([result.admin1, result.country].compactMap { $0 }.joined(separator: ", "))
                                                .font(.system(size: 11))
                                                .foregroundColor(.white.opacity(0.5))
                                        }
                                        Spacer()
                                        if let pop = result.population {
                                            Text("\(pop / 10000)万人")
                                                .font(.system(size: 11))
                                                .foregroundColor(.white.opacity(0.4))
                                        }
                                    }
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 16)
                                }
                                Divider().background(Color.white.opacity(0.1))
                            }
                            if isSearching {
                                ProgressView().tint(.white).padding()
                            }
                            if let error = searchError {
                                Text(error).font(.caption).foregroundColor(.red.opacity(0.8)).padding()
                            }
                        }
                    }
                } else {
                    // 城市列表
                    List {
                        // 定位行
                        Button {
                            useCurrentLocation()
                        } label: {
                            HStack {
                                Image(systemName: "location.fill")
                                    .foregroundColor(Color(hex: "4A90D9"))
                                Text("定位当前位置")
                                    .foregroundColor(.white)
                                Spacer()
                                if locationManager.authorizationStatus == .denied {
                                    Text("未授权").font(.caption).foregroundColor(.white.opacity(0.4))
                                }
                            }
                        }
                        .listRowBackground(Color.white.opacity(0.08))

                        // 已添加城市
                        ForEach(cityManager.cities) { city in
                            HStack {
                                Button {
                                    cityManager.selectedCity = city
                                    dismiss()
                                } label: {
                                    HStack {
                                        Image(systemName: cityManager.selectedCity?.id == city.id ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(cityManager.selectedCity?.id == city.id ? Color(hex: "4A90D9") : .white.opacity(0.3))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(city.name)
                                                .font(.system(size: 16))
                                                .foregroundColor(.white)
                                            if let admin1 = city.admin1 {
                                                Text(admin1)
                                                    .font(.system(size: 11))
                                                    .foregroundColor(.white.opacity(0.5))
                                            }
                                        }
                                    }
                                }
                                Spacer()
                                if !city.isCurrentLocation {
                                    Button {
                                        cityManager.removeCity(city)
                                    } label: {
                                        Image(systemName: "trash")
                                            .foregroundColor(.red.opacity(0.7))
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                            .listRowBackground(Color.white.opacity(0.08))
                        }
                        .onDelete { offsets in
                            for i in offsets.sorted().reversed() {
                                cityManager.removeCity(cityManager.cities[i])
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .navigationTitle("城市管理")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                EditButton().foregroundColor(.white)
            }
        }
        .onAppear {
            locationManager.requestLocationPermission()
        }
    }

    private func search(_ query: String) async {
        guard !query.isEmpty else {
            searchResults = []
            return
        }
        isSearching = true
        searchError = nil
        do {
            searchResults = try await WeatherService.shared.searchCities(query: query)
        } catch {
            searchError = error.localizedDescription
        }
        isSearching = false
    }

    private func useCurrentLocation() {
        locationManager.requestLocation()
        if let location = locationManager.location {
            let city = City(name: "当前位置", latitude: location.coordinate.latitude, longitude: location.coordinate.longitude, country: "", isCurrentLocation: true)
            cityManager.addCity(city)
            cityManager.selectedCity = city
            dismiss()
        }
    }
}
