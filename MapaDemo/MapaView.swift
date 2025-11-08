//
//  ContentView.swift
//  MapaDemo
//
//  Created by Itzel Santiago on 28/09/25.
//

import SwiftUI
import MapKit
import CoreLocation
import AVFoundation
import PhotosUI

// MARK: - Modelos
struct Estadio: Identifiable {
    let id = UUID()
    let nombre: String
    let ciudad: String
    let coordinate: CLLocationCoordinate2D
}

struct PuntoSeguro: Identifiable {
    let id = UUID()
    let nombre: String
    let telefono: String
    let coordinate: CLLocationCoordinate2D
}

enum ModoTransporte: String, CaseIterable, Identifiable {
    case walking = "Caminando 🚶‍♀️"
    case driving = "Auto 🚗"

    var id: String { rawValue }
    var mkType: MKDirectionsTransportType {
        switch self {
        case .walking: return .walking
        case .driving: return .automobile
        }
    }
}

enum Idioma: String, CaseIterable, Identifiable {
    case espanol = "Español"
    case ingles = "English"
    var id: String { rawValue }
    var locale: String {
        switch self {
        case .espanol: return "es_MX"
        case .ingles: return "en_US"
        }
    }
}

// MARK: - Vista principal
struct MapaView: View {
    @StateObject private var locationManager = LocationManagerMap()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 19.4326, longitude: -99.1332),
        span: MKCoordinateSpan(latitudeDelta: 5, longitudeDelta: 5)
    )
    @State private var route: MKRoute?
    @State private var destination: CLLocationCoordinate2D?
    @State private var modo: ModoTransporte = .walking
    @State private var idioma: Idioma = .espanol
    @State private var instrucciones: [String] = []
    @State private var isPaused = false

    private let synthesizer = AVSpeechSynthesizer()

    let estadios = [
        Estadio(nombre: "Estadio Azteca", ciudad: "Ciudad de México", coordinate: CLLocationCoordinate2D(latitude: 19.302889, longitude: -99.150517)),
        Estadio(nombre: "Estadio BBVA", ciudad: "Monterrey", coordinate: CLLocationCoordinate2D(latitude: 25.66921455, longitude: -100.245235863835)),
        Estadio(nombre: "Estadio Akron", ciudad: "Guadalajara", coordinate: CLLocationCoordinate2D(latitude: 20.682072, longitude: -103.462471391614))
    ]

    let puntosSeguros = [
        PuntoSeguro(nombre: "Centro de Apoyo CDMX", telefono: "5551234567", coordinate: CLLocationCoordinate2D(latitude: 19.4326, longitude: -99.1332)),
        PuntoSeguro(nombre: "Centro de Apoyo Monterrey", telefono: "8189876543", coordinate: CLLocationCoordinate2D(latitude: 25.6866, longitude: -100.3161)),
        PuntoSeguro(nombre: "Centro de Apoyo Guadalajara", telefono: "3337654321", coordinate: CLLocationCoordinate2D(latitude: 20.6597, longitude: -103.3496))
    ]

    var body: some View {
        ZStack {
            MapViewRepresentable(
                region: $region,
                route: $route,
                destination: $destination,
                estadios: estadios,
                puntosSeguros: puntosSeguros,
                onTap: { coordinate in
                    destination = coordinate
                    if let origen = locationManager.userLocation?.coordinate {
                        calcularRuta(from: origen, to: coordinate, modo: modo)
                    }
                })
            .ignoresSafeArea()

            VStack {
                if let error = locationManager.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.red.opacity(0.8))
                        .cornerRadius(10)
                        .padding(.top, 50)
                        .transition(.move(edge: .top))
                }

                // Picker de modo de transporte
                Picker("Modo de transporte", selection: $modo) {
                    ForEach(ModoTransporte.allCases) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(14)
                .shadow(radius: 4)
                .padding(.horizontal)

                // Picker de idioma
                Picker("Idioma", selection: $idioma) {
                    ForEach(Idioma.allCases) { lang in
                        Text(lang.rawValue).tag(lang)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .background(.ultraThinMaterial)
                .cornerRadius(14)
                .shadow(radius: 4)
                .onChange(of: idioma) { _ in
                    if let destino = destination,
                       let origen = locationManager.userLocation?.coordinate {
                        calcularRuta(from: origen, to: destino, modo: modo)
                    }
                }

                Spacer()

                // Instrucciones del recorrido
                if !instrucciones.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(idioma == .espanol ? "🗺️ Instrucciones del recorrido" : "🗺️ Route Instructions")
                            .font(.headline)
                        ScrollView {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(instrucciones, id: \.self) { step in
                                    Text("• \(idioma == .espanol ? step : traducirPasoAlIngles(step))")
                                        .font(.callout)
                                }
                            }
                        }
                        .frame(maxHeight: 160)
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(15)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                }

                if let destino = destination {
                    HStack {
                        Button(action: {
                            if let origen = locationManager.userLocation?.coordinate {
                                calcularRuta(from: origen, to: destino, modo: modo)
                            }
                        }) {
                            Label(idioma == .espanol ? "Recalcular" : "Recalculate",
                                  systemImage: "arrow.triangle.2.circlepath")
                                .padding(8)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)

                        if !instrucciones.isEmpty {
                            Button(action: { hablarInstrucciones(instrucciones) }) {
                                Label(idioma == .espanol ? "Repetir voz" : "Repeat voice",
                                      systemImage: "speaker.wave.2.fill")
                                    .padding(8)
                            }
                            .buttonStyle(.bordered)

                            Button(action: { togglePausa() }) {
                                Label(isPaused ? (idioma == .espanol ? "Reanudar" : "Resume")
                                               : (idioma == .espanol ? "Pausar" : "Pause"),
                                      systemImage: isPaused ? "play.fill" : "pause.fill")
                                .padding(8)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .onAppear {
            locationManager.requestLocation()
        }
    }

    // MARK: - Funciones

    private func calcularRuta(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D, modo: ModoTransporte) {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: start))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: end))
        request.transportType = modo.mkType

        // 🌐 Forzar idioma del sistema de direcciones
        UserDefaults.standard.set([idioma.locale], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()

        let directions = MKDirections(request: request)
        directions.calculate { response, error in
            guard let route = response?.routes.first else {
                print("❌ Error calculando ruta: \(error?.localizedDescription ?? "desconocido")")
                return
            }

            DispatchQueue.main.async {
                self.route = route
                self.region = MKCoordinateRegion(route.polyline.boundingMapRect)
                self.instrucciones = route.steps.map { $0.instructions }.filter { !$0.isEmpty }
                hablarInstrucciones(instrucciones)
            }
        }
    }

    private func hablarInstrucciones(_ pasos: [String]) {
        synthesizer.stopSpeaking(at: .immediate)
        let languageCode = (idioma == .espanol) ? "es-MX" : "en-US"

        for (index, texto) in pasos.enumerated() {
            let textoHablar = (idioma == .espanol) ? texto : traducirPasoAlIngles(texto)
            let utterance = AVSpeechUtterance(string: textoHablar)
            utterance.voice = AVSpeechSynthesisVoice(language: languageCode)
            utterance.rate = 0.46
            utterance.preUtteranceDelay = index == 0 ? 0 : 0.4
            synthesizer.speak(utterance)
        }
    }

    private func traducirPasoAlIngles(_ texto: String) -> String {
        switch texto {
        case _ where texto.contains("Gira a la derecha"):
            return "Turn right"
        case _ where texto.contains("Gira a la izquierda"):
            return "Turn left"
        case _ where texto.contains("Sigue derecho"):
            return "Go straight ahead"
        case _ where texto.contains("Has llegado"):
            return "You have arrived at your destination"
        case _ where texto.contains("mantente a la izquierda"):
            return "Keep left"
        case _ where texto.contains("mantente a la derecha"):
            return "Keep right"
        default:
            return texto
        }
    }

    private func togglePausa() {
        if synthesizer.isSpeaking {
            if isPaused {
                synthesizer.continueSpeaking()
            } else {
                synthesizer.pauseSpeaking(at: .word)
            }
            isPaused.toggle()
        }
    }
}

// MARK: - Mapa
struct MapViewRepresentable: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    @Binding var route: MKRoute?
    @Binding var destination: CLLocationCoordinate2D?

    var estadios: [Estadio]
    var puntosSeguros: [PuntoSeguro]
    var onTap: (CLLocationCoordinate2D) -> Void

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.mapType = .mutedStandard
        mapView.pointOfInterestFilter = .excludingAll
        mapView.setRegion(region, animated: false)

        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        mapView.addGestureRecognizer(tapGesture)
        return mapView
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {
        uiView.setRegion(region, animated: true)
        uiView.removeOverlays(uiView.overlays)
        uiView.removeAnnotations(uiView.annotations)

        if let destination = destination {
            let annotation = MKPointAnnotation()
            annotation.coordinate = destination
            annotation.title = "Destino elegido"
            uiView.addAnnotation(annotation)
        }

        for estadio in estadios {
            let annotation = MKPointAnnotation()
            annotation.coordinate = estadio.coordinate
            annotation.title = estadio.nombre
            annotation.subtitle = estadio.ciudad
            uiView.addAnnotation(annotation)
        }

        for punto in puntosSeguros {
            let annotation = MKPointAnnotation()
            annotation.coordinate = punto.coordinate
            annotation.title = punto.nombre
            annotation.subtitle = "Tel: \(punto.telefono)"
            uiView.addAnnotation(annotation)
        }

        if let route = route {
            uiView.addOverlay(route.polyline)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onTap: onTap)
    }

    class Coordinator: NSObject, MKMapViewDelegate {
        var onTap: (CLLocationCoordinate2D) -> Void

        init(onTap: @escaping (CLLocationCoordinate2D) -> Void) {
            self.onTap = onTap
        }

        @objc func handleTap(_ gestureRecognizer: UITapGestureRecognizer) {
            let mapView = gestureRecognizer.view as! MKMapView
            let location = gestureRecognizer.location(in: mapView)
            let coordinate = mapView.convert(location, toCoordinateFrom: mapView)
            onTap(coordinate)
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = UIColor.systemBlue.withAlphaComponent(0.8)
                renderer.lineWidth = 6
                return renderer
            }
            return MKOverlayRenderer()
        }
    }
}

#Preview {
    MapaView()
}

