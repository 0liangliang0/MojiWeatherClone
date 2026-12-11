import SwiftUI
import MapKit

struct WeatherMapView: View {
    @StateObject private var cityManager = CityManager.shared
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.8617, longitude: 104.1954),
        span: MKCoordinateSpan(latitudeDelta: 30, longitudeDelta: 30)
    )
    @State private var selectedMapCity: City?
    @State private var showWebView = false

    var body: some View {
        ZStack {
            MapViewRepresentable(
                region: $region,
                cities: cityManager.cities,
                selectedCity: $selectedMapCity
            )
            .ignoresSafeArea()

            VStack {
                Spacer()
                if let city = selectedMapCity {
                    VStack(spacing: 8) {
                        Text(city.name)
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("纬度 \(String(format: "%.2f", city.latitude))  经度 \(String(format: "%.2f", city.longitude))")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        Button("查看该城市天气") {
                            cityManager.selectedCity = city
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(16)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }

                // 打开外部天气地图按钮
                Button {
                    showWebView = true
                } label: {
                    HStack {
                        Image(systemName: "globe")
                        Text("打开天气雷达图")
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    .foregroundColor(.white)
                }
                .padding(.bottom, 30)
            }
        }
        .sheet(isPresented: $showWebView) {
            WeatherWebView()
        }
        .navigationTitle("天气地图")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - MapKit UIViewRepresentable

struct MapViewRepresentable: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    let cities: [City]
    @Binding var selectedCity: City?

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.setRegion(region, animated: false)
        mapView.mapType = .standard
        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        // 清除旧标注
        let existing = mapView.annotations.compactMap { $0 as? CityAnnotation }
        mapView.removeAnnotations(existing)

        // 添加城市标注
        for city in cities {
            let annotation = CityAnnotation(city: city)
            mapView.addAnnotation(annotation)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: MapViewRepresentable
        init(_ parent: MapViewRepresentable) { self.parent = parent }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let cityAnnotation = annotation as? CityAnnotation else { return nil }
            let identifier = "CityPin"
            let view = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            view.markerTintColor = .systemBlue
            view.glyphImage = UIImage(systemName: "cloud.sun.fill")
            view.canShowCallout = true
            return view
        }

        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            if let annotation = view.annotation as? CityAnnotation {
                parent.selectedCity = annotation.city
            }
        }

        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            parent.region = mapView.region
        }
    }
}

class CityAnnotation: NSObject, MKAnnotation {
    let city: City
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: city.latitude, longitude: city.longitude) }
    var title: String? { city.name }
    var subtitle: String? { city.admin1 }
    init(city: City) { self.city = city }
}

// MARK: - 天气雷达网页视图

import WebKit

struct WeatherWebView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            WebViewContainer(url: URL(string: "https://www.windy.com/-Rainfall-thunder/rain?rain,35.0,105.0,5")!)
                .ignoresSafeArea()
                .navigationTitle("天气雷达图")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("完成") { dismiss() }
                    }
                }
        }
    }
}

struct WebViewContainer: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}
}
