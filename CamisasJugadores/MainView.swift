// MARK: - MainView
import SwiftUI

struct MainView: View {
    @State private var showCamera = false
    @State private var image: UIImage?
    @State private var jugador: Player?
    @State private var bioText: String = "📸 Toca abrir cámara"

    var body: some View {
        ZStack{
        
            Image("fondoPlayers")
                           .resizable()
                           .scaledToFill()
                           .ignoresSafeArea()

            
            VStack(spacing: 30) {
                
                Text("Escanea la playera")
                    .bold()
                    .font(.largeTitle)
                    .foregroundStyle(Color.white)
                
                if let img = image {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 200)
                        .cornerRadius(12)
                        
                }

              
                ScrollView {
                    VStack(spacing: 8) {
                        if let jugador = jugador {
                            Text(jugador.nombre)
                                .font(.title.bold())
                            
                            Text("#\(jugador.numero) — \(jugador.posicion)")
                                .foregroundColor(.secondary)
                            
                            Text(.init(bioText)) // ← interpreta Markdown y muestra negritas reales
                                .multilineTextAlignment(.center)
                        } else {
                            Text(.init(bioText))
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                }

                .frame(maxHeight: 400)
                .background(.ultraThinMaterial)
                .cornerRadius(16)
                .padding(.horizontal)

                // Botón abrir cámara
                Button("📷 Abrir Cámara") {
                    showCamera = true
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .sheet(isPresented: $showCamera) {
                CameraPlayerView { image, jugador, bio in
                    self.image = image
                    self.jugador = jugador
                    self.bioText = bio
                    self.showCamera = false
                } onError: { error in
                    self.image = nil
                    self.jugador = nil
                    self.bioText = error
                    self.showCamera = false
                }
            }
        }
    
    }
}
