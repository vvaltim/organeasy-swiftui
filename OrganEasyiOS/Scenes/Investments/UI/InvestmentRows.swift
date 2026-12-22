import SwiftUI

enum InvestmentFormat {
    private static let brl = FloatingPointFormatStyle<Double>.Currency(code: "BRL")

    static func money(_ value: Double?) -> String {
        guard let value else { return "–" }
        return value.formatted(brl)
    }

    static func compactMoney(_ value: Double?) -> String {
        guard let value else { return "–" }
        return value.formatted(brl.notation(.compactName).precision(.fractionLength(0...1)))
    }

    static func compact(_ value: Double?) -> String {
        guard let value else { return "–" }
        return value.formatted(.number.notation(.compactName).precision(.fractionLength(0...1)))
    }

    static func percent(_ value: Double) -> String {
        "\(value.formatted(.number.precision(.fractionLength(2))))%"
    }

    static func signedPercent(_ value: Double?) -> String {
        guard let value else { return "–" }
        return "\(value.formatted(.number.sign(strategy: .always()).precision(.fractionLength(2))))%"
    }

    static func treasuryRate(_ asset: InvestmentAsset) -> String {
        guard let rate = asset.rate else { return "–" }
        let value = percent(rate)
        if asset.name.localizedCaseInsensitiveContains("Selic") { return "Selic + \(value)" }
        if asset.name.localizedCaseInsensitiveContains("IPCA") { return "IPCA + \(value)" }
        return value
    }
}

/// Posição no ranking, no lugar do ticker que já é o título da linha.
struct InvestmentTile: View {
    let position: Int
    let tint: Color

    var body: some View {
        Text("\(position)")
            .font(.headline)
            .monospacedDigit()
            .foregroundStyle(.white)
            .frame(width: 40, height: 40)
            .background(tint, in: RoundedRectangle(cornerRadius: 12))
    }
}

struct InvestmentTrendChip: View {
    let trend: AssetTrend

    var body: some View {
        Text(trend.title)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundStyle(trend.tint)
    }
}

struct InvestmentRow: View {
    let item: RankedAsset
    let isSaved: Bool
    let tint: Color
    let onOpen: () -> Void
    let onSave: () -> Void

    private var asset: InvestmentAsset { item.asset }

    var body: some View {
        HStack(spacing: Size.x12.rawValue) {
            Button(action: onOpen) {
                HStack(spacing: Size.x12.rawValue) {
                    InvestmentTile(position: item.position, tint: tint)

                    VStack(alignment: .leading, spacing: Size.x4.rawValue) {
                        Text(asset.symbol)
                            .font(.headline)
                            .lineLimit(1)

                        Text(asset.name)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)

                        HStack(spacing: Size.x8.rawValue) {
                            InvestmentTrendChip(trend: item.trend)
                            Text("Nota \(item.score)")
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                    }

                    Spacer(minLength: .zero)

                    VStack(alignment: .trailing, spacing: Size.x4.rawValue) {
                        Text(asset.kind == .treasury ? InvestmentFormat.treasuryRate(asset) : InvestmentFormat.money(asset.price))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)

                        if asset.kind == .treasury {
                            Text(asset.maturity.map { $0.formatted(.dateTime.month(.abbreviated).year()) } ?? "–")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            Text(InvestmentFormat.signedPercent(asset.changePercent))
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundStyle((asset.changePercent ?? 0) >= 0 ? Color("IncomeColor") : .red)
                                .monospacedDigit()
                        }
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("assetRow")

            Button(action: onSave) {
                Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    .font(.body)
                    .foregroundStyle(isSaved ? Color.accentColor : .secondary)
                    .frame(width: 44, height: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Salvar")
        }
        .padding(Size.x12.rawValue)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

struct InvestmentLockedRow: View {
    let position: Int
    let tint: Color

    var body: some View {
        HStack(spacing: Size.x12.rawValue) {
            RoundedRectangle(cornerRadius: 12)
                .fill(tint)
                .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: Size.x8.rawValue) {
                RoundedRectangle(cornerRadius: 4).fill(.primary.opacity(0.35)).frame(width: 96, height: 12)
                RoundedRectangle(cornerRadius: 4).fill(.secondary.opacity(0.3)).frame(width: 140, height: 10)
                RoundedRectangle(cornerRadius: 6).fill(.green.opacity(0.3)).frame(width: 64, height: 16)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: Size.x8.rawValue) {
                RoundedRectangle(cornerRadius: 4).fill(Color.accentColor.opacity(0.4)).frame(width: 64, height: 12)
                RoundedRectangle(cornerRadius: 4).fill(.secondary.opacity(0.3)).frame(width: 44, height: 10)
            }
        }
        .padding(Size.x12.rawValue)
        .blur(radius: 4)
        .overlay(alignment: .leading) {
            Text("#\(position)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.secondary)
                .padding(.leading, Size.x16.rawValue)
        }
        .overlay {
            Image(systemName: "lock.fill")
                .foregroundStyle(.secondary)
        }
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct InvestmentPlaceholderRow: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(.secondarySystemGroupedBackground))
            .frame(height: 92)
            .overlay { ProgressView() }
    }
}

struct InvestmentUnlockBanner: View {
    let lockedCount: Int
    let action: () -> Void

    var body: some View {
        HStack(spacing: Size.x12.rawValue) {
            VStack(alignment: .leading, spacing: 2) {
                Text("+\(lockedCount) ativos no ranking")
                    .font(.subheadline)
                    .fontWeight(.bold)
                Text("Veja a lista completa, com filtros e fundamentos")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: .zero)

            Button(action: action) {
                Text("Assinar")
                    .fontWeight(.semibold)
                    .padding(.horizontal, Size.x8.rawValue)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .accessibilityIdentifier("investUnlock")
        }
        .padding(Size.x12.rawValue)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}
