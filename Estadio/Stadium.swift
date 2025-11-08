import SwiftUI
import MapKit
import RealityKit

struct Stadium: Identifiable {
    let id: Int
    let name: String
    let city: String
    let description: String
    let latitude: Double
    let longitude: Double
    let modelName: String   // Nombre del archivo .usdz

    var initialAngleX: Float = 0.0
    // Ajustes opcionales para el modelo 3D
    var initialAngleY: Float = 0.0
    var scale3D: Float = 0.005
    var position3D: SIMD3<Float> = SIMD3(0, -1.3, -2.0)
    
    var history: String? = nil

    var locationCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var coordinateRegion: MKCoordinateRegion {
        MKCoordinateRegion(
            center: locationCoordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    }
}

