
import SwiftUI
import CoreData

struct PostalView: View {
    @Binding var selectedImage: UIImage?
    @Binding var showImagePicker: Bool
    @Binding var showSourceMenu: Bool
    @Binding var imageSource: UIImagePickerController.SourceType
    
    @State private var presentPickerDirectly = false
    @State private var showSavedAlert = false // Para mostrar confirmación
    
    @FetchRequest(
        sortDescriptors: [],
        animation: .default
    ) private var usuarios: FetchedResults<Usuario>
    
    var body: some View {
        ZStack {
            // Fondo
            Image("fondoPostal")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                // Título
                Text("Tu Postal")
                    .font(.custom("fifawelcome", size: 50))
                    .foregroundColor(.white)
                
                // ZStack principal de la postal
                ZStack {
                    // Postal base
                    Image("postal_base")
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(20)
                        .shadow(radius: 6)
                        .frame(maxWidth: .infinity, maxHeight: 400)
                    
                    // Foto del usuario
                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 180, height: 150)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white, lineWidth: 4))
                            .shadow(radius: 5)
                            .position(x: 235, y: 175)
                        
                        // Nombre del usuario
                        if let usuario = usuarios.first {
                            Text(usuario.nombre ?? "")
                                .multilineTextAlignment(.center)
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(.black)
                                .position(x: 235, y: 275)
                        }
                    } else {
                        // Si no hay foto
                        VStack {
                            Image(systemName: "person.crop.circle.badge.plus")
                                .font(.system(size: 50))
                                .foregroundColor(.gray.opacity(0.7))
                            Text("Aún no agregas una foto")
                                .foregroundColor(.gray)
                                .font(.system(size: 18))
                        }
                        .position(x: 180, y: 180)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: 400)
                
                // Botón para agregar foto
                Button {
                    showSourceMenu = true
                } label: {
                    Label("Agregar mi foto", systemImage: "camera.fill")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing))
                        .foregroundColor(.white)
                        .cornerRadius(18)
                        .shadow(color: .orange.opacity(0.5), radius: 6, x: 0, y: 3)
                        .scaleEffect(1.05)
                        .padding(.horizontal, 40)
                }
                .confirmationDialog("Seleccionar foto", isPresented: $showSourceMenu) {
                    Button("📸 Tomar foto") {
                        imageSource = .camera
                        presentPickerDirectly = true
                    }
                    Button("🖼️ Elegir de galería") {
                        imageSource = .photoLibrary
                        presentPickerDirectly = true
                    }
                    Button("Cancelar", role: .cancel) {}
                }
                
                // 🔹 Botón para guardar en galería
                Button {
                    guardarPostalEnGaleria()
                } label: {
                    Label("Guardar en galería", systemImage: "square.and.arrow.down")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
                        .foregroundColor(.white)
                        .cornerRadius(18)
                        .shadow(color: .purple.opacity(0.5), radius: 6, x: 0, y: 3)
                        .scaleEffect(1.05)
                        .padding(.horizontal, 40)
                }
                .alert("✅ Postal guardada en tu galería", isPresented: $showSavedAlert) {
                    Button("OK", role: .cancel) {}
                }
            }
            .padding()
            .sheet(isPresented: $presentPickerDirectly) {
                ImagePicker(image: $selectedImage, sourceType: imageSource)
            }
        }
    }
    
    // MARK: - Función para guardar la postal
    private func guardarPostalEnGaleria() {
        // Renderizamos solo la postal (sin el fondo de la pantalla)
        let renderer = ImageRenderer(content:
            ZStack {
                Image("postal_base")
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(20)
                    .frame(width: 360, height: 420)
                
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 180, height: 150)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white, lineWidth: 4))
                        .shadow(radius: 5)
                        .position(x: 235, y: 175)
                }
                
                if let usuario = usuarios.first {
                    Text(usuario.nombre ?? "")
                        .multilineTextAlignment(.center)
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.black)
                        .position(x: 235, y: 275)
                }
            }
            .frame(width: 360, height: 420)
        )
        
        // Convertir en UIImage y guardar
        if let uiImage = renderer.uiImage {
            UIImageWriteToSavedPhotosAlbum(uiImage, nil, nil, nil)
            showSavedAlert = true
            print("✅ Postal guardada en la galería")
        } else {
            print("❌ Error al generar imagen")
        }
    }
}
