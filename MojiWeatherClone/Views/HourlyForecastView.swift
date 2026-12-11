import SwiftUI

struct HourlyForecastView: View {
    let weather: WeatherResponse

    private var hourlyData: [(id: Int, hour: String, temp: Int, code: Int, precip: Int, isNow: Bool)] {
        var result: [(Int, String, Int, Int, Int, Bool)] = []

        // 从当前小时开始，取24小时
        for i in 0..<min(24, weather.hourly.time.count) {
            let timeStr = weather.hourly.time[i]
            let isNow = i == 0
            let hour: String
            if isNow {
                hour = "现在"
            } else {
                if let date = Date.from(isoString: timeStr) {
                    hour = date.hourString
                } else {
                    hour = String(timeStr.suffix(5))
                }
            }
            result.append((i, hour, Int(weather.hourly.temperature_2m[i].rounded()), weather.hourly.weather_code[i], weather.hourly.precipitation_probability[i], isNow))
        }
        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "clock.fill")
                    .foregroundColor(.white.opacity(0.8))
                Text("24小时预报")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(hourlyData, id: \.id) { item in
                        VStack(spacing: 10) {
                            Text(item.hour)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.7))

                            Image(systemName: WeatherCondition.from(code: item.code).sfSymbol)
                                .font(.system(size: 24))
                                .foregroundStyle(.white)
                                .symbolRenderingMode(.multicolor)
                                .frame(height: 28)

                            Text("\(item.temp)°")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundColor(.white)

                            if item.precip > 0 {
                                HStack(spacing: 2) {
                                    Image(systemName: "drop.fill")
                                        .font(.system(size: 8))
                                    Text("\(item.precip)%")
                                        .font(.system(size: 10))
                                }
                                .foregroundColor(Color(hex: "87CEFA"))
                            } else {
                                Text(" ")
                                    .font(.system(size: 10))
                            }
                        }
                        .frame(width: 56)
                        .padding(.vertical, 12)
                        .background(item.isNow ? Color.white.opacity(0.15) : Color.clear)
                        .cornerRadius(12)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(18)
    }
}
