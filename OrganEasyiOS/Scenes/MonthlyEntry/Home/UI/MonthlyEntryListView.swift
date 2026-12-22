import SwiftData
import SwiftUI

struct MonthlyEntryListView: View {

    // MARK:  Scene Phase
    
    @Environment(\.scenePhase) private var scenePhase
    
    // MARK: - Model Container
    
    @Environment(\.modelContext) private var modelContext
    @Query<MonthlyEntry>(
        sort: [
            SortDescriptor(\MonthlyEntry.dueDate, order: .forward)
        ]
    ) private var allEntries: [MonthlyEntry]
    
    // MARK: - States
    
    @State private var isPresentingMonthlyEntrySheet = false
    @State private var selectedEntry: MonthlyEntry? = nil
    @State private var referenceOffset: Int = 0
    
    /// Mês mostrado. Vale enquanto o app está aberto: um mês antigo salvo fazia o app abrir em novembro estando em dezembro.
    @State private var referenceDate = Self.startOfCurrentMonth
    /// Mês do calendário na última vez em que o app ficou ativo, para virar junto com ele.
    @State private var activeMonth = Self.startOfCurrentMonth

    private static var startOfCurrentMonth: Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: .now)) ?? .now
    }
    
    // MARK:  Constnats
    
    enum Constants {
        static let emptyViewBottom: CGFloat = 60
        static let listViewBottom: CGFloat = 80
        static let buttonSize: CGFloat = 44
    }
    
    // MARK: - Computed Variables
    
    var entriesForCurrentReference: [MonthlyEntry] {
        let base = referenceDate
        let current = Calendar.current.date(byAdding: DateComponents(month: referenceOffset), to: base) ?? base
        let currentReference = current.getCurrentReference(with: .zero)
        return allEntries.filter { $0.referenceMonth == currentReference }
    }
    
    var monthFormatted: String {
        let base = referenceDate
        let date = Calendar.current.date(byAdding: DateComponents(month: referenceOffset), to: base) ?? base
        return date.getDateFormatted(with: .MMMMyyyy)
    }
    
    // MARK: - Main View
    
    var body: some View {
        NavigationStack {
            VStack(spacing: Size.x12.rawValue) {
                if entriesForCurrentReference.isEmpty {
                    emptyView
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        headerSection
                        
                        itensSection
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Home")
            .analyticsScreen("home", class: "MonthlyEntryListView")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    NavigationLink {
                        TemplateFactory.make(modelContext: modelContext)
                    } label: {
                        Label("Recorrerência", systemImage: Icon.repeatCircle.rawValue)
                    }
                    .simultaneousGesture(TapGesture().onEnded { AppAnalytics.click("recurrences", "home") })

                    Button {
                        AppAnalytics.click("apply_recurrences", "home")
                        insertRecurrences()
                    } label: {
                        Label("Aplicar recorrências", systemImage: Icon.calendarBadgePlus.rawValue)
                    }
                    
                    ExportEntriesButton()
                }
            }
            .scrollEdgeEffectStyle(.hard, for: .bottom)
            .safeAreaBar(edge: .bottom) {
                HStack(spacing: Size.x12.rawValue) {
                    monthSelector
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, Size.x12.rawValue)
                        .padding(.vertical, Size.x8.rawValue)
                        .glassEffect()

                    Button {
                        AppAnalytics.click("new_entry", "home")
                        openMonthlyEntry()
                    } label: {
                        Image(systemName: Icon.plus.rawValue)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .frame(width: Constants.buttonSize, height: Constants.buttonSize)
                            .contentShape(Rectangle())
                            .padding(.horizontal, Size.x12.rawValue)
                            .padding(.vertical, Size.x8.rawValue)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(in: .circle)
                    .accessibilityLabel("Add entry")
                }
                .padding(.horizontal)
                .padding(.bottom, Size.x4.rawValue)
            }
        }
        .sheet(item: $selectedEntry) { entry in
            MonthlyEntryFormView(entryToEdit: entry)
        }
        .sheet(isPresented: $isPresentingMonthlyEntrySheet) {
            MonthlyEntryFormView(entryToEdit: nil)
        }
        .onDisappear { commitOffsetToReferenceDate() }
        .onChange(of: scenePhase) { _, newValue in
            if newValue != .active { commitOffsetToReferenceDate() }
            if newValue == .active, activeMonth != Self.startOfCurrentMonth {
                activeMonth = Self.startOfCurrentMonth
                referenceDate = activeMonth
                referenceOffset = .zero
            }
        }
    }
    
    // MARK: - Selector View
    
    private var monthSelector: some View {
        HStack(spacing: Size.x8.rawValue) {
            Button {
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                AppAnalytics.click("month_previous", "home")
                withAnimation(.snappy) { subtractMonth() }
            } label: {
                Image(systemName: Icon.chevronLeft.rawValue)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .frame(width: Constants.buttonSize, height: Constants.buttonSize)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Previous month")

            VStack(spacing: Size.x2.rawValue) {
                Text(monthFormatted)
                    .font(.headline)
                    .contentTransition(.opacity)
            }
            .frame(maxWidth: .infinity)
            .allowsHitTesting(false)

            Button {
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                AppAnalytics.click("month_next", "home")
                withAnimation(.snappy) { addMonth() }
            } label: {
                Image(systemName: Icon.chevronRight.rawValue)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .frame(width: Constants.buttonSize, height: Constants.buttonSize)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Next month")
        }
        .padding(.vertical, Size.x4.rawValue)
    }
    
    // MARK: - Header View
    
    var headerSection: some View {
        Section {
            MonthlyEntryInsightsHeaderView(
                entries: entriesForCurrentReference,
                monthDate: currentMonthDate
            )
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: .zero, leading: Size.x4.rawValue, bottom: .zero, trailing: Size.x4.rawValue))
        }
    }

    // MARK: - Items grouped by day

    private var entriesByDay: [(day: Date, entries: [MonthlyEntry])] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: entriesForCurrentReference) { calendar.startOfDay(for: $0.dueDate) }
        return groups.keys.sorted().map { day in (day, groups[day] ?? []) }
    }

    @ViewBuilder
    var itensSection: some View {
        ForEach(entriesByDay, id: \.day) { group in
            Section {
                ForEach(group.entries, id: \.id) { entry in
                    MonthlyEntryRowView(entry: entry) {
                        AppAnalytics.click("entry_row", "home")
                        openMonthlyEntry(with: entry)
                    } onTogglePaid: {
                        AppAnalytics.click("entry_toggle_paid", "home")
                        togglePayment(for: entry)
                    }
                }
            } header: {
                dayHeader(group.day, entries: group.entries)
            }
        }
    }

    private func dayHeader(_ day: Date, entries: [MonthlyEntry]) -> some View {
        let total = entries.map { $0.type == .income ? $0.amount : -$0.amount }.reduce(.zero, +)
        return HStack {
            Text(day, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
                .textCase(.uppercase)
            if Calendar.current.isDateInToday(day) {
                Text("Hoje")
                    .textCase(.uppercase)
                    .foregroundStyle(.tint)
            }
            Spacer()
            Text(total, format: .currency(code: Locale.current.currency?.identifier ?? "BRL").sign(strategy: .always()))
                .monospacedDigit()
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.secondary)
    }

    private var currentMonthDate: Date {
        let base = referenceDate
        let date = Calendar.current.date(byAdding: DateComponents(month: referenceOffset), to: base) ?? base
        return Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: date)) ?? date
    }
    
    // MARK:  Empty View
    
    private var emptyView: some View {
        ContentUnavailableView {
            Label {
                Text("Sem lancamentos")
                    .font(.title3)
            } icon: {
                Image(systemName: Icon.listBulletRectanglePortrait.rawValue)
            }
        } description: {
            Text("Adicione um lançamento manualmente ou aplique suas recorrências.")
                .font(.caption)
        } actions: {
            Button {
                AppAnalytics.click("apply_recurrences_empty", "home")
                insertRecurrences()
            } label: {
                Label("Aplicar recorrências", systemImage: Icon.squareAndArrowDownOnSquare.rawValue)
            }
        }
    }
    
    // MARK: - Functions
    
    private func togglePayment(for entry: MonthlyEntry) {
        if entry.paymentDate == nil {
            entry.paymentDate = Date()
        } else {
            entry.paymentDate = nil
        }
        try? modelContext.save()
    }
    
    private func addMonth() {
        referenceOffset += 1
    }
    
    private func subtractMonth() {
        referenceOffset -= 1
    }
    
    private func openMonthlyEntry(with entry: MonthlyEntry? = nil) {
        if let entry {
            selectedEntry = entry
        } else {
            isPresentingMonthlyEntrySheet = true
        }
    }
    
    private func commitOffsetToReferenceDate() {
        guard referenceOffset != .zero else { return }
        let newDate = Calendar.current.date(byAdding: DateComponents(month: referenceOffset), to: referenceDate) ?? referenceDate
        referenceDate = newDate
        referenceOffset = .zero
    }
    
    private func insertRecurrences() {
        let base = referenceDate
        let current = Calendar.current.date(byAdding: DateComponents(month: referenceOffset), to: base) ?? base
        let currentReference = current.getCurrentReference(with: .zero)

        let descriptor = FetchDescriptor<RecurringEntryTemplate>(
            predicate: #Predicate { $0.enabled == true }
        )

        do {
            let templates = try modelContext.fetch(descriptor)

            let existingForReference = entriesForCurrentReference

            for template in templates {
                let calendar = Calendar.current
                let comps = calendar.dateComponents([.year, .month], from: current)
                let range = calendar.range(of: .day, in: .month, for: current)
                let lastDay = range?.count ?? template.dueDay
                let clampedDay = min(max(template.dueDay, 1), lastDay)
                var dueComps = DateComponents()
                dueComps.year = comps.year
                dueComps.month = comps.month
                dueComps.day = clampedDay
                let dueDate = calendar.date(from: dueComps) ?? current

                let alreadyExists = existingForReference.contains { entry in
                    entry.name == template.name &&
                    entry.type == template.type &&
                    entry.referenceMonth == currentReference &&
                    calendar.isDate(entry.dueDate, inSameDayAs: dueDate)
                }

                guard !alreadyExists else { continue }

                let newEntry = MonthlyEntry(
                    name: template.name,
                    amount: .zero,
                    referenceMonth: currentReference,
                    dueDate: dueDate,
                    type: template.type
                )

                modelContext.insert(newEntry)
            }

            try modelContext.save()
        } catch {
            print("Failed to apply recurrences: \(error)")
        }
    }
}

// MARK: - Preview

#Preview {
    MonthlyEntryListView()
        .modelContainer(OrganEasyModelContainer.preview)
}
