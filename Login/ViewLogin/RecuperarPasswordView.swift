import SwiftUI
import CoreData

struct RecuperarPasswordView: View {
    @Environment(\.managedObjectContext) private var context
    var onClose: (() -> Void)? = nil
    
    @State private var username = ""
    @State private var newPassword = ""
    @State private var mensaje = ""
    @State private var mostrarAlerta = false
    
    private let radius: CGFloat = 24
    
    var body: some View {
        VStack(spacing: 5) {
            header
            fields
            actions
            Spacer(minLength: 6)
        }
        .background(CardBackground(radius: radius))
        .frame(maxWidth: 280, maxHeight: 0) 
        .offset(y: -70)
        .alert("Resultado", isPresented: $mostrarAlerta) {
            Button("OK", role: .cancel) {
                if mensaje.hasPrefix("✅") { onClose?() }
            }
        } message: {
            Text(mensaje)
        }
    }
    
    private var header: some View {
        VStack(spacing: 5) {
            Capsule()
                .frame(width: 45, height: 5)
                .opacity(0.25)
                .padding(.top, 8)
                .offset(y: 30)
            
            Text("Recuperar contraseña")
                .font(.custom("fifawelcome", size: 30))
                .foregroundColor(.white)
                .offset(y: 25)
            
            Text("Escribe tu correo y tu nueva contraseña.")
                .font(.custom("fifawelcome", size: 15))
                .multilineTextAlignment(.center)
                .foregroundColor(.white.opacity(0.9))
                .padding(.horizontal, 12)
                .offset(y: 25)
        }
    }
    
    private var fields: some View {
        VStack(spacing: 8) {
            Image("contraseñaNueva")
                .resizable()
                .scaledToFill()
                .frame(width: 50, height: 95)
                .offset(x: 10, y: 10)
            
            TextField("Correo electrónico", text: $username)
                .textFieldStyle(.plain)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .keyboardType(.emailAddress)
                .padding(12)
                .frame(maxWidth: .infinity)
                .offset(x: 10, y: -75)
            
            Image("contraseñaNueva")
                .resizable()
                .scaledToFill()
                .frame(width: 50, height: 95)
                .offset(x: 10, y: -80)
            
            SecureField("Nueva contraseña (min. 6)", text: $newPassword)
                .textFieldStyle(.plain)
                .padding(12)
                .frame(maxWidth: .infinity)
                .offset(x: 10, y: -160)
        }
    }
    
    private var actions: some View {
        VStack(spacing: 10) {
            ZStack {
                Button {
                    actualizarPassword()
                } label: {
                    Image("contraseñaNueva")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 75)
                        .contentShape(Rectangle())
                }
                
                Text("Actualizar")
                    .font(.custom("fifawelcome", size: 22))
                    .foregroundColor(.white)
                    .shadow(radius: 1)
                    .allowsHitTesting(false)
            }
            .frame(width: 90, height: 75)
            .offset(x: 10, y: -160)
            
            ZStack {
                Button {
                    onClose?()
                } label: {
                    Image("contraseñaNueva")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 75)
                        .contentShape(Rectangle())
                }
                Text("Cancelar")
                    .font(.custom("fifawelcome", size: 20))
                    .foregroundColor(.white)
                    .allowsHitTesting(false)
            }
            .frame(width: 90, height: 75)
            .offset(x: 10, y: -190)
        }
    }
    
   
    private func actualizarPassword() {
        let repository = UsuarioRepository(context: context)
        
        guard !username.isEmpty, !newPassword.isEmpty else {
            mensaje = "⚠️ Completa todos los campos"
            mostrarAlerta = true
            return
        }
        guard newPassword.count >= 6 else {
            mensaje = "⚠️ La nueva contraseña debe tener al menos 6 caracteres"
            mostrarAlerta = true
            return
        }
        if repository.actualizarPassword(correo: username, newPassword: newPassword) {
            mensaje = "✅ Contraseña actualizada correctamente"
            mostrarAlerta = true
        } else {
            mensaje = "❌ Usuario no encontrado"
            mostrarAlerta = true
        }
    }
}

private struct CardBackground: View {
    let radius: CGFloat
    var body: some View {
        ZStack {
            Image("fondoRecuperar")
                .resizable()
                .scaledToFill()
                .overlay(Color.white.opacity(0.10))
                .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .frame(height: 320)
        .offset(y: -90)
        .shadow(color: .black.opacity(0.25), radius: 20, x: 0, y: 12)
    }
}

#Preview {
    RecuperarPasswordView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
        .padding()
}
