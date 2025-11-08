//
//  ChatManager.swift
//  Login
//

import Foundation
import Network
import SwiftUI
import Combine  // ✅ AÑADE ESTA LÍNEA

class MensajeSimple: Identifiable {
    let id = UUID()
    let texto: String
    let sender: String
    let date = Date()
    
    init(texto: String, sender: String) {
        self.texto = texto
        self.sender = sender
    }
}

final class ChatManager: ObservableObject {
    static let shared = ChatManager()
    private init() {}
    
    @Published var mensajes: [MensajeSimple] = []
    @Published var estadoConexion: String = "Desconectado"
    
    private var listener: NWListener?
    private var connection: NWConnection?
    private var conexiones: [NWConnection] = []
    
    func startServer(port: UInt16 = 12345) {
        do {
            stopAll()
            listener = try NWListener(using: .tcp, on: NWEndpoint.Port(rawValue: port)!)
        } catch {
            print("❌ Error servidor: \(error)")
            estadoConexion = "Error: \(error.localizedDescription)"
            return
        }
        
        listener?.newConnectionHandler = { nuevaConexion in
            self.conexiones.append(nuevaConexion)
            self.recibirEnConexion(nuevaConexion)
            nuevaConexion.start(queue: .main)
            self.estadoConexion = "Servidor activo - \(self.conexiones.count) cliente(s)"
        }
        
        listener?.stateUpdateHandler = { state in
            switch state {
            case .ready:
                self.estadoConexion = "Servidor activo puerto \(port)"
            case .failed(let error):
                self.estadoConexion = "Error servidor: \(error)"
            default: break
            }
        }
        
        listener?.start(queue: .main)
    }
    
    func connectTo(host: String, port: UInt16 = 12345) {
        stopAll()
        
        guard let port = NWEndpoint.Port(rawValue: port) else {
            estadoConexion = "Puerto inválido"
            return
        }
        
        connection = NWConnection(host: NWEndpoint.Host(host), port: port, using: .tcp)
        
        connection?.stateUpdateHandler = { state in
            switch state {
            case .ready:
                self.estadoConexion = "Conectado a \(host)"
                self.recibirEnConexion(self.connection)
            case .failed(let error):
                self.estadoConexion = "Error: \(error.localizedDescription)"
            default: break
            }
        }
        
        connection?.start(queue: .main)
    }
    
    func send(texto: String, usuario: String) {
        guard !texto.isEmpty else { return }
        guard let data = (texto + "\n").data(using: .utf8) else { return }
        
        let nuevoMensaje = MensajeSimple(texto: texto, sender: usuario)
        mensajes.append(nuevoMensaje)
        
        for conn in conexiones {
            conn.send(content: data, completion: .contentProcessed { _ in })
        }
        
        connection?.send(content: data, completion: .contentProcessed { _ in })
    }
    
    private func recibirEnConexion(_ conn: NWConnection?) {
        conn?.receive(minimumIncompleteLength: 1, maximumLength: 65536) { data, _, _, error in
            if let data = data, let texto = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) {
                DispatchQueue.main.async {
                    let mensajeRecibido = MensajeSimple(texto: texto, sender: "Remoto")
                    self.mensajes.append(mensajeRecibido)
                }
                self.recibirEnConexion(conn)
            } else if error != nil {
                return
            }
        }
    }
    
    func stopAll() {
        listener?.cancel()
        connection?.cancel()
        conexiones.forEach { $0.cancel() }
        conexiones.removeAll()
        estadoConexion = "Desconectado"
    }
}
