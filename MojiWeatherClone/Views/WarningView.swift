import SwiftUI

struct WarningView: View {
    let weather: WeatherResponse
    let airQuality: AirQualityResponse?

    private var warnings: [WeatherWarning] {
        var result: [WeatherWarning] = []
        let current = weather.current
        let condition = WeatherCondition.from(code: current.weather_code)
        let now = Date()

        // 降水预警
        if condition.isRain {
            let level: WarningLevel = current.precipitation > 20 ? .orange : current.precipitation > 5 ? .yellow : .blue
            result.append(WeatherWarning(
                title: "降雨提醒",
                level: level,
                description: "当前有\(condition.description)，降水量\(String(format: "%.1f", current.precipitation))毫米。\(level == .orange ? "雨势较大，请注意防范积水，减少外出。" : "出门请携带雨具，注意路面湿滑。")",
                startTime: now.hourString,
                endTime: "未来1小时"
            ))
        }

        // 大风预警
        if current.wind_speed_10m >= 40 {
            let level: WarningLevel = current.wind_speed_10m >= 62 ? .orange : .yellow
            result.append(WeatherWarning(
                title: "大风提醒",
                level: level,
                description: "当前风速\(Int(current.wind_speed_10m)) km/h（\(windLevel(current.wind_speed_10m))），\(windDirectionString(current.wind_direction_10m))。请注意加固门窗，远离广告牌等危险区域。",
                startTime: now.hourString,
                endTime: "持续中"
            ))
        }

        // 高温/低温预警
        if let max = weather.daily.temperature_2m_max.first, max >= 35 {
            result.append(WeatherWarning(
                title: "高温提醒",
                level: max >= 40 ? .orange : .yellow,
                description: "今日最高气温将达\(Int(max))°C，请注意防暑降温，避免长时间户外暴晒，多补充水分。",
                startTime: "10:00",
                endTime: "16:00"
            ))
        }
        if let min = weather.daily.temperature_2m_min.first, min <= 0 {
            result.append(WeatherWarning(
                title: "低温提醒",
                level: min <= -10 ? .orange : .yellow,
                description: "今日最低气温将降至\(Int(min))°C，请注意防寒保暖，谨防感冒，注意水管防冻。",
                startTime: "22:00",
                endTime: "次日06:00"
            ))
        }

        // 空气质量预警（us_aqi 为 [Int?]，逐层解包）
        var aqiValue = 0
        if let aqiArray = airQuality?.hourly.us_aqi, let first = aqiArray.first, let value = first {
            aqiValue = value
        }
        if aqiValue > 100 {
            let aqi = aqiValue
            let level: WarningLevel = aqi > 200 ? .orange : .yellow
            result.append(WeatherWarning(
                title: "空气质量提醒",
                level: level,
                description: "当前空气质量指数\(aqi)，\(AQILevel.from(aqi: aqi).description)。敏感人群请减少户外活动，外出建议佩戴口罩。",
                startTime: now.hourString,
                endTime: "持续中"
            ))
        }

        // 紫外线预警
        if let uv = weather.daily.uv_index_max.first, uv >= 8 {
            result.append(WeatherWarning(
                title: "紫外线提醒",
                level: uv >= 11 ? .orange : .yellow,
                description: "今日紫外线指数达\(Int(uv))（\(uvLevelString(uv))），请涂抹防晒霜，佩戴遮阳帽和太阳镜。",
                startTime: "10:00",
                endTime: "16:00"
            ))
        }

        return result
    }

    var body: some View {
        Group {
            if !warnings.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.yellow)
                        Text("气象提醒")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(warnings.count)条")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.6))
                    }

                    ForEach(warnings) { warning in
                        HStack(alignment: .top, spacing: 12) {
                            Rectangle()
                                .fill(Color(hex: warning.level.color))
                                .frame(width: 3)
                                .cornerRadius(1.5)

                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(warning.title)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text(warning.level.rawValue + "预警")
                                        .font(.system(size: 10))
                                        .foregroundColor(Color(hex: warning.level.color))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color(hex: warning.level.color).opacity(0.2))
                                        .cornerRadius(4)
                                }
                                Text(warning.description)
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.8))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(12)
                    }
                }
                .padding(16)
                .background(Color.white.opacity(0.1))
                .cornerRadius(18)
            }
        }
    }
}
