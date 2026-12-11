import Foundation

// MARK: - 空气质量 API 响应模型 (Open-Meteo Air Quality API)

struct AirQualityResponse: Codable {
    let latitude: Double
    let longitude: Double
    let hourly: AirQualityHourly
}

struct AirQualityHourly: Codable {
    let time: [String]
    let us_aqi: [Int?]
    let european_aqi: [Int?]
    let pm2_5: [Double?]
    let pm10: [Double?]
    let carbon_monoxide: [Double?]
    let nitrogen_dioxide: [Double?]
    let sulphur_dioxide: [Double?]
    let ozone: [Double?]
    let aerosol_optical_depth: [Double?]
    let dust: [Double?]
    let uv_index: [Double?]
    let uv_index_clear_sky: [Double?]
    let ammonia: [Double?]
    let methane: [Double?]
    let formaldehyde: [Double?]
}

// MARK: - AQI 等级

enum AQILevel: Int {
    case good = 0
    case moderate = 1
    case unhealthySensitive = 2
    case unhealthy = 3
    case veryUnhealthy = 4
    case hazardous = 5

    var description: String {
        switch self {
        case .good: return "优"
        case .moderate: return "良"
        case .unhealthySensitive: return "轻度污染"
        case .unhealthy: return "中度污染"
        case .veryUnhealthy: return "重度污染"
        case .hazardous: return "严重污染"
        }
    }

    var color: String {
        switch self {
        case .good: return "4CAF50"
        case .moderate: return "FFEB3B"
        case .unhealthySensitive: return "FF9800"
        case .unhealthy: return "F44336"
        case .veryUnhealthy: return "9C27B0"
        case .hazardous: return "B71C1C"
        }
    }

    var advice: String {
        switch self {
        case .good: return "空气质量令人满意，基本无空气污染"
        case .moderate: return "空气质量可接受，但某些污染物可能对极少数异常敏感人群健康有较弱影响"
        case .unhealthySensitive: return "易感人群症状有轻度加剧，健康人群出现刺激症状"
        case .unhealthy: return "进一步加剧易感人群症状，可能对健康人群心脏、呼吸系统有影响"
        case .veryUnhealthy: return "心脏病和肺病患者症状显著加剧，运动耐受力降低"
        case .hazardous: return "健康人群运动耐受力降低，有明显强烈症状"
        }
    }

    static func from(aqi: Int) -> AQILevel {
        switch aqi {
        case 0...50: return .good
        case 51...100: return .moderate
        case 101...150: return .unhealthySensitive
        case 151...200: return .unhealthy
        case 201...300: return .veryUnhealthy
        default: return .hazardous
        }
    }
}

// MARK: - 生活指数

struct LifeIndex: Identifiable {
    let id = UUID()
    let type: LifeIndexType
    let level: Int
    let title: String
    let description: String
    let detail: String
}

enum LifeIndexType: String, CaseIterable {
    case clothing = "穿衣"
    case umbrella = "带伞"
    case carWash = "洗车"
    case sports = "运动"
    case travel = "出行"
    case uv = "紫外线"
    case comfort = "舒适度"
    case cold = "感冒"

    var icon: String {
        switch self {
        case .clothing: return "tshirt.fill"
        case .umbrella: return "umbrella.fill"
        case .carWash: return "car.fill"
        case .sports: return "figure.walk"
        case .travel: return "airplane"
        case .uv: return "sun.max.fill"
        case .comfort: return "heart.fill"
        case .cold: return "cross.fill"
        }
    }
}

// MARK: - 天气预警

struct WeatherWarning: Identifiable {
    let id = UUID()
    let title: String
    let level: WarningLevel
    let description: String
    let startTime: String
    let endTime: String
}

enum WarningLevel: String {
    case blue = "蓝色"
    case yellow = "黄色"
    case orange = "橙色"
    case red = "红色"

    var color: String {
        switch self {
        case .blue: return "2196F3"
        case .yellow: return "FFEB3B"
        case .orange: return "FF9800"
        case .red: return "F44336"
        }
    }
}
