import Foundation
import SwiftUI

// MARK: - Date 扩展

extension Date {
    static func from(isoString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: isoString) { return date }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: isoString)
    }

    var hourString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: self)
    }

    var weekdayString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "EEE"
        return formatter.string(from: self)
    }

    var shortDateString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return formatter.string(from: self)
    }

    var isDaytime: Bool {
        let hour = Calendar.current.component(.hour, from: self)
        return hour >= 6 && hour < 18
    }
}

// MARK: - Color 扩展

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }

    static let skyBlue = Color(hex: "4A90D9")
    static let warmOrange = Color(hex: "FF8C42")
    static let nightBlue = Color(hex: "1B2A4A")
    static let cardBackground = Color(.secondarySystemBackground)
}

// MARK: - Double 扩展

extension Double {
    var roundedString: String {
        return String(format: "%.0f", self)
    }

    var oneDecimalString: String {
        return String(format: "%.1f", self)
    }

    var temperatureString: String {
        return "\(Int(self.rounded()))°"
    }
}

// MARK: - 风向转换

func windDirectionString(_ degrees: Int) -> String {
    let directions = ["北", "东北", "东", "东南", "南", "西南", "西", "西北"]
    let index = Int((Double(degrees) + 22.5) / 45.0) % 8
    return directions[index] + "风"
}

// MARK: - 风力等级

func windLevel(_ speedKmh: Double) -> String {
    switch speedKmh {
    case 0..<1: return "0级"
    case 1..<6: return "1级"
    case 6..<12: return "2级"
    case 12..<20: return "3级"
    case 20..<29: return "4级"
    case 29..<39: return "5级"
    case 39..<50: return "6级"
    case 50..<62: return "7级"
    case 62..<75: return "8级"
    case 75..<89: return "9级"
    case 89..<103: return "10级"
    case 103..<118: return "11级"
    default: return "12级"
    }
}

// MARK: - 紫外线等级

func uvLevelString(_ uv: Double) -> String {
    switch uv {
    case 0..<3: return "弱"
    case 3..<6: return "中等"
    case 6..<8: return "强"
    case 8..<11: return "很强"
    default: return "极强"
    }
}

// MARK: - 生活指数计算

func calculateLifeIndices(weather: WeatherResponse, airQuality: AirQualityResponse?) -> [LifeIndex] {
    let temp = weather.current.temperature_2m
    let feelsLike = weather.current.apparent_temperature
    let condition = WeatherCondition.from(code: weather.current.weather_code)
    let windSpeed = weather.current.wind_speed_10m
    let uvIndex = weather.daily.uv_index_max.first ?? 0
    let precipProb = weather.daily.precipitation_probability_max.first ?? 0
    let humidity = weather.current.relative_humidity_2m

    var indices: [LifeIndex] = []

    // 穿衣指数
    let clothingLevel: Int
    let clothingDesc: String
    if temp >= 28 {
        clothingLevel = 1; clothingDesc = "天气炎热，建议穿短袖、短裤等清凉服装"
    } else if temp >= 20 {
        clothingLevel = 2; clothingDesc = "天气温暖，建议穿单层棉麻面料的短套装"
    } else if temp >= 15 {
        clothingLevel = 3; clothingDesc = "天气凉爽，建议穿套装、夹衣、风衣"
    } else if temp >= 10 {
        clothingLevel = 4; clothingDesc = "天气较冷，建议穿厚外套加毛衣"
    } else if temp >= 5 {
        clothingLevel = 5; clothingDesc = "天气寒冷，建议穿羽绒服、厚大衣"
    } else {
        clothingLevel = 6; clothingDesc = "天气严寒，建议穿羽绒服、棉衣、帽子和手套"
    }
    indices.append(LifeIndex(type: .clothing, level: clothingLevel, title: "穿衣指数", description: clothingLevel <= 2 ? "炎热" : clothingLevel <= 4 ? "舒适" : "寒冷", detail: clothingDesc))

    // 带伞指数
    let umbrellaLevel = precipProb > 70 ? 3 : precipProb > 30 ? 2 : 1
    let umbrellaDesc = precipProb > 70 ? "降水概率很高，请务必携带雨伞" : precipProb > 30 ? "可能有降水，建议携带雨伞" : "降水概率低，无需携带雨伞"
    indices.append(LifeIndex(type: .umbrella, level: umbrellaLevel, title: "带伞指数", description: umbrellaLevel == 3 ? "必须带伞" : umbrellaLevel == 2 ? "建议带伞" : "无需带伞", detail: umbrellaDesc))

    // 洗车指数
    let carWashLevel = precipProb > 40 || condition.isRain ? 3 : 1
    indices.append(LifeIndex(type: .carWash, level: carWashLevel, title: "洗车指数", description: carWashLevel == 3 ? "不宜洗车" : "适宜洗车", detail: carWashLevel == 3 ? "未来有降水，洗车后可能被雨水冲刷" : "天气晴好，适合洗车"))

    // 运动指数（us_aqi 为 [Int?]，逐层解包）
    var aqiValue = 0
    if let aqiArray = airQuality?.hourly.us_aqi, let first = aqiArray.first, let value = first {
        aqiValue = value
    }
    let sportsLevel = condition.isRain || aqiValue > 100 ? 3 : temp > 30 || temp < 0 ? 2 : 1
    indices.append(LifeIndex(type: .sports, level: sportsLevel, title: "运动指数", description: sportsLevel == 3 ? "不宜运动" : sportsLevel == 2 ? "谨慎运动" : "适宜运动", detail: sportsLevel == 3 ? "天气或空气质量不佳，建议室内运动" : sportsLevel == 2 ? "温度极端，注意运动强度和时间" : "天气适宜，可以外出运动"))

    // 出行指数
    let travelLevel = condition.isRain || condition.isSnow || windSpeed > 40 ? 3 : 1
    indices.append(LifeIndex(type: .travel, level: travelLevel, title: "出行指数", description: travelLevel == 3 ? "不利出行" : "适宜出行", detail: travelLevel == 3 ? "恶劣天气，出行请注意安全" : "天气良好，适合出行"))

    // 紫外线指数
    indices.append(LifeIndex(type: .uv, level: Int(uvIndex), title: "紫外线指数", description: uvLevelString(uvIndex), detail: "紫外线指数为\(Int(uvIndex))，\(uvIndex > 8 ? "请做好防晒措施" : uvIndex > 5 ? "建议涂抹防晒霜" : "紫外线较弱，无需特别防护")"))

    // 舒适度指数
    let comfortLevel = (feelsLike >= 18 && feelsLike <= 26 && humidity >= 40 && humidity <= 70) ? 1 : 2
    indices.append(LifeIndex(type: .comfort, level: comfortLevel, title: "舒适度指数", description: comfortLevel == 1 ? "舒适" : "不舒适", detail: comfortLevel == 1 ? "温度湿度适宜，体感舒适" : "温度或湿度不理想，体感可能不适"))

    // 感冒指数
    let coldLevel = temp < 10 ? 3 : temp < 15 ? 2 : 1
    indices.append(LifeIndex(type: .cold, level: coldLevel, title: "感冒指数", description: coldLevel == 3 ? "极易感冒" : coldLevel == 2 ? "容易感冒" : "不易感冒", detail: coldLevel == 3 ? "气温较低，注意保暖防寒" : coldLevel == 2 ? "温差较大，注意添衣" : "气温适宜，感冒风险低"))

    return indices
}
