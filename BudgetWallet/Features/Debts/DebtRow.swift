import SwiftUI

struct DebtRow: View {
    let rank: Int
    let debt: Debt
    @ObservedObject var store: BudgetStore

    private enum Field: Hashable {
        case balance, rate
    }
    @FocusState private var focusedField: Field?

    private func binding(for keyPath: WritableKeyPath<Debt, Double>) -> Binding<Double> {
        Binding(
            get: {
                store.debts.first(where: { $0.id == debt.id })?[keyPath: keyPath] ?? 0
            },
            set: { newValue in
                if let idx = store.debts.firstIndex(where: { $0.id == debt.id }) {
                    store.debts[idx][keyPath: keyPath] = newValue
                }
            }
        )
    }

    private var nameBinding: Binding<String> {
        Binding(
            get: { store.debts.first(where: { $0.id == debt.id })?.name ?? "" },
            set: { newValue in
                if let idx = store.debts.firstIndex(where: { $0.id == debt.id }) {
                    store.debts[idx].name = newValue
                }
            }
        )
    }

    var body: some View {
        HStack(spacing: 10) {
            Text("\(rank)")
                .font(Theme.serif(18, weight: .bold))
                .foregroundColor(Theme.red)
                .frame(width: 20)

            TextField("Name", text: nameBinding)
                .font(Theme.mono(14, weight: .semibold))
                .foregroundColor(Theme.ink)

            VStack(alignment: .leading, spacing: 2) {
                Text("BALANCE").font(Theme.mono(8)).foregroundColor(Theme.muted)
                ZStack(alignment: .trailing) {
                    TextField("Balance", value: binding(for: \.balance), format: .number)
                        .keyboardType(.numberPad)
                        .font(Theme.mono(13))
                        .foregroundColor(Theme.ink)
                        .frame(width: 80)
                        .focused($focusedField, equals: .balance)
                    if store.hideSensitiveInfo && focusedField != .balance {
                        Text("••••")
                            .font(Theme.mono(13))
                            .foregroundColor(Theme.ink)
                            .padding(.trailing, 8)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("RATE %").font(Theme.mono(8)).foregroundColor(Theme.muted)
                TextField("Rate", value: binding(for: \.rate), format: .number)
                    .keyboardType(.numberPad)
                    .font(Theme.mono(13))
                    .foregroundColor(Theme.ink)
                    .frame(width: 45)
                    .focused($focusedField, equals: .rate)
            }

            Button {
                store.removeDebt(debt.id)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.red)
            }
        }
        .padding(.vertical, 12)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focusedField = nil }
                    .font(Theme.mono(13, weight: .semibold))
                    .foregroundColor(Theme.ink)
            }
        }
    }
}
