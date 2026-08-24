import SwiftUI

struct HeaderView: View {
    @EnvironmentObject var store: BudgetStore
    @FocusState private var incomeFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("THE LEDGER")
                        .font(Theme.mono(10))
                        .tracking(2)
                        .foregroundColor(Theme.muted)
                    Text("Your Wallet")
                        .font(Theme.serif(30))
                        .foregroundColor(Theme.ink)
                }
                Button(action: store.toggleHideSensitive) {
                    Image(systemName: store.hideSensitiveInfo ? "eye.slash" : "eye")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.inkSoft)
                }
                .padding(.leading, 12)
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 3) {
                        Text("MONTHLY INCOME")
                            .font(Theme.mono(9))
                            .tracking(1)
                            .foregroundColor(Theme.muted)
                        Image(systemName: "pencil")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundColor(Theme.muted)
                    }
                    HStack(spacing: 2) {
                        Text("R")
                            .font(Theme.serif(18))
                            .foregroundColor(Theme.muted)
                        TextField("Income", value: $store.income, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .font(Theme.serif(20))
                            .foregroundColor(Theme.ink)
                            .frame(width: 90)
                            .focused($incomeFocused)
                            .toolbar {
                                ToolbarItemGroup(placement: .keyboard) {
                                    Spacer()
                                    Button("Done") { incomeFocused = false }
                                        .font(Theme.mono(13, weight: .semibold))
                                        .foregroundColor(Theme.ink)
                                }
                            }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Theme.cream)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(incomeFocused ? Theme.ink : Theme.border, lineWidth: incomeFocused ? 2 : 1)
                    )
                }
            }
            Rectangle()
                .fill(Theme.ink)
                .frame(height: 2)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 14)
    }
}
