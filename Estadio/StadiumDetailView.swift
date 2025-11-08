import SwiftUI
import MapKit
import RealityKit
import FoundationModels
import _Concurrency


struct StadiumDetailView: View {
    let stadium: Stadium
    @StateObject private var planner: StadiumHistoryPlanner
    
    init(stadium: Stadium) {
        self.stadium = stadium
        _planner = StateObject(wrappedValue: StadiumHistoryPlanner(stadium: stadium))
    }
    
    var body: some View {
        ScrollView {
            ZStack {
                LinearGradient(colors: [.purple, .pink],
                               startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                
                VStack(spacing: 40) {
                    // 🏟️ Encabezado
                    Text(stadium.name)
                        .font(.largeTitle)
                        .bold()
                    
                    
                    Text(stadium.description)
                        .padding(.horizontal)
                    
                    
                    // 🧱 Modelo 3D
                    Stadium3DView(stadium: stadium)
                        .frame(height: 200) // Altura del modelo
                        .padding(.vertical, 30) // espacio arriba y abajo del modelo
                    
                    
                    
                    // 📖 Secciones generadas
                    VStack(alignment: .leading, spacing: 20) {
                        if let historia = planner.historiaYFundacion {
                            SectionView(title: "Historia y Fundación", content: historia)
                        }
                        
                        if let partidos = planner.partidosJugados {
                            SectionView(title: "Partidos Jugados", content: partidos)
                        }
                        
                        if let goles = planner.golesHistoricos {
                            SectionView(title: "Goles Más Históricos", content: goles)
                        }
                        
                        // ⏳ Generación asíncrona
                        if planner.historiaYFundacion == nil {
                            ProgressView("Generando información del estadio...")
                                .task {
                                    await planner.generarSecciones()
                                }
                        }
                    }
                    .padding(.horizontal)
                    
                    // 🗺️ Mapa
                    Map(coordinateRegion: .constant(stadium.coordinateRegion), interactionModes: [])
                        .frame(height: 200)
                        .cornerRadius(12)
                    
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Mujeres que Inspiran")
                            .font(.title2)
                            .bold()
                        
                        if let history = stadium.history {
                            Text(history)
                                .foregroundColor(.primary)
                                .font(.body)
                        } else {
                            Text("No hay información disponible")
                                .foregroundColor(.secondary)
                                .font(.body)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
                    
                    
                    
                }
                
                
            }
            
        }
        .navigationTitle(stadium.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SectionView: View {
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.title2)
                .bold()
            Text(content)
                .foregroundColor(.secondary)
                .font(.body)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}
