//
//  QuestionModelBanner.swift
//  SmallVictories
//

import MLXFoundationModels
import SwiftUI

/// Aviso abajo de la pantalla mientras se descarga o carga Qwen3.5 (los ejercicios con IA).
/// Al terminar dice que está listo unos segundos y desaparece; si falla, deja reintentar.
struct QuestionModelBanner: View {
    @State private var showsReady = false

    var body: some View {
        content
            .animation(.default, value: QuestionModel.status.phase)
            .animation(.default, value: showsReady)
            .onChange(of: QuestionModel.status.phase) { _, phase in
                guard phase == .ready else { return }
                showsReady = true
                Task {
                    try? await Task.sleep(for: .seconds(3))
                    showsReady = false
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch QuestionModel.status.phase {
        case .preparing:
            if let download = MLXDownloadProgress.shared.download(forModelID: QuestionModel.id) {
                banner {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Descargando el modelo de IA: \(download.fractionCompleted.formatted(.percent.precision(.fractionLength(0))))",
                              systemImage: "arrow.down.circle")
                            .font(.subheadline.bold())
                            .monospacedDigit()
                        ProgressView(value: download.fractionCompleted)
                        Text("\(download.completedBytes.formatted(.byteCount(style: .file))) de \(download.totalBytes.formatted(.byteCount(style: .file))). Mantén la app abierta; mientras tanto, los ejercicios usan Apple Intelligence.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            } else {
                banner {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Preparando el modelo de IA…")
                            .font(.subheadline.bold())
                    }
                }
            }
        case .ready where showsReady:
            banner {
                Label("Modelo de IA listo", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.green)
            }
        case .failed:
            banner {
                HStack(spacing: 10) {
                    Label("No se pudo descargar el modelo de IA. Los ejercicios usan Apple Intelligence.",
                          systemImage: "exclamationmark.triangle.fill")
                        .font(.subheadline)
                    Spacer(minLength: 0)
                    Button("Reintentar") {
                        Task { await QuestionModel.prepare() }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
            }
        default:
            EmptyView()
        }
    }

    private func banner(@ViewBuilder _ content: () -> some View) -> some View {
        content()
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal)
            .padding(.bottom, 8)
            .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

#Preview {
    QuestionModelBanner()
}
