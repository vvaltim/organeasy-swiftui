import SwiftUI

/// Explicação antes do pedido de rastreamento da Apple. Um botão só ("Continuar"): sem fechar, pular nem prêmio.
struct AdConsentView: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Size.x16.rawValue) {
            Image(systemName: "megaphone.fill")
                .font(.largeTitle)
                .foregroundStyle(.teal)
                .accessibilityHidden(true)

            Text("Anúncios que mantêm o app grátis")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Os anúncios pagam o app. A seguir, o aparelho vai perguntar se podemos usar sua atividade para mostrar anúncios mais do seu interesse. Você escolhe, e nada muda no app se recusar.")
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: Size.x8.rawValue)

            Text("Ao continuar, você concorda com os [Termos de Uso](https://organeasyfinancas.web.app/termos) e a [Política de Privacidade](https://organeasyfinancas.web.app/privacidade).")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .tint(.accentColor)

            Button {
                AppAnalytics.click("continue", "ad_consent")
                onContinue()
            } label: {
                Text("Continuar")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Size.x4.rawValue)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("adConsentContinue")
        }
        .padding(Size.x24.rawValue)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
        .interactiveDismissDisabled()
        .analyticsScreen("ad_consent", class: "AdConsentView")
    }
}
