import SwiftUI
import CoreData

struct LoginView: View {
    
    @Environment(\.managedObjectContext) private var context
    @AppStorage("usuarioActivo") var usuarioActivo: String = ""

    @State private var correo: String = ""
    @State private var password: String = ""
    @State private var mensaje = ""
    @State private var mostrarAlerta = false

    @State private var mostrarRegistro = false
    @State private var mostrarPrincipal = false
    @State private var mostrarRecuperar = false

    // Campos inválidos (para mostrar bordes rojos)
    @State private var campoCorreoInvalido = false
    @State private var campoPasswordInvalido = false

    var body: some View {
        NavigationStack {
            ZStack {
                
                Image("FondoLogin")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .frame(height: 763)

                Image("iniciar")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 256, height: 419)
                    .offset(x: -30, y: -350)
                    .allowsHitTesting(false)

                Image("sesion")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 419)
                    .offset(x: 70, y: -280)
                    .allowsHitTesting(false)

                Image("imgLogin")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 320, height: 650)
                    .offset(x: -35, y: -220)
                    .allowsHitTesting(false)

                Image("componente")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 380, height: 27)
                    .offset(y: 220)

                VStack {
                    Image("componenteUsuario")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 95)
                        .offset(y: 210)

                    campoLoginPlano(
                        placeholder: "Correo electrónico",
                        text: $correo,
                        sfIcon: "person.fill",
                        keyboard: .emailAddress,
                        secure: false,
                        invalido: campoCorreoInvalido
                    )
                    .frame(width: 305)
                    .offset(x: 10, y: 134)

                    
                    Image("componenteContraseña")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 105)
                        .offset(y: 135)

                    campoLoginPlano(
                        placeholder: "Contraseña",
                        text: $password,
                        sfIcon: "lock.fill",
                        keyboard: .default,
                        secure: true,
                        invalido: campoPasswordInvalido
                    )
                    .frame(width: 305)
                    .offset(x: 10, y: 59)
                }
                .frame(width: 380, height: 257)

                // Botones inferiores
                .overlay(alignment: .bottom) {
                    VStack(spacing: 12) {

                        Button {
                            iniciarSesion()
                        } label: {
                            ZStack {
                                Image("componenteIngresar")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 100)
                                    .opacity(camposCompletos ? 1 : 0.6)

                                Text("Ingresar")
                                    .font(.custom("fifawelcome", size: 45))
                                    .foregroundColor(.white)
                                    .shadow(radius: 4)
                                    .offset(y: -5)
                            }
                            .contentShape(Capsule())
                        }
                        .offset(y: 330)
                        .disabled(!camposCompletos)
                        .accessibilityLabel("Ingresar")

                        Button {
                            mostrarRegistro = true
                        } label: {
                            Text("¿No tienes cuenta? Regístrate")
                                .font(.custom("fifawelcome", size: 25))
                                .foregroundColor(.white)
                        }
                        .offset(y: 305)

                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                mostrarRecuperar = true
                            }
                        } label: {
                            Text("¿Olvidaste tu contraseña?")
                                .font(.custom("fifawelcome", size: 25))
                                .foregroundColor(.white)
                        }
                        .offset(y: 290)
                    }
                    .padding(.bottom, 40)
                }
            }
           
            .alert(isPresented: $mostrarAlerta) {
                Alert(title: Text("Atención"),
                      message: Text(mensaje),
                      dismissButton: .default(Text("OK")))
            }
            .fullScreenCover(isPresented: $mostrarPrincipal) {
               ContentView()
                    .environment(\.managedObjectContext, context)
            }
            .fullScreenCover(isPresented: $mostrarRegistro) {
                RegistroView()
                    .environment(\.managedObjectContext, context)
            }
            .onAppear {
                if !usuarioActivo.isEmpty {
                    mostrarPrincipal = true
                }
            }
        
            .overlay {
                if mostrarRecuperar {
                    Color.black.opacity(0.45)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut) { mostrarRecuperar = false }
                        }
                        .zIndex(1)

                    RecuperarPasswordView(onClose: {
                        withAnimation(.easeInOut) { mostrarRecuperar = false }
                    })
                    .environment(\.managedObjectContext, context)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(2)
                }
            }
        }
    }

    // MARK: - Validación de campos
    private var camposCompletos: Bool {
        !correo.isEmpty && !password.isEmpty
    }

    // MARK: - Lógica de inicio de sesión
    private func iniciarSesion() {
        let repository = UsuarioRepository(context: context)
        
        campoCorreoInvalido = correo.isEmpty
        campoPasswordInvalido = password.isEmpty

        guard !correo.isEmpty, !password.isEmpty else {
            mensaje = "⚠️ Debes llenar todos los campos."
            mostrarAlerta = true
            return
        }

        guard correo.contains("@") && correo.contains(".") else {
            campoCorreoInvalido = true
            mensaje = "📧 El formato del correo no es válido."
            mostrarAlerta = true
            return
        }

        guard validarPassword(password) else {
            campoPasswordInvalido = true
            mensaje = "🔒 La contraseña debe tener al menos 8 caracteres, una letra y un número."
            mostrarAlerta = true
            return
        }

        if let _ = repository.iniciarSesion(correo: correo, password: password) {
            usuarioActivo = correo
            mostrarPrincipal = true
        } else {
            mensaje = "❌ Usuario o contraseña incorrectos."
            mostrarAlerta = true
        }
    }

    private func validarPassword(_ pass: String) -> Bool {
        let regex = NSPredicate(format: "SELF MATCHES %@", "^(?=.*[A-Za-z])(?=.*\\d)[A-Za-z\\d]{8,}$")
        return regex.evaluate(with: pass)
    }
}

// MARK: - Campo reutilizable con borde dinámico
@ViewBuilder
private func campoLoginPlano(
    placeholder: String,
    text: Binding<String>,
    sfIcon: String,
    keyboard: UIKeyboardType = .default,
    secure: Bool = false,
    invalido: Bool = false
) -> some View {
    HStack(spacing: 10) {
        Image(systemName: sfIcon)
            .imageScale(.large)
            .foregroundColor(.white)
        Group {
            if secure {
                SecureField(placeholder, text: text)
            } else {
                TextField(placeholder, text: text)
            }
        }
        .keyboardType(keyboard)
        .textInputAutocapitalization(.never)
        .disableAutocorrection(true)
        .font(.system(size: 30, weight: .medium, design: .rounded))
        .foregroundColor(.white)
    }
    .padding()
    .background(
        RoundedRectangle(cornerRadius: 10)
            .stroke(invalido ? Color.red : Color.white.opacity(0.6), lineWidth: invalido ? 3 : 1)
    )
}

