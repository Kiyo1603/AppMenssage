import SwiftUI
import AVFoundation

struct CameraPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var detector = PlayerDetector()

    var onSuccess: ((UIImage, Player, String) -> Void)
    var onError: ((String) -> Void)

    var body: some View {
        ZStack {
            CameraPreview(session: detector.captureSession)
                .ignoresSafeArea()

            VStack {
                HStack {
                    Button {
                        detector.captureSession.stopRunning()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .resizable()
                            .frame(width: 40, height: 40)
                            .foregroundColor(.white)
                            .shadow(radius: 4)
                    }
                    .padding()
                    Spacer()
                }

                Spacer()

                Button {
                    detector.onFotoCapturada = { image, jugador, bio in
                        onSuccess(image, jugador, bio)
                        dismiss()
                    }
                    detector.onError = { error in
                        onError(error)
                        dismiss()
                    }
                    detector.tomarFoto()
                } label: {
                    Text("📷 Tomar Foto")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(16)
                        .shadow(radius: 4)
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            detector.captureSession.startRunning()
        }
    }
}
