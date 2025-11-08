import SwiftUI
import RealityKit

struct Stadium3DView: View {
    let stadium: Stadium

    @State private var stadiumEntity: RealityKit.Entity?
    @State private var stadiumAnchor: AnchorEntity?
    @State private var rotationAngle: Float = 0
    @State private var stadiumScale: Float // escala actual acumulada

    init(stadium: Stadium) {
        self.stadium = stadium
        _stadiumScale = State(initialValue: stadium.scale3D) // Inicializamos con la escala del estadio
    }

    var body: some View {
        RealityView { content in
            do {
                let stadium3D = try RealityKit.Entity.load(named: stadium.modelName)
                stadium3D.scale = SIMD3(repeating: stadiumScale)
                
                let anchor = AnchorEntity(world: stadium.position3D)
                anchor.addChild(stadium3D)
                content.add(anchor)
                
                stadiumEntity = stadium3D
                stadiumAnchor = anchor
                
                // Ángulo inicial fijo
                stadiumAnchor?.transform.rotation = simd_quatf(angle: stadium.initialAngleY, axis: [0,1,0])
                
            } catch {
                print("⚠️ Error cargando modelo \(stadium.modelName).usdz:", error)
            }
        }
        .frame(height: 300)
        .cornerRadius(12)
        .gesture(
            DragGesture()
                .onChanged { value in
                    let deltaX = Float(value.translation.width) * 0.003
                    rotationAngle += deltaX
                    stadiumAnchor?.transform.rotation = simd_quatf(angle: rotationAngle, axis: [0,1,0])
                }
        )
        .gesture(
            MagnificationGesture()
                .onChanged { scale in
                    stadiumEntity?.scale = SIMD3(repeating: stadiumScale * Float(scale))
                }
                .onEnded { scale in
                    stadiumScale *= Float(scale) // acumulamos el cambio
                }
        )
    }
}
