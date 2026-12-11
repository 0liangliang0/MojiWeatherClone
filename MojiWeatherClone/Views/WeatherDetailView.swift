import SwiftUI

struct WeatherDetailView: View {
    let weather: WeatherResponse

    private var detailItems: [DetailItem] {
        let current = weather.current
        let sunrise = weather.daily.sunrise.first ?? ""
        let sunset = weather.daily.sunset.first ?? ""
        let uv = weather.daily.uv_index_max.first ?? 0
        let visibility = weather.hourly.visibility.first ?? 10

        return [
            DetailItem(icon: "thermometer", title: "体感温度", value: "\(Int(current.apparent_temperature.rounded()))°", subtitle: "体感"),
            DetailItem(icon: "humidity.fill", title: "相对湿度", value: "\(current.relative_humidity_2m)%", subtitle: "湿度"),
            DetailItem(icon: "wind", title: windDirectionString(current.wind_direction_10m), value: windLevel(current.wind_speed_10m), subtitle: "\(Int(current.wind_speed_10m)) km/h"),
            DetailItem(icon: "gauge", title: "气压", value: "\(Int(current.pressure_msl))", subtitle: "hPa"),
            DetailItem(icon: "eye.fill", title: "能见度", value: String(format: "%.1f", visibility / 1000), subtitle: "km"),
            DetailItem(icon: "sun.max.fill", title: "紫外线", value: uvLevelString(uv), subtitle: "指数 \(Int(uv))"),
            DetailItem(icon: "sunrise.fill", title: "日出", value: formatTime(sunrise), subtitle: "日出时间"),
            DetailItem(icon: "sunset.fill", title: "日落", value: formatTime(sunset), subtitle: "日落时间")
        ]
    }

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(.white.opacity(0.8))
                Text("天气详情")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
            }

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(detailItems) { item in
                    HStack(spacing: 12) {
                        Image(systemName: item.icon)
                            .font(.system(size: 20))
                            .foregroundStyle(.white.opacity(0.8))
                            .symbolRenderingMode(.hierarchical)
                            .frame(width: 28)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.6))
                            Text(item.value)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                            Text(item.subtitle)
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(12)
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(18)
    }

    private func formatTime(_ isoString: String) -> String {
        guard let date = Date.from(isoString: isoString) else { return "--:--" }
        return date.hourString
    }
}

struct DetailItem: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let value: String
    let subtitle: String
}
