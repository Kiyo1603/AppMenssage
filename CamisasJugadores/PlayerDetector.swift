import SwiftUI
import AVFoundation
import Vision
import FoundationModels
import Combine

@MainActor
final class PlayerDetector: NSObject, ObservableObject {
    @Published var jugadorDetectado: Player?
    @Published var mensajeError: String?
    
    var photoOutput: AVCapturePhotoOutput?
    
    // Closures para devolver resultados
    var onFotoCapturada: ((UIImage, Player, String) -> Void)?
    var onError: ((String) -> Void)?
    
    private var jugadores: [Player] = []
    let captureSession = AVCaptureSession()
    
    override init() {
        super.init()
        cargarJugadores()
        configurarCamara()
    }
    
    private func cargarJugadores() {
        guard let url = Bundle.main.url(forResource: "Players", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let lista = try? JSONDecoder().decode([Player].self, from: data) else { return }
        jugadores = lista
    }
    
    private func configurarCamara() {
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .photo
        
        if captureSession.canAddInput(input) { captureSession.addInput(input) }
        
        let photoOutput = AVCapturePhotoOutput()
        if captureSession.canAddOutput(photoOutput) {
            captureSession.addOutput(photoOutput)
            self.photoOutput = photoOutput
        }
        
        captureSession.commitConfiguration()
        captureSession.startRunning()
    }
    
    func tomarFoto() {
        guard let output = photoOutput else { return }
        let settings = AVCapturePhotoSettings()
        output.capturePhoto(with: settings, delegate: self)
    }
    
    private func buscarJugadorOCR(_ textos: [String]) -> Player? {
        let jugadoresNormalizados = jugadores.map { $0.nombre.uppercased() }
        
        // Intentar encontrar coincidencia por número primero
        for texto in textos {
            if let num = Int(texto) {
                if let jugador = jugadores.first(where: { $0.numero == num }) {
                    return jugador
                }
            }
        }
        
        // Intentar encontrar coincidencia por nombre
        for texto in textos {
            let limpio = texto.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            if let jugador = jugadores.first(where: { $0.nombre.uppercased().contains(limpio) }) {
                return jugador
            }
        }
        
        return nil
    }
    


    private func generarBiografia(for jugador: Player) async -> String {
    #if targetEnvironment(simulator)
        return jugador.bio
    #else
        do {
            let model = SystemLanguageModel.default
            let session = LanguageModelSession(model: model)
            
            let prompt = """
            Escribe un texto con el siguiente formato:

            1️⃣ Primero, un resumen breve en **negritas**, de exactamente 1 o 2 líneas, sobre \(jugador.nombre),
            jugador de la selección de \(jugador.pais) que juega como \(jugador.posicion) en \(jugador.equipo).
            No agregues comentarios ni repitas información después del resumen.

            2️⃣ Inmediatamente después, escribe la biografía completa,
            con su trayectoria, logros importantes y su rol en la selección nacional.

            No escribas frases de transición como “A continuación”, “Además”, ni repitas el resumen.
            Solo entrega el texto final con ese formato.
            """
            
            let response = try await session.respond(to: prompt)
            return response.content.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
            
        } catch {
            print("❌ Error generando biografía: \(error.localizedDescription)")
            return jugador.bio
        }
    #endif
    }


    private func procesarImagen(_ image: UIImage) async {
        guard let cgImage = preprocesarImagen(image).cgImage else { return }
        
        let request = VNRecognizeTextRequest { [weak self] request, error in
            guard let self = self,
                  let results = request.results as? [VNRecognizedTextObservation] else { return }
            
            var textos: [String] = []
            
            for obs in results {
                if let candidate = obs.topCandidates(1).first {
                    let text = candidate.string.trimmingCharacters(in: .whitespacesAndNewlines)
                    // Ignoramos textos demasiado cortos o sin caracteres alfabéticos
                    if text.count > 1 && text.rangeOfCharacter(from: .letters) != nil {
                        textos.append(text.uppercased())
                    }
                }
            }
            
            if let jugador = self.buscarJugadorOCR(textos) {
                // Mostramos la foto inmediatamente con bio vacía
                DispatchQueue.main.async {
                    self.onFotoCapturada?(image, jugador, "")
                }
                
                // Generamos la biografía en segundo plano
                Task {
                    let bio = await self.generarBiografia(for: jugador)
                    DispatchQueue.main.async {
                        self.onFotoCapturada?(image, jugador, bio)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.onError?("❌ No se detectó jugador en la foto")
                }
            }
        }
        
        // Configuración más precisa
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.minimumTextHeight = 0.02 // Ignora texto muy pequeño
        request.customWords = obtenerNombresJugadores() // Lista de nombres de tu base de datos
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try? handler.perform([request])
    }
    
    // Preprocesamiento: escala de grises + mejora de contraste
    private func preprocesarImagen(_ image: UIImage) -> UIImage {
        let context = CIContext()
        let ciImage = CIImage(image: image) ?? CIImage()
        
        let filter = CIFilter.colorControls()
        filter.inputImage = ciImage
        filter.contrast = 1.5
        filter.brightness = 0
        filter.saturation = 0
        
        if let output = filter.outputImage,
           let cgImage = context.createCGImage(output, from: output.extent) {
            return UIImage(cgImage: cgImage)
        }
        return image
    }
    
    // Devuelve todos los nombres de jugadores en mayúsculas
    private func obtenerNombresJugadores() -> [String] {
        return jugadores.map { $0.nombre.uppercased() }
    }
}
// MARK: - AVCapturePhotoCaptureDelegate
extension PlayerDetector: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {

        guard let data = photo.fileDataRepresentation(),
              let uiImage = UIImage(data: data) else {
            DispatchQueue.main.async {
                self.onError?("❌ No se pudo capturar la foto")
            }
            return
        }

        // Detenemos la cámara inmediatamente
        captureSession.stopRunning()

        // Procesar la foto tomada
        Task {
            await procesarImagen(uiImage)
        }
    }
}
