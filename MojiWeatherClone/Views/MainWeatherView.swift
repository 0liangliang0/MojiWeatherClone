import SwiftUI

struct MainWeatherView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @StateObject private var cityManager = CityManager.shared
    @StateObject private var speechService = SpeechService()
    @State private var showCityPicker = false

    private var currentCity: City {
        cityManager.selectedCity ?? City.presets[0]
    }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: backgroundColors),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    headerView

                    if viewModel.isLoading && viewModel.weather == nil {
                        loadingView
                    } else if let error = viewModel.errorMessage {
                        errorView(error)
                    } else if let weather = viewModel.weather {
                        currentWeatherView(weather)

                        WarningView(weather: weather, airQuality: viewModel.airQuality)

                        AirQualityCard(aqi: viewModel.currentAQI, level: viewModel.aqiLevel, response: viewModel.airQuality)

                        HourlyForecastView(weather: weather)

                        DailyForecastView(weather: weather)

                        // 生活指数（页面内嵌详情）
                        LifeIndexView(indices: viewModel.lifeIndices)

                        WeatherDetailView(weather: weather)

                        footerView
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
            .refreshable {
                await viewModel.refresh(for: currentCity)
            }
        }
        .sheet(isPresented: $showCityPicker) {
            NavigationStack {
                CityListView()
            }
        }
        .onAppear {
            Task {
                await viewModel.loadWeather(for: currentCity)
                viewModel.startAutoRefresh(for: currentCity)
            }
        }
        .onDisappear {
            viewModel.stopAutoRefresh()
        }
        .onChange(of: cityManager.selectedCity) { _, newCity in
            if let city = newCity {
                Task { await viewModel.loadWeather(for: city) }
            }
        }
    }

    private var backgroundColors: [Color] {
        guard let weather = viewModel.weather else {
            return [Color(hex: "4A90D9"), Color(hex: "87CEEB")]
        }
        let isDay = weather.current.is_day == 1
        let condition = WeatherCondition.from(code: weather.current.weather_code)
        if isDay {
            if condition.isRain { return [Color(hex: "2C3E50"), Color(hex: "34495E")] }
            return [Color(hex: "4A90D9"), Color(hex: "87CEEB"), Color(hex: "B0E0E6")]
        } else {
            return [Color(hex: "0F2027"), Color(hex: "203A43"), Color(hex: "2C5364")]
        }
    }

    private var headerView: some View {
        HStack {
            Button { showCityPicker = true } label: {
                HStack(spacing: 4) {
                    Image(systemName: "location.fill").font(.system(size: 14))
                    Text(currentCity.name).font(.system(size: 22, weight: .semibold))
                    Image(systemName: "chevron.down").font(.system(size: 12))
                }
                .foregroundColor(.white)
            }
            Spacer()
            Button { speechService.speak(viewModel.speechText) } label: {
                Image(systemName: speechService.isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .opacity(speechService.isSpeaking ? 1.0 : 0.8)
            }
        }
        .padding(.top, 8)
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .scaleEffect(1.5)
            Text("正在获取天气数据...")
                .foregroundColor(.white.opacity(0.8))
        }
        .frame(height: 300)
    }

    private func errorView(_ error: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "cloud.sun.rain.fill")
                .font(.system(size: 50))
                .foregroundColor(.white.opacity(0.7))
            Text("获取失败").font(.headline).foregroundColor(.white)
            Text(error)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
            Button("重试") {
                Task { await viewModel.loadWeather(for: currentCity) }
            }
            .buttonStyle(.borderedProminent)
            .tint(.white.opacity(0.2))
        }
        .frame(height: 250)
    }

    private func currentWeatherView(_ weather: WeatherResponse) -> some View {
        VStack(spacing: 8) {
            Image(systemName: viewModel.currentSymbol)
                .font(.system(size: 70))
                .foregroundStyle(.white)
                .symbolRenderingMode(.multicolor)
                .shadow(radius: 10)

            Text(viewModel.currentCondition)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white.opacity(0.9))

            HStack(alignment: .top, spacing: 0) {
                Text(viewModel.currentTemperature)
                    .font(.system(size: 80, weight: .ultraLight))
                    .foregroundColor(.white)
                Text("°")
                    .font(.system(size: 40, weight: .ultraLight))
                    .foregroundColor(.white)
            }

            Text(viewModel.highLowTemp)
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.8))

            Text("体感 \(Int(weather.current.apparent_temperature.rounded()))°")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.vertical, 10)
    }

    private var footerView: some View {
        VStack(spacing: 6) {
            if let updated = viewModel.lastUpdated {
                Text("更新时间：\(updated.hourString)")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.5))
            }
            Text("数据来源：Open-Meteo · 仅供学习参考")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.4))
        }
        .padding(.top, 10)
    }
}
