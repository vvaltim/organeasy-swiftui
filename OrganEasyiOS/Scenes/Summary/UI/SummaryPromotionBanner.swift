import SwiftUI

struct SummaryPromotionBanner: View {
    let endDate: Date
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: Size.x12.rawValue) {
                VStack(alignment: .leading, spacing: Size.x2.rawValue) {
                    Text("Remova os anúncios com 80% de desconto")
                        .font(.headline)
                        .multilineTextAlignment(.leading)
                    Text("Oferta do primeiro ano, só por 24 horas")
                        .font(.caption)
                        .opacity(0.9)
                }

                Spacer(minLength: Size.x8.rawValue)

                Text(timerInterval: Date.now...max(endDate, .now), countsDown: true)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .fixedSize()
            }
            .foregroundStyle(.white)
            .padding(.vertical, Size.x4.rawValue)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(
            Color(red: 0.03, green: 0.42, blue: 0.37)
        )
        .accessibilityIdentifier("promotionBanner")
    }
}

#Preview {
    List {
        SummaryPromotionBanner(endDate: .now.addingTimeInterval(80_000)) {}
    }
}
