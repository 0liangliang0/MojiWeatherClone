import Foundation

// MARK: - 城市模型

struct City: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var country: String
    var admin1: String?
    var timezone: String?
    var isCurrentLocation: Bool

    init(id: UUID = UUID(), name: String, latitude: Double, longitude: Double, country: String, admin1: String? = nil, timezone: String? = nil, isCurrentLocation: Bool = false) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.country = country
        self.admin1 = admin1
        self.timezone = timezone
        self.isCurrentLocation = isCurrentLocation
    }

    var displayName: String {
        if let admin1 = admin1, !admin1.isEmpty {
            return "\(name), \(admin1)"
        }
        return name
    }
}

// MARK: - 地理编码结果（Open-Meteo Geocoding API）

struct GeocodingResponse: Codable {
    let results: [GeocodingResult]?
    let generationtime_ms: Double?
}

struct GeocodingResult: Codable, Identifiable {
    let id: Int
    let name: String
    let latitude: Double
    let longitude: Double
    let elevation: Double?
    let feature_code: String?
    let country_code: String?
    let country: String?
    let admin1: String?
    let admin1_id: Int?
    let admin2: String?
    let admin3: String?
    let timezone: String?
    let population: Int?

    var toCity: City {
        City(name: name, latitude: latitude, longitude: longitude, country: country ?? country_code ?? "", admin1: admin1, timezone: timezone)
    }
}

// MARK: - 预设城市

extension City {
    static let presets: [City] = [
        City(name: "北京", latitude: 39.9042, longitude: 116.4074, country: "中国", admin1: "北京市"),
        City(name: "上海", latitude: 31.2304, longitude: 121.4737, country: "中国", admin1: "上海市"),
        City(name: "广州", latitude: 23.1291, longitude: 113.2644, country: "中国", admin1: "广东省"),
        City(name: "深圳", latitude: 22.5431, longitude: 114.0579, country: "中国", admin1: "广东省"),
        City(name: "杭州", latitude: 30.2741, longitude: 120.1551, country: "中国", admin1: "浙江省"),
        City(name: "成都", latitude: 30.5728, longitude: 104.0668, country: "中国", admin1: "四川省"),
        City(name: "重庆", latitude: 29.5630, longitude: 106.5516, country: "中国", admin1: "重庆市"),
        City(name: "武汉", latitude: 30.5928, longitude: 114.3055, country: "中国", admin1: "湖北省"),
        City(name: "西安", latitude: 34.3416, longitude: 108.9398, country: "中国", admin1: "陕西省"),
        City(name: "南京", latitude: 32.0603, longitude: 118.7969, country: "中国", admin1: "江苏省")
    ]
}
