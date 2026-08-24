import SwiftUI

struct EnvelopeRow: View {
    @EnvironmentObject var store: BudgetStore
    let env: Envelope
    let isLogging: Bool
    @Binding var logAmount: String
    let onLogTap: () -> Void
    let onCommit: () -> Void
    let onCancel: () -> Void
    let onDelete: () -> Void
    @FocusState private var logAmountFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(env.name)
                    .font(Theme.mono(14, weight: .semibold))
                    .foregroundColor(Theme.ink)
                Spacer()
                Text(env.isOver ? "\(formatRand(abs(env.remaining))) over" : "\(formatRand(env.remaining)) left")
                    .font(Theme.mono(12))
                    .foregroundColor(env.isOver ? Theme.red : Theme.inkSoft)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3).fill(Theme.line)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(env.isOver ? Theme.red : Theme.green)
                        .frame(width: geo.size.width * CGFloat(env.progress))
                }
            }
            .frame(height: 6)

            HStack {
                Text("\(formatRandOrMasked(env.spent, hidden: store.hideSensitiveInfo)) of \(formatRandOrMasked(env.allocated, hidden: store.hideSensitiveInfo))")
                    .font(Theme.mono(10))
                    .foregroundColor(Theme.muted)
                Spacer()
                Button("Log spend", action: onLogTap)
                    .font(Theme.mono(11))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .overlay(RoundedRectangle(cornerRadius: 2).stroke(Theme.ink))
                    .foregroundColor(Theme.ink)
                Button(action: onDelete) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.red)
                }
            }

            if isLogging {
                HStack(spacing: 8) {
                    TextField("Amount", text: $logAmount)
                        .keyboardType(.numberPad)
                        .font(Theme.mono(13))
                        .foregroundColor(Theme.ink)
                        .padding(7)
                        .frame(width: 100)
                        .background(Theme.cream)
                        .overlay(RoundedRectangle(cornerRadius: 2).stroke(Theme.line))
                        .cornerRadius(2)
                        .focused($logAmountFocused)
                        .toolbar {
                            ToolbarItemGroup(placement: .keyboard) {
                                Spacer()
                                Button("Done") { logAmountFocused = false }
                                    .font(Theme.mono(13, weight: .semibold))
                                    .foregroundColor(Theme.ink)
                            }
                        }
                    Button("Add", action: onCommit)
                        .font(Theme.mono(12))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Theme.ink)
                        .foregroundColor(Theme.paper)
                        .cornerRadius(2)
                    Button("Cancel", action: onCancel)
                        .font(Theme.mono(12))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .overlay(RoundedRectangle(cornerRadius: 2).stroke(Theme.border))
                        .foregroundColor(Theme.inkSoft)
                }
            }
        }
        .padding(.vertical, 10)
    }
}
