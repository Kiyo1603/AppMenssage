import Foundation

struct Player: Codable, Identifiable {
    let id = UUID()
    let nombre: String
    let numero: Int
    let pais: String
    let posicion: String
    let equipo: String
    let look: String
    let bio: String
}
