import WidgetKit
import SwiftUI

// MARK: - Widget 时间线 Provider

struct WeatherWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeatherWidgetEntry {
        WeatherWidgetEntry(date: Date(), temperature: "25", condition: "晴", symbol: "sun.max.fill", city: "北京", high: "28", low: "18")
    }

    func getSnapshot(in context: Context, completion: @escaping (WeatherWidgetEntry) -> Void) {
        let entry = WeatherWidgetEntry(date: Date(), temperature: "25", condition: "晴", symbol: "sun.max.fill", city: "北京", high: "28", low: "18")
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherWidgetEntry>) -> Void) {
        // 读取 UserDefaults 中保存的选中城市
        var city = City.presets[0]
        if let data = UserDefaults(suiteName: "group.com.weatherclone.shared")?.data(forKey: "selected_city"),
           let decoded = try? JSONDecoder().decode(City.self, from: data) {
            city = decoded
        }

        Task {
            do {
                let weather = try await WeatherService.shared.fetchWeather(latitude: city.latitude, longitude: city.longitude)
                let temp = String(format: "%.0f", weather.current.temperature_2m)
                let condition = WeatherCondition.from(code: weather.current.weather_code).description
                let symbol = WeatherCondition.from(code: weather.current.weather_code).sfSymbol
                let high = String(format: "%.0f", weather.daily.temperature_2m_max.first ?? 0)
                let low = String(format: "%.0f", weather.daily.temperature_2m_min.first ?? 0)

                let entry = WeatherEntry(date: Date(), temperature: temp, condition: condition, symbol: symbol, city: city.name, high: high, low: low)
                let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(1800)))
                completion(timeline)
            } catch {
                let entry = WeatherEntry(date: Date(), temperature: "--", condition: "获取失败", symbol: "cloud.sun.fill", city: city.name, high: "--", low: "--")
                let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(900)))
                completion(timeline)
            }
        }
    }
}

// 注意：此处 Widget 数据与主 App 共用 WeatherService，需保证 WeatherResponse 等模型在同一 target 中
// 实际部署时应将共享代码移至 Framework 或复制模型文件到 Widget target

struct WeatherEntry: TimelineEntry {
    let date: Date
    let temperature: String
    let condition: String
    let symbol: String
    let city: String
    let high: String
    let low: String
}

// 占位用（与 WeatherEntry 类型统一）
typealias WeatherWidgetEntry = WeatherEntry

// MARK: - Widget 视图

struct WeatherWidgetEntryView: View {
    var entry: WeatherWidgetProvider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }

    private var smallView: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color(hex: "4A90D9"), Color(hex: "87CEEB")]), startPoint: .top, endPoint: .bottom)
            VStack(spacing: 6) {
                HStack {
                    Image(systemName: "location.fill").font(.caption2)
                    Text(entry.city).font(.caption).fontWeight(.medium)
                }
                .foregroundColor(.white.opacity(0.9))

                Image(systemName: entry.symbol)
                    .font(.system(size: 36))
                    .foregroundStyle(.white)
                    .symbolRenderingMode(.multicolor)

                HStack(alignment: .top, spacing: 0) {
                    Text(entry.temperature).font(.system(size: 40, weight: .light))
                    Text("°").font(.system(size: 20))
                }
                .foregroundColor(.white)

                Text("\(entry.condition) \(entry.high)°/\(entry.low)°")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }

    private var mediumView: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color(hex: "4A90D9"), Color(hex: "87CEEB")]), startPoint: .top, endPoint: .bottom)
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "location.fill").font(.caption2)
                        Text(entry.city).font(.subheadline).fontWeight(.medium)
                    }
                    HStack(alignment: .top, spacing: 0) {
                        Text(entry.temperature).font(.system(size: 48, weight: .light))
                        Text("°").font(.system(size: 24))
                    }
                    Text(entry.condition).font(.caption).foregroundColor(.white.opacity(0.8))
                    Text("最高 \(entry.high)° 最低 \(entry.low)°").font(.caption2).foregroundColor(.white.opacity(0.7))
                }
                .foregroundColor(.white)
                Spacer()
                Image(systemName: entry.symbol)
                    .font(.system(size: 70))
                    .foregroundStyle(.white)
                    .symbolRenderingMode(.multicolor)
            }
            .padding()
        }
    }
}

// MARK: - Widget 定义

struct WeatherWidget: Widget {
    let kind: String = "WeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherWidgetProvider()) { entry in
            WeatherWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("天气")
        .description("查看当前城市的实时天气")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
