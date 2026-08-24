import SwiftUI

struct EnvelopesView: View {
    @EnvironmentObject var store: BudgetStore
    @State private var logForId: UUID? = nil
    @State private var logAmount: String = ""
    @State private var newEnvName: String = ""
    @State private var newEnvAmount: String = ""
    @FocusState private var newEnvAmountFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Summary row
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    SummaryCard(label: "Income", value: formatRandOrMasked(store.income, hidden: store.hideSensitiveInfo))
                    SummaryCard(label: "Allocated", value: formatRandOrMasked(store.totalAllocated, hidden: store.hideSensitiveInfo))
                    SummaryCard(
                        label: "Unallocated",
                        value: formatRandOrMasked(store.unallocated, hidden: store.hideSensitiveInfo),
                        accent: store.unallocated < 0 ? Theme.red : (store.unallocated > 0 ? Theme.green : Theme.ink)
                    )
                    SummaryCard(label: "Spent so far", value: formatRandOrMasked(store.totalSpent, hidden: store.hideSensitiveInfo))
                }

                // Envelope list
                VStack(spacing: 2) {
                    ForEach(store.envelopes) { env in
                        EnvelopeRow(
                            env: env,
                            isLogging: logForId == env.id,
                            logAmount: $logAmount,
                            onLogTap: {
                                logForId = (logForId == env.id) ? nil : env.id
                                logAmount = ""
                            },
                            onCommit: {
                                if let amt = Double(logAmount) {
                                    store.logSpend(envelopeId: env.id, amount: amt)
                                }
                                logForId = nil
                                logAmount = ""
                            },
                            onCancel: {
                                logForId = nil
                                logAmount = ""
                            },
                            onDelete: { store.removeEnvelope(env.id) }
                        )
                        Divider().background(Theme.line)
                    }
                }

                // Add envelope row
                VStack(alignment: .leading, spacing: 8) {
                    Rectangle()
                        .fill(Theme.border)
                        .frame(height: 1)
                        .padding(.top, 6)
                    HStack(spacing: 8) {
                        TextField("New envelope name", text: $newEnvName)
                            .font(Theme.mono(13))
                            .foregroundColor(Theme.ink)
                            .padding(8)
                            .background(Theme.cream)
                            .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.line))
                            .cornerRadius(3)
                        TextField("Amount", text: $newEnvAmount)
                            .keyboardType(.numberPad)
                            .font(Theme.mono(13))
                            .foregroundColor(Theme.ink)
                            .padding(8)
                            .frame(width: 90)
                            .background(Theme.cream)
                            .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.line))
                            .cornerRadius(3)
                            .focused($newEnvAmountFocused)
                            .toolbar {
                                ToolbarItemGroup(placement: .keyboard) {
                                    Spacer()
                                    Button("Done") { newEnvAmountFocused = false }
                                        .font(Theme.mono(13, weight: .semibold))
                                        .foregroundColor(Theme.ink)
                                }
                            }
                        Button {
                            if let amt = Double(newEnvAmount) {
                                store.addEnvelope(name: newEnvName, allocated: amt)
                                newEnvName = ""
                                newEnvAmount = ""
                            }
                        } label: {
                            Text("+ Add")
                                .font(Theme.mono(12))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(Theme.ink)
                                .foregroundColor(Theme.paper)
                                .cornerRadius(3)
                        }
                    }
                }

                // Footer
                HStack {
                    Text("Data is saved on your phone and private to you.")
                        .font(Theme.mono(10))
                        .foregroundColor(Theme.muted)
                    Spacer()
                    Button("Start new month") {
                        store.startNewMonth()
                    }
                    .font(Theme.mono(11))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.border))
                    .foregroundColor(Theme.inkSoft)
                }
                .padding(.top, 6)
                .padding(.bottom, 30)
            }
            .padding(.horizontal, 20)
        }
    }
}
