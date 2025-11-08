//
//  ChatView.swift
//  Login
//

import SwiftUI

struct ChatView: View {
    @StateObject private var chat = ChatManager.shared
    @AppStorage("usuarioActivo") var usuarioActivo: String = "Usuario"

    @State private var texto = ""
    @State private var ipRemota = ""
    @State private var esServidor = false

    var body: some View {
        VStack(spacing: 0) {
            // Encabezado
            VStack(alignment: .leading, spacing: 8) {
                Text("Chat en tiempo real 💬")
                    .font(.title2)
                    .bold()
                
                Text(chat.estadoConexion)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()

            // Lista de mensajes
            ScrollView {
                LazyVStack {
                    ForEach(chat.mensajes) { msg in
                        HStack {
                            if msg.sender == "Remoto" {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Remoto")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                    Text(msg.texto)
                                        .padding()
                                        .background(Color.gray.opacity(0.2))
                                        .cornerRadius(10)
                                }
                                Spacer()
                            } else {
                                Spacer()
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text(usuarioActivo)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                    Text(msg.texto)
                                        .padding()
                                        .background(Color.blue.opacity(0.3))
                                        .cornerRadius(10)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 2)
                    }
                }
            }

            Divider()

            // Campo de texto
            HStack {
                TextField("Escribe un mensaje...", text: $texto)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button("Enviar") {
                    chat.send(texto: texto, usuario: usuarioActivo)
                    texto = ""
                }
                .buttonStyle(.borderedProminent)
                .disabled(texto.isEmpty)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)

            Divider()

            // Conexión
            VStack(spacing: 12) {
                Toggle("Actuar como servidor", isOn: $esServidor)
                    .padding(.horizontal)

                if esServidor {
                    Button("Iniciar servidor") {
                        chat.startServer()
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    TextField("IP del servidor", text: $ipRemota)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numbersAndPunctuation)
                    
                    Button("Conectar") {
                        chat.connectTo(host: ipRemota)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(ipRemota.isEmpty)
                }
            }
            .padding(.bottom, 10)
        }
        .navigationTitle("Chat")
    }
}
