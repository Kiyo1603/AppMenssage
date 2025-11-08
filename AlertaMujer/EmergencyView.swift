import SwiftUI
import CoreLocation
import AudioToolbox
import CoreData
import MessageUI

struct EmergencyView: View {
    @Environment(\.managedObjectContext) private var context
    @AppStorage("usuarioActivo") private var usuarioActivo: String = ""
    
    @StateObject private var locationManager = LocationManager()
    @State private var sirenOn = false
    @State private var showMessageComposer = false
    @State private var emergencyContacts: [String] = []
    
    var body: some View {
        ZStack {
           
            Image("fondoEmergencia")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Text("🚨 Emergencia 🚨")
                    .font(.custom("fifawelcome", size: 45))
                    .foregroundColor(.white)
                    .shadow(radius: 4)

                HStack(spacing: 8) {
                    
                    Text("Activar Sirena")
                        .font(.custom("fifawelcome", size: 25))
                        .foregroundStyle(.white)
                    
                    Toggle("", isOn: $sirenOn)
                        .labelsHidden()
                        .toggleStyle(SwitchToggleStyle(tint: .red))
                        .scaleEffect(0.95) 

                   
                }
                .onChange(of: sirenOn) { _, value in
                    if value {
                        AudioManager.playEmergencySound()
                        startVibration()
                    } else {
                        AudioManager.stopEmergencySound()
                        stopVibration()
                    }
                }
                
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
            

             
                Button(action: { showMessageComposer = true }) {
                    Text("📩 Enviar Mensaje de Emergencia")
                        .font(.custom("fifawelcome", size: 25))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .padding(.horizontal, 4)
                        .foregroundStyle(.white)
                        .background(
                            ZStack {
                                Image("emergencia")
                                    .resizable()
                                    .scaledToFill()
                            }
                        )
                }
                .buttonStyle(.plain)


               
                Button {
                    if let url = URL(string: "tel://911") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Text("📞 Llamar al 911")
                        .font(.custom("fifawelcome", size: 25))
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(.white)
                        .background(
                            ZStack {
                                Image("emergencia")
                                    .resizable()
                                    .scaledToFill()
                            }
                        )
                }
                
              
            }.offset(y:-110)
        }
        .onAppear {
            locationManager.requestLocation()
            cargarContactos()
        }
        .sheet(isPresented: $showMessageComposer) {
            MessageComposer(
                recipients: emergencyContacts,
                message: emergencyMessage()
            )
        }
    }

    // MARK: - Cargar contactos del usuario activo
    private func cargarContactos() {
        guard !usuarioActivo.isEmpty else { return }
        let repo = UsuarioRepository(context: context)
        if let usuario = repo.obtenerUsuario(correo: usuarioActivo) {
            let contactos = repo.obtenerContactosDe(usuario: usuario)
            emergencyContacts = contactos
                .compactMap { $0.telefono?.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        } else {
            emergencyContacts = []
        }
    }

    // MARK: - Mensaje de emergencia
    private func emergencyMessage() -> String {
        var message = "🚨 ¡EMERGENCIA! Necesito ayuda de inmediato."
        if let location = locationManager.userLocation {
            message += "\n📍 Mi ubicación: https://maps.apple.com/?ll=\(location.latitude),\(location.longitude)"
        } else {
            message += "\n📍 Ubicación no disponible."
        }
        return message
    }

    // MARK: - Vibración
    private func startVibration() { AudioServicesPlaySystemSound(kSystemSoundID_Vibrate) }
    private func stopVibration() { }
}

#Preview {
    EmergencyView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
