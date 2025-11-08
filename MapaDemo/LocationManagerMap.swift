//
//  LocationManager.swift
//  MapaDemo
//
//  Created by Itzel Santiago on 28/09/25.

import Foundation
import CoreLocation
import Combine

@MainActor
final class LocationManagerMap: NSObject, ObservableObject, CLLocationManagerDelegate {
    // 📍 Publicaciones que podrás observar desde SwiftUI
    @Published var userLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var preciseLocationEnabled = false
    @Published var errorMessage: String?
    
    private let manager = CLLocationManager()
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 10  // metros de cambio mínimo antes de actualizar
        checkAuthorizationStatus()
    }
    
    // 🔐 Solicita permiso con precisión
    func requestLocation() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else if manager.authorizationStatus == .authorizedWhenInUse {
            // En iOS 17 puedes solicitar precisión temporal
            if #available(iOS 14.0, *) {
                manager.requestTemporaryFullAccuracyAuthorization(withPurposeKey: "PreciseLocation") { [weak self] _ in
                    self?.preciseLocationEnabled = self?.manager.accuracyAuthorization == .fullAccuracy
                    self?.manager.startUpdatingLocation()
                }
            } else {
                manager.startUpdatingLocation()
            }
        } else {
            manager.startUpdatingLocation()
        }
    }
    
    // 🚀 Revisa y actualiza estado de autorización
    private func checkAuthorizationStatus() {
        let status = manager.authorizationStatus
        authorizationStatus = status
        
        switch status {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.startUpdatingLocation()
        case .denied:
            errorMessage = "La ubicación está desactivada. Actívala en Configuración → Privacidad → Localización."
        case .restricted:
            errorMessage = "La ubicación está restringida. Verifica los permisos de tu dispositivo."
        default:
            break
        }
    }
    
    // MARK: - Delegados
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        checkAuthorizationStatus()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.last {
            userLocation = location
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        errorMessage = "❌ Error obteniendo ubicación: \(error.localizedDescription)"
        print(errorMessage ?? "")
    }
}
