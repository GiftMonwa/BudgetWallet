import SwiftUI

struct SummaryCard: View {
    let label: String
    let value: String
    var accent: Color = Theme.ink

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(Theme.mono(9))
                .tracking(1)
                .foregroundColor(Theme.muted)
            Text(value)
                .font(Theme.serif(18))
                .foregroundColor(accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.cream)
        .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.line))
    }
}
