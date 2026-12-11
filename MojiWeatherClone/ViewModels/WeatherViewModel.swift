import Foundation
import Combine
import SwiftUI

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var weather: WeatherResponse?
    @Published var airQuality: AirQualityResponse?
    @Published var lifeIndices: [LifeIndex] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var lastUpdated: Date?

    private let service = WeatherService.shared
    private var refreshTimer: Timer?

    // MARK: 加载数据

    func loadWeather(for city: City) async {
        isLoading = true
        errorMessage = nil

        async let weatherTask = service.fetchWeather(latitude: city.latitude, longitude: city.longitude)
        async let airTask = service.fetchAirQuality(latitude: city.latitude, longitude: city.longitude)

        do {
            let (w, a) = try await (weatherTask, airTask)
            self.weather = w
            self.airQuality = a
            self.lifeIndices = calculateLifeIndices(weather: w, airQuality: a)
            self.lastUpdated = Date()
        } catch {
            self.errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func refresh(for city: City) async {
        await loadWeather(for: city)
    }

    // MARK: 定时刷新（每10分钟）

    func startAutoRefresh(for city: City) {
        stopAutoRefresh()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 600, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.refresh(for: city)
            }
        }
    }

    func stopAutoRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    // MARK: 计算属性

    var currentTemperature: String {
        guard let weather = weather else { return "--" }
        return "\(Int(weather.current.temperature_2m.rounded()))"
    }

    var currentCondition: String {
        guard let weather = weather else { return "获取中" }
        return WeatherCondition.from(code: weather.current.weather_code).description
    }

    var currentSymbol: String {
        guard let weather = weather else { return "cloud.sun.fill" }
        return WeatherCondition.from(code: weather.current.weather_code).sfSymbol
    }

    var highLowTemp: String {
        guard let weather = weather, let max = weather.daily.temperature_2m_max.first, let min = weather.daily.temperature_2m_min.first else { return "" }
        return "最高 \(Int(max))°  最低 \(Int(min))°"
    }

    var currentAQI: Int? {
        guard let aqi = airQuality?.hourly.us_aqi, !aqi.isEmpty else { return nil }
        let currentHour = Calendar.current.component(.hour, from: Date())
        let index = min(currentHour, aqi.count - 1)
        if let value = aqi[index] { return value }
        if let first = aqi.first, let value = first { return value }
        return nil
    }

    var aqiLevel: AQILevel {
        AQILevel.from(aqi: currentAQI ?? 0)
    }

    // MARK: 语音播报内容

    var speechText: String {
        guard let weather = weather else { return "天气数据获取中" }
        let condition = WeatherCondition.from(code: weather.current.weather_code).description
        let temp = Int(weather.current.temperature_2m.rounded())
        let feelsLike = Int(weather.current.apparent_temperature.rounded())
        let humidity = weather.current.relative_humidity_2m
        let wind = windDirectionString(weather.current.wind_direction_10m)
        let windLvl = windLevel(weather.current.wind_speed_10m)
        let max = Int(weather.daily.temperature_2m_max.first ?? 0)
        let min = Int(weather.daily.temperature_2m_min.first ?? 0)
        let aqi = currentAQI ?? 0

        return "当前天气\(condition)，气温\(temp)度，体感温度\(feelsLike)度，湿度\(humidity)%，\(wind)\(windLvl)。今日最高气温\(max)度，最低气温\(min)度。空气质量指数\(aqi)，\(aqiLevel.description)。"
    }
}
