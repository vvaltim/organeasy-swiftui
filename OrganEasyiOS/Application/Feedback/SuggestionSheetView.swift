import SwiftUI

/// Painel "Enviar sugestão" (Ajustes e popup periódico).
struct SuggestionSheetView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var isSending = false
    @State private var didSend = false
    @State private var errorMessage: LocalizedStringKey?

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canSend: Bool { trimmed.count >= SuggestionService.minLength && !isSending && !didSend }

    var body: some View {
        NavigationStack {
            Group {
                if didSend {
                    thanks
                } else {
                    form
                }
            }
            .navigationTitle("Enviar sugestão")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !didSend {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancelar") {
                            AppAnalytics.click("cancel", "suggestion")
                            dismiss()
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Enviar", action: send)
                            .disabled(!canSend)
                    }
                }
            }
        }
        .interactiveDismissDisabled(isSending)
        .analyticsScreen("suggestion", class: "SuggestionSheetView")
    }

    private var form: some View {
        List {
            Section {
                TextEditor(text: $text)
                    .frame(minHeight: 160)
                    .disabled(isSending)
                    .onChange(of: text) { _, new in
                        if new.count > SuggestionService.maxLength {
                            text = String(new.prefix(SuggestionService.maxLength))
                        }
                    }
                    .accessibilityIdentifier("suggestionText")
            } header: {
                Text("Conte o que podemos melhorar.")
            } footer: {
                VStack(alignment: .leading, spacing: Size.x4.rawValue) {
                    HStack {
                        Text("Não inclua dados pessoais.")
                        Spacer()
                        Text("\(text.count)/\(SuggestionService.maxLength)")
                            .monospacedDigit()
                    }
                    if let errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
        }
    }

    private var thanks: some View {
        VStack(spacing: Size.x16.rawValue) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.green)
            Text("Obrigado!")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Recebemos a sua sugestão.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            try? await Task.sleep(for: .seconds(1.8))
            dismiss()
        }
    }

    private func send() {
        errorMessage = nil
        guard !SuggestionService.hasReachedDailyLimit else {
            errorMessage = "Você atingiu o limite de envios de hoje. Tente novamente amanhã."
            return
        }
        isSending = true
        let message = trimmed
        Task {
            do {
                try await SuggestionService.send(message)
                didSend = true
            } catch SuggestionService.Failure.dailyLimit {
                errorMessage = "Você atingiu o limite de envios de hoje. Tente novamente amanhã."
            } catch {
                errorMessage = "Não foi possível enviar. Confira a conexão e tente de novo."
            }
            isSending = false
        }
    }
}

#Preview {
    SuggestionSheetView()
}
