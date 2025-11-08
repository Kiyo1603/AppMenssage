import SwiftUI
import MapKit
import RealityKit
import FoundationModels
import _Concurrency
import Combine

final class StadiumHistoryPlanner: ObservableObject {
    @Published var historiaYFundacion: String?
        @Published var partidosJugados: String?
        @Published var golesHistoricos: String?

        private let stadium: Stadium
        private var session: LanguageModelSession?

        init(stadium: Stadium) {
            self.stadium = stadium
            
            #if targetEnvironment(simulator)
            // 🔹 Modo simulador: texto predefinido
            self.historiaYFundacion = "Fallback: simulador (no descarga)."
            self.partidosJugados = "Fallback: simulador (no descarga)."
            self.golesHistoricos = "Fallback: simulador (no descarga)."
            self.session = nil
            #else
            // 🔹 En dispositivo real: inicializa FoundationModels
            let model = SystemLanguageModel.default
            self.session = LanguageModelSession(model: model)
            #endif
        }

        func generarSecciones() async {
            guard let session = session else { return }

            do {
                // 1️⃣ Historia y fundación (texto corto)
                let prompt1 = """
                Escribe un resumen breve (máx. 150 palabras) sobre la historia y fundación del estadio \(stadium.name). Incluye solo año de inauguración y un dato interesante.
                """
                let response1 = try await session.respond(to: prompt1)
                self.historiaYFundacion = response1.content

                // 2️⃣ Partidos jugados (selección mexicana/internacionales, lista)
                            let prompt2 = """
                            Menciona 3-5 partidos importantes jugados en \(stadium.name) por la selección mexicana o en eventos internacionales (Copa del Mundo, Copa Confederaciones, Copa América, Olimpiadas). 
                            Hazlo en lista con puntos (•), indicando año, equipos y contexto breve. Máx. 50 palabras por lista.
                            """
                            let response2 = try await session.respond(to: prompt2)
                            self.partidosJugados = response2.content

                            // 3️⃣ Goles históricos (selección mexicana/internacionales, lista)
                            let prompt3 = """
                            Describe 3-4 goles históricos anotados en \(stadium.name) por la selección mexicana o en partidos internacionales importantes. 
                            Hazlo en lista con puntos (•), indicando jugador, año y contexto breve.
                            """
                            let response3 = try await session.respond(to: prompt3)
                            self.golesHistoricos = response3.content

            } catch {
                print("❌ Error FoundationModels: \(error)")
                self.historiaYFundacion = "No se pudo generar información: \(error)"
                self.partidosJugados = "No se pudo generar información: \(error)"
                self.golesHistoricos = "No se pudo generar información: \(error)"
            }
        }
    }
