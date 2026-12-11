import SwiftUI

struct AirQualityCard: View {
    let aqi: Int?
    let level: AQILevel
    var response: AirQualityResponse?

    var body: some View {
        NavigationLink {
            AirQualityDetailView(response: response)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "wind")
                    .font(.system(size: 24))
                    .foregroundColor(.white)

                VStack(alignment: .leading, spacing: 4) {
                    Text("空气质量")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                    Text("\(level.description) · AQI \(aqi ?? 0)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }

                Spacer()

                if let aqi = aqi {
                    ZStack {
                        Circle()
                            .stroke(Color(hex: level.color), lineWidth: 4)
                            .frame(width: 44, height: 44)
                        Text("\(aqi)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(14)
            .background(Color.white.opacity(0.15))
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

struct AirQualityDetailView: View {
    let response: AirQualityResponse?

    private var currentAQI: Int {
        guard let aqi = response?.hourly.us_aqi, !aqi.isEmpty else { return 0 }
        let hour = Calendar.current.component(.hour, from: Date())
        let index = max(0, min(hour, aqi.count - 1))
        if let value = aqi[index] { return value }
        if let first = aqi.first, let value = first { return value }
        return 0
    }

    private var level: AQILevel { AQILevel.from(aqi: currentAQI) }

    private var pollutants: [(name: String, value: String, unit: String)] {
        guard let hourly = response?.hourly, !hourly.time.isEmpty else { return [] }
        let hour = Calendar.current.component(.hour, from: Date())
        let safeIndex = max(0, min(hour, hourly.time.count - 1))
        func val(_ arr: [Double?]) -> String {
            guard safeIndex >= 0, safeIndex < arr.count, let v = arr[safeIndex] else { return "--" }
            return String(format: "%.1f", v)
        }
        return [
            ("PM2.5", val(hourly.pm2_5), "μg/m³"),
            ("PM10", val(hourly.pm10), "μg/m³"),
            ("臭氧 O₃", val(hourly.ozone), "μg/m³"),
            ("二氧化氮 NO₂", val(hourly.nitrogen_dioxide), "μg/m³"),
            ("二氧化硫 SO₂", val(hourly.sulphur_dioxide), "μg/m³"),
            ("一氧化碳 CO", val(hourly.carbon_monoxide), "μg/m³")
        ]
    }

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color(hex: "2C3E50"), Color(hex: "34495E")]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // AQI 大圆
                    VStack(spacing: 12) {
                        Text("空气质量指数")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.7))

                        ZStack {
                            Circle()
                                .stroke(Color(hex: level.color), lineWidth: 12)
                                .frame(width: 180, height: 180)
                            Circle()
                                .fill(Color(hex: level.color).opacity(0.15))
                                .frame(width: 156, height: 156)
                            VStack {
                                Text("\(currentAQI)")
                                    .font(.system(size: 56, weight: .light))
                                    .foregroundColor(.white)
                                Text(level.description)
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(Color(hex: level.color))
                            }
                        }

                        Text(level.advice)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }

                    // AQI 等级说明
                    VStack(alignment: .leading, spacing: 8) {
                        Text("AQI 等级参考")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)

                        ForEach([
                            ("0-50", "优", "4CAF50"),
                            ("51-100", "良", "FFEB3B"),
                            ("101-150", "轻度污染", "FF9800"),
                            ("151-200", "中度污染", "F44336"),
                            ("201-300", "重度污染", "9C27B0"),
                            (">300", "严重污染", "B71C1C")
                        ], id: \.0) { range, desc, color in
                            HStack {
                                Text(range)
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.6))
                                    .frame(width: 60)
                                Text(desc)
                                    .font(.system(size: 13))
                                    .foregroundColor(.white)
                                Spacer()
                                Circle()
                                    .fill(Color(hex: color))
                                    .frame(width: 12, height: 12)
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(16)

                    // 污染物详情
                    VStack(alignment: .leading, spacing: 8) {
                        Text("污染物浓度")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)

                        ForEach(pollutants, id: \.name) { item in
                            HStack {
                                Text(item.name)
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                Text(item.value)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.white)
                                Text(item.unit)
                                    .font(.system(size: 10))
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            .padding(.vertical, 6)
                            if item.name != pollutants.last?.name {
                                Divider().background(Color.white.opacity(0.1))
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(16)

                    Spacer(minLength: 40)
                }
                .padding(16)
            }
        }
        .navigationTitle("空气质量")
        .navigationBarTitleDisplayMode(.inline)
    }
}
