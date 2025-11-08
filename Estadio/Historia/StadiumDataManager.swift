import Foundation

class StadiumDataManager {
    static let shared = StadiumDataManager()
    private init() {}

    func loadHistories() -> StadiumHistories? {
        guard let url = Bundle.main.url(forResource: "HistoriaMujeres", withExtension: "json") else {
            print("❌ No se encontró HistoriaMujeres.json")
            return nil
        }
        
        do {
            let data = try Data(contentsOf: url)
            let histories = try JSONDecoder().decode(StadiumHistories.self, from: data)
            return histories
        } catch {
            print("❌ Error al decodificar HistoriaMujeres.json: \(error)")
            return nil
        }
    }
}
