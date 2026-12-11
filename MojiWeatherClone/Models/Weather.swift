import Foundation

// MARK: - 天气 API 响应模型 (Open-Meteo)

struct WeatherResponse: Codable {
    let latitude: Double
    let longitude: Double
    let timezone: String
    let current: CurrentWeather
    let hourly: HourlyWeather
    let daily: DailyWeather
}

// MARK: - 实时天气

struct CurrentWeather: Codable {
    let time: String
    let interval: Int?
    let temperature_2m: Double
    let relative_humidity_2m: Int
    let apparent_temperature: Double
    let is_day: Int
    let precipitation: Double
    let rain: Double?
    let showers: Double?
    let snowfall: Double?
    let weather_code: Int
    let cloud_cover: Int
    let pressure_msl: Double
    let surface_pressure: Double
    let wind_speed_10m: Double
    let wind_direction_10m: Int
    let wind_gusts_10m: Double
}

// MARK: - 逐小时预报

struct HourlyWeather: Codable {
    let time: [String]
    let temperature_2m: [Double]
    let relative_humidity_2m: [Int]
    let precipitation_probability: [Int]
    let precipitation: [Double]
    let weather_code: [Int]
    let cloud_cover: [Int]
    let wind_speed_10m: [Double]
    let wind_direction_10m: [Int]
    let uv_index: [Double]
    let visibility: [Double]
}

// MARK: - 每日预报

struct DailyWeather: Codable {
    let time: [String]
    let weather_code: [Int]
    let temperature_2m_max: [Double]
    let temperature_2m_min: [Double]
    let apparent_temperature_max: [Double]
    let apparent_temperature_min: [Double]
    let sunrise: [String]
    let sunset: [String]
    let precipitation_sum: [Double]
    let precipitation_probability_max: [Int]
    let wind_speed_10m_max: [Double]
    let wind_direction_10m_dominant: [Int]
    let uv_index_max: [Double]
    let shortwave_radiation_sum: [Double]
}

// MARK: - 天气状况枚举（WMO 天气代码）

enum WeatherCondition: Int, CaseIterable {
    case clearSky = 0
    case mainlyClear = 1
    case partlyCloudy = 2
    case overcast = 3
    case fog = 45
    case depositingRimeFog = 48
    case drizzleLight = 51
    case drizzleModerate = 53
    case drizzleDense = 55
    case freezingDrizzleLight = 56
    case freezingDrizzleDense = 57
    case rainSlight = 61
    case rainModerate = 63
    case rainHeavy = 65
    case freezingRainLight = 66
    case freezingRainHeavy = 67
    case snowFallSlight = 71
    case snowFallModerate = 73
    case snowFallHeavy = 75
    case snowGrains = 77
    case rainShowersSlight = 80
    case rainShowersModerate = 81
    case rainShowersViolent = 82
    case snowShowersSlight = 85
    case snowShowersHeavy = 86
    case thunderstormSlight = 95
    case thunderstormWithHail = 96
    case thunderstormWithHeavyHail = 99

    var sfSymbol: String {
        switch self {
        case .clearSky: return "sun.max.fill"
        case .mainlyClear: return "sun.max.fill"
        case .partlyCloudy: return "cloud.sun.fill"
        case .overcast: return "cloud.fill"
        case .fog, .depositingRimeFog: return "cloud.fog.fill"
        case .drizzleLight, .drizzleModerate, .drizzleDense: return "cloud.drizzle.fill"
        case .freezingDrizzleLight, .freezingDrizzleDense: return "cloud.sleet.fill"
        case .rainSlight, .rainShowersSlight: return "cloud.rain.fill"
        case .rainModerate, .rainShowersModerate: return "cloud.rain.fill"
        case .rainHeavy, .rainShowersViolent: return "cloud.heavyrain.fill"
        case .freezingRainLight, .freezingRainHeavy: return "cloud.sleet.fill"
        case .snowFallSlight, .snowShowersSlight: return "cloud.snow.fill"
        case .snowFallModerate, .snowFallHeavy, .snowShowersHeavy: return "cloud.snow.fill"
        case .snowGrains: return "cloud.snow.fill"
        case .thunderstormSlight, .thunderstormWithHail, .thunderstormWithHeavyHail: return "cloud.bolt.rain.fill"
        }
    }

    var description: String {
        switch self {
        case .clearSky: return "晴"
        case .mainlyClear: return "多云转晴"
        case .partlyCloudy: return "多云"
        case .overcast: return "阴"
        case .fog, .depositingRimeFog: return "雾"
        case .drizzleLight: return "小雨"
        case .drizzleModerate: return "中雨"
        case .drizzleDense: return "大雨"
        case .freezingDrizzleLight, .freezingDrizzleDense: return "冻雨"
        case .rainSlight: return "小雨"
        case .rainModerate: return "中雨"
        case .rainHeavy: return "大雨"
        case .freezingRainLight, .freezingRainHeavy: return "冻雨"
        case .snowFallSlight: return "小雪"
        case .snowFallModerate: return "中雪"
        case .snowFallHeavy: return "大雪"
        case .snowGrains: return "米雪"
        case .rainShowersSlight: return "阵雨"
        case .rainShowersModerate: return "阵雨"
        case .rainShowersViolent: return "暴雨"
        case .snowShowersSlight: return "阵雪"
        case .snowShowersHeavy: return "大阵雪"
        case .thunderstormSlight: return "雷阵雨"
        case .thunderstormWithHail, .thunderstormWithHeavyHail: return "冰雹"
        }
    }

    var isRain: Bool {
        switch self {
        case .drizzleLight, .drizzleModerate, .drizzleDense, .rainSlight, .rainModerate, .rainHeavy, .rainShowersSlight, .rainShowersModerate, .rainShowersViolent: return true
        default: return false
        }
    }

    var isSnow: Bool {
        switch self {
        case .snowFallSlight, .snowFallModerate, .snowFallHeavy, .snowGrains, .snowShowersSlight, .snowShowersHeavy: return true
        default: return false
        }
    }

    static func from(code: Int) -> WeatherCondition {
        return WeatherCondition(rawValue: code) ?? .clearSky
    }
}
