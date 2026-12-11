import SwiftUI

struct DailyForecastView: View {
    let weather: WeatherResponse
    @State private var expanded = false

    private var visibleDays: Int {
        expanded ? min(16, weather.daily.time.count) : 7
    }

    private var tempRange: (min: Double, max: Double) {
        let max = weather.daily.temperature_2m_max.prefix(16).max() ?? 40
        let min = weather.daily.temperature_2m_min.prefix(16).min() ?? 0
        return (min, max)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.white.opacity(0.8))
                Text("15天预报")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)

                Spacer()

                Button {
                    withAnimation {
                        expanded.toggle()
                    }
                } label: {
                    HStack(spacing: 2) {
                        Text(expanded ? "收起" : "展开")
                            .font(.system(size: 12))
                        Image(systemName: expanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10))
                    }
                    .foregroundColor(.white.opacity(0.7))
                }
            }

            VStack(spacing: 0) {
                ForEach(0..<visibleDays, id: \.self) { index in
                    dailyRow(index: index)
                    if index < visibleDays - 1 {
                        Divider()
                            .background(Color.white.opacity(0.15))
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(18)
    }

    private func dailyRow(index: Int) -> some View {
        let date = Date.from(isoString: weather.daily.time[index])
        let weekday = index == 0 ? "今天" : (date?.weekdayString ?? "")
        let dateStr = date?.shortDateString ?? ""
        let code = weather.daily.weather_code[index]
        let maxTemp = Int(weather.daily.temperature_2m_max[index].rounded())
        let minTemp = Int(weather.daily.temperature_2m_min[index].rounded())
        let precip = weather.daily.precipitation_probability_max[index]
        let range = tempRange
        let totalRange = range.max - range.min
        let minPercent = totalRange > 0 ? CGFloat((range.min - (range.min - 5)) / totalRange) : 0.3
        let maxPercent = totalRange > 0 ? CGFloat((Double(maxTemp) - range.min + 5) / (totalRange + 10)) : 0.7

        return HStack(spacing: 12) {
            // 日期
            VStack(alignment: .leading, spacing: 2) {
                Text(weekday)
                    .font(.system(size: 14, weight: index == 0 ? .semibold : .regular))
                    .foregroundColor(.white)
                Text(dateStr)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.5))
            }
            .frame(width: 60, alignment: .leading)

            // 天气图标和状况
            HStack(spacing: 6) {
                Image(systemName: WeatherCondition.from(code: code).sfSymbol)
                    .font(.system(size: 22))
                    .foregroundStyle(.white)
                    .symbolRenderingMode(.multicolor)
                    .frame(width: 28)
                Text(WeatherCondition.from(code: code).description)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.7))
                    .frame(width: 36, alignment: .leading)
            }
            .frame(width: 80)

            // 降水概率
            if precip > 20 {
                HStack(spacing: 1) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 9))
                    Text("\(precip)%")
                        .font(.system(size: 10))
                }
                .foregroundColor(Color(hex: "87CEFA"))
                .frame(width: 38)
            } else {
                Text(" ")
                    .frame(width: 38)
            }

            // 温度条
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // 背景条
                    Capsule()
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 4)

                    // 温度范围条
                    Capsule()
                        .fill(LinearGradient(gradient: Gradient(colors: [Color(hex: "64B5F6"), Color(hex: "FF8A65")]), startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * maxPercent, height: 4)
                        .offset(x: geo.size.width * minPercent * 0.3)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, 4)

            // 温度
            HStack(spacing: 6) {
                Text("\(minTemp)°")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.6))
                    .frame(width: 30, alignment: .trailing)
                Text("\(maxTemp)°")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 30, alignment: .leading)
            }
        }
        .padding(.vertical, 10)
    }
}
