import SwiftUI
import CoreData
import Foundation


struct ContactoEmergenciaModel: Identifiable {
    var id = UUID()
    var nombreFamiliar: String = ""
    var parentesco: String = ""
    var telefono: String = ""
}


struct RegistroView: View {
    
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    
    @State private var nombre = ""
    @State private var apellidoPaterno = ""
    @State private var apellidoMaterno = ""
    @State private var correo = ""
    @State private var password = ""
    @State private var telefono = ""
    @State private var curp = ""
    
    
    @State private var contactosEmergencia: [ContactoEmergenciaModel] = [ContactoEmergenciaModel()]
    
    
    @State private var mensaje = ""
    @State private var mostrarAlerta = false
    
    var body: some View {
        ZStack {
            
            Image("fondoRegistro")
                .resizable()
                .ignoresSafeArea()
                .frame(height: 763)
            
            
            HStack {
                Image("mujerRegistro")
                    .resizable()
                    .ignoresSafeArea()
                    .frame(width: 237, height: 290)
                    .offset(x: 190, y: -237)
                
                Image("registro")
                    .resizable()
                    .ignoresSafeArea()
                    .frame(width: 200, height: 290)
                    .offset(x: -210, y: -227)
            }
            
            
            let panelWidth: CGFloat  = 450
            let panelHeight: CGFloat = 550
            
            ZStack {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 10) {
                        Text("Datos personales")
                            .font(.custom("fifawelcome", size: 30))
                            .foregroundColor(.white)
                        
                        
                        campoTexto("Nombre", texto: $nombre, sfIcon: "person")
                        campoTexto("Apellido Paterno", texto: $apellidoPaterno, sfIcon: "textformat.abc")
                        campoTexto("Apellido Materno", texto: $apellidoMaterno, sfIcon: "textformat.abc")
                        campoTexto("Correo", texto: $correo, sfIcon: "envelope", keyboard: .emailAddress)
                        campoTexto("Contraseña", texto: $password, sfIcon: "lock.fill", secure: true)
                        campoTexto("Teléfono", texto: $telefono, sfIcon: "phone.fill", keyboard: .numberPad)
                        campoTexto("CURP", texto: $curp, sfIcon: "creditcard", keyboard: .default)
                            .textInputAutocapitalization(.characters)
                            .onChange(of: curp) { curp = curp.uppercased() }
                        
                        Group {
                            Text("Contactos de emergencia")
                                .font(.custom("fifawelcome", size: 26))
                                .foregroundColor(.white)
                                .padding(.top, 8)
                            
                            ForEach($contactosEmergencia.indices, id: \.self) { index in
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Contacto \(index+1)")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    campoTexto("Nombre del familiar",
                                               texto: $contactosEmergencia[index].nombreFamiliar,
                                               sfIcon: "person.fill")
                                    
                                    campoTexto("Parentesco",
                                               texto: $contactosEmergencia[index].parentesco,
                                               sfIcon: "person.2")
                                    
                                    campoTexto("Teléfono",
                                               texto: $contactosEmergencia[index].telefono,
                                               sfIcon: "phone.fill",
                                               keyboard: .numberPad)
                                    
                                    if contactosEmergencia.count > 1 {
                                        Button(role: .destructive) {
                                            contactosEmergencia.remove(at: index)
                                        } label: {
                                            Label("Eliminar contacto", systemImage: "trash")
                                                .font(.subheadline.bold())
                                        }
                                        .tint(.red)
                                    }
                                }
                                .padding(.vertical, 6)
                            }
                            
                            Button {
                                contactosEmergencia.append(ContactoEmergenciaModel())
                            } label: {
                                Label("Agregar contacto", systemImage: "plus.circle")
                                    .foregroundColor(.white)
                                    .padding(.vertical, 8)
                            }
                        }
                        
                        
                        Button(action: registrarUsuario) {
                            Text("Registrar usuario")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .frame(maxWidth: 200)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.25))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.white.opacity(0.6), lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .foregroundColor(.white)
                                .padding(.top, 6)
                        }
                        
                        Spacer(minLength: 24)
                    }
                    .frame(maxWidth: 400)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 24)
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
            .frame(width: panelWidth, height: panelHeight)
            .offset(y: 20)
            .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
            .overlay(
                Image("glass")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 450, height: 550)
                    .allowsHitTesting(false)
            )
            .offset(y: 165)
        }
        .alert("Resultado", isPresented: $mostrarAlerta) {
            Button("OK", role: .cancel) {
                if mensaje.hasPrefix("✅") {
                    dismiss()
                }
            }
        } message: {
            Text(mensaje)
        }
    }
    
    private func registrarUsuario() {
        // 🔹 Validar campos personales obligatorios
        guard !nombre.isEmpty,
              !apellidoPaterno.isEmpty,
              !apellidoMaterno.isEmpty,
              !correo.isEmpty,
              !password.isEmpty,
              !telefono.isEmpty,
              !curp.isEmpty else {
            mensaje = "⚠️ Completa todos los campos personales."
            mostrarAlerta = true
            return
        }
        
        // 🔹 Validar correo electrónico
        guard correo.contains("@"), correo.contains(".") else {
            mensaje = "📧 Ingresa un correo electrónico válido."
            mostrarAlerta = true
            return
        }
        
        // 🔹 Validar teléfono: solo números y 10 dígitos
        let telefonoValido = telefono.trimmingCharacters(in: .whitespaces)
        let soloNumeros = telefonoValido.allSatisfy({ $0.isNumber })
        guard soloNumeros && telefonoValido.count == 10 else {
            mensaje = "📱 El número de teléfono debe tener exactamente 10 dígitos numéricos."
            mostrarAlerta = true
            return
        }
        
        // 🔹 Validar contraseña: mínimo 8 caracteres y al menos 1 número
        let tieneNumero = password.rangeOfCharacter(from: .decimalDigits) != nil
        guard password.count >= 8 && tieneNumero else {
            mensaje = "🔒 La contraseña debe tener al menos 8 caracteres y un número."
            mostrarAlerta = true
            return
        }
        
        // 🔹 Filtrar contactos válidos (los que tienen todos los campos llenos)
        let contactosValidos = contactosEmergencia.filter {
            !$0.nombreFamiliar.isEmpty && !$0.parentesco.isEmpty && !$0.telefono.isEmpty
        }
        
        // 🔹 Verificar si hay alguno con datos incompletos
        let contactosIncompletos = contactosEmergencia.contains {
            (!$0.nombreFamiliar.isEmpty || !$0.parentesco.isEmpty || !$0.telefono.isEmpty) &&
            ($0.nombreFamiliar.isEmpty || $0.parentesco.isEmpty || $0.telefono.isEmpty)
        }
        
        if contactosIncompletos {
            mensaje = "⚠️ Completa los datos de los contactos que comenzaste a llenar o elimínalos."
            mostrarAlerta = true
            return
        }
        
        // 🔹 Registrar usuario
        let repo = UsuarioRepository(context: context)
        do {
            try repo.registrarUsuario(
                nombre: nombre,
                apellidoPaterno: apellidoPaterno,
                apellidoMaterno: apellidoMaterno,
                curp: curp,
                correo: correo,
                password: password,
                telefono: telefono,
                contactos: contactosValidos // Solo guarda los completos
            )
            mensaje = "✅ Usuario registrado correctamente."
            mostrarAlerta = true
        } catch {
            mensaje = "❌ Error al registrar usuario: \(error.localizedDescription)"
            mostrarAlerta = true
        }
    }
}



private func campoTexto(
    _ placeholder: String,
    texto: Binding<String>,
    sfIcon: String? = nil,
    assetIcon: String? = nil,
    keyboard: UIKeyboardType = .default,
    secure: Bool = false
) -> some View {
    HStack(spacing: 10) {
        if let asset = assetIcon {
            Image(asset)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
        } else if let sf = sfIcon {
            Image(systemName: sf)
                .imageScale(.medium)
        }

        Group {
            if secure {
                SecureField(placeholder, text: texto)
            } else {
                TextField(placeholder, text: texto)
            }
        }
        .keyboardType(keyboard)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled(true)
        .font(.system(size: 20, weight: .medium, design: .rounded))
    }
    .foregroundColor(.white)
    .padding(.horizontal, 12)
    .padding(.vertical, 10)
    .background(
        RoundedRectangle(cornerRadius: 14)
            .fill(Color.white.opacity(0.15))
    )
    .overlay(
        RoundedRectangle(cornerRadius: 14)
            .stroke(Color.white.opacity(0.35), lineWidth: 1)
    )
    .frame(maxWidth: 305, alignment: .leading)
}


#Preview {
  
    RegistroView().environment(\.managedObjectContext, NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType))
}

