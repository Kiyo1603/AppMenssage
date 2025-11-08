import SwiftUI
import CoreData

struct ContentView: View {
    @AppStorage("usuarioActivo") var usuarioActivo: String = ""

    var body: some View {
        if usuarioActivo.isEmpty {
            LoginView()
        } else {
            InicioView(usuario: usuarioActivo)
        }
    }
}

struct InicioView: View {
    @AppStorage("usuarioActivo") var usuarioActivo: String = ""
    let usuario: String

    @State private var showEmergencyView = false
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showSourceMenu = false
    @State private var imageSource: UIImagePickerController.SourceType = .photoLibrary
    
    @Environment(\.managedObjectContext) private var context
        
    // Cargamos los usuarios desde CoreData
    @FetchRequest(
        entity: Usuario.entity(),
        sortDescriptors: []
    ) var usuarios: FetchedResults<Usuario>
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fondo
                Image("fondoMorado")
                    .resizable()
                    .ignoresSafeArea()
                    .frame(height: 763)
                
                // Botones de perfil y cerrar sesión
                HStack(spacing: 5) {
                    // ✅ Solo muestra el botón de ajustes del usuario activo
                    if let usuarioActual = usuarios.first(where: { $0.correo == usuarioActivo }) {
                        NavigationLink {
                            ActualizarPerfilView(usuario: usuarioActual)
                        } label: {
                            Image("ajustes")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 25, height: 25)
                                .padding()
                        }
                    }
                    
                    // 🔴 Botón de cerrar sesión
                    Button {
                        usuarioActivo = "" // Limpia el usuario activo y regresa al LoginView
                    } label: {
                        Image(systemName: "power")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 25)
                            .foregroundColor(.red)
                            .padding(2)
                    }
                }
                .glassEffect()
                .padding(.top, 120)
                .padding(.trailing, 280)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                
                // Imágenes decorativas
                Image("mujer 1")
                    .resizable()
                    .frame(width: 256, height: 419)
                    .offset(x: 68, y: -200)
                    .allowsHitTesting(false)

                Image("titulo")
                    .resizable()
                    .frame(width: 180, height: 280)
                    .offset(x: -100, y: -250)
                    .allowsHitTesting(false)

                Image("logofifa")
                    .resizable()
                    .frame(width: 126, height: 137)
                    .offset(x: -110, y: -70)
                    .allowsHitTesting(false)

                // Scroll con contenido principal
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 16) {
                        HStack(spacing: -190) {
                            NavigationLink { MainView() } label: {
                                Image("player 1")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 350, height: 200)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .offset(x: -20, y: -34)
                            
                            NavigationLink { StadiumListView(stadiums: stadiums) } label: {
                                Image("FanTour")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 350, height: 270)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        
                        HStack(spacing: -190) {
                            NavigationLink { MapaView() } label: {
                                Image("world")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 350, height: 260)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .offset(x: -20, y: -80)
                            
                            NavigationLink {
                                PostalView(
                                    selectedImage: $selectedImage,
                                    showImagePicker: $showImagePicker,
                                    showSourceMenu: $showSourceMenu,
                                    imageSource: $imageSource
                                )
                            } label: {
                                Image("legend")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 350, height: 215)
                                    .contentShape(Rectangle())
                            }
                            .offset(x: -6, y: -30)
                            .buttonStyle(.plain)
                            
                            NavigationLink { ChatView()} label: {
                                Image("FanTour")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 350, height: 270)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(width: 350, height: 296)
                .offset(y: 155)

                // Botón de emergencia
                .overlay(alignment: .top) {
                    Button {
                        showEmergencyView = true
                    } label: {
                        Image("botonAlarma")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 70, height: 70)
                            .padding()
                    }
                    .buttonStyle(.plain)
                    .buttonStyle(.glass)
                    .glassEffect()
                    .padding(.top, 455)
                    .padding(-3)
                }
            }
            .sheet(isPresented: $showEmergencyView) {
                EmergencyView()
            }
        }
    }
}

#Preview {
   InicioView(usuario: "demo@correo.com")
}
