import SwiftUI

struct DebtsView: View {
    @EnvironmentObject var store: BudgetStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    SummaryCard(label: "Total debt", value: formatRandOrMasked(store.totalDebt, hidden: store.hideSensitiveInfo), accent: Theme.red)
                    SummaryCard(label: "Highest rate", value: store.sortedDebts.first.map { "\(Int($0.rate))%" } ?? "—")
                    SummaryCard(label: "Attack next", value: store.sortedDebts.first?.name ?? "—")
                }

                Text("Sorted highest interest first — pay minimums on the rest, throw every spare rand here.")
                    .font(Theme.mono(11))
                    .foregroundColor(Theme.muted)

                VStack(spacing: 2) {
                    ForEach(Array(store.sortedDebts.enumerated()), id: \.element.id) { index, debt in
                        DebtRow(rank: index + 1, debt: debt, store: store)
                        Divider().background(Theme.line)
                    }
                }

                Button("+ Add debt") {
                    store.addDebt()
                }
                .font(Theme.mono(12))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.border))
                .foregroundColor(Theme.inkSoft)
                .padding(.bottom, 30)
            }
            .padding(.horizontal, 20)
        }
    }
}
