import SwiftUI

struct SettingsView: View {
    @AppStorage("temperatureUnit") private var temperatureUnit = "celsius"
    @AppStorage("windSpeedUnit") private var windSpeedUnit = "kmh"
    @AppStorage("autoRefresh") private var autoRefresh = true
    @AppStorage("showAQI") private var showAQI = true
    @State private var showAbout = false
    @State private var showClearAlert = false

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color(hex: "1B2A4A"), Color(hex: "2C5364")]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            List {
                Section(header: Text("显示设置").foregroundColor(.white.opacity(0.5))) {
                    Picker("温度单位", selection: $temperatureUnit) {
                        Text("摄氏度").tag("celsius")
                        Text("华氏度").tag("fahrenheit")
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.white.opacity(0.08))

                    Picker("风速单位", selection: $windSpeedUnit) {
                        Text("km/h").tag("kmh")
                        Text("m/s").tag("ms")
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.white.opacity(0.08))

                    Toggle("显示空气质量", isOn: $showAQI)
                        .listRowBackground(Color.white.opacity(0.08))
                }

                Section(header: Text("数据设置").foregroundColor(.white.opacity(0.5))) {
                    Toggle("自动刷新（每10分钟）", isOn: $autoRefresh)
                        .listRowBackground(Color.white.opacity(0.08))

                    HStack {
                        Text("数据源")
                        Spacer()
                        Text("Open-Meteo").foregroundColor(.white.opacity(0.5))
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                }

                Section(header: Text("关于").foregroundColor(.white.opacity(0.5))) {
                    Button { showAbout = true } label: {
                        HStack {
                            Image(systemName: "info.circle")
                            Text("关于本应用")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundColor(.white)
                    }
                    .listRowBackground(Color.white.opacity(0.08))

                    Link(destination: URL(string: "https://open-meteo.com/")!) {
                        HStack {
                            Image(systemName: "link")
                            Text("Open-Meteo 官网")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                        }
                        .foregroundColor(.white)
                    }
                    .listRowBackground(Color.white.opacity(0.08))

                    Button(role: .destructive) {
                        showClearAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("清除所有数据")
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                }

                Section {
                    Text("版本 1.0.0")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .listRowBackground(Color.clear)
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAbout) { AboutView() }
        .alert("清除数据", isPresented: $showClearAlert) {
            Button("取消", role: .cancel) {}
            Button("清除", role: .destructive) {
                // 清除 App Group 与 standard 两个域的数据
                if let groupDefaults = UserDefaults(suiteName: "group.com.weatherclone.shared") {
                    for key in groupDefaults.dictionaryRepresentation().keys {
                        groupDefaults.removeObject(forKey: key)
                    }
                }
                for key in UserDefaults.standard.dictionaryRepresentation().keys {
                    UserDefaults.standard.removeObject(forKey: key)
                }
                cityManager.cities = City.presets
                cityManager.selectedCity = City.presets.first
            }
        } message: {
            Text("这将清除所有已保存的城市和设置，恢复默认值。")
        }
    }

    private var cityManager: CityManager { CityManager.shared }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "1B2A4A").ignoresSafeArea()
                VStack(spacing: 24) {
                    Image(systemName: "cloud.sun.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.white, .blue)
                        .symbolRenderingMode(.hierarchical)

                    Text("天气应用")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("版本 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.6))

                    Divider().background(Color.white.opacity(0.3))

                    Text("一款功能完整的天气应用，参考墨迹天气的交互设计，使用 Open-Meteo 免费公开气象数据。\n\n包含实时天气、24小时预报、15天预报、空气质量、生活指数、天气地图、语音播报等功能。\n\n本应用仅供学习参考使用，天气数据由 Open-Meteo 提供。")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}
