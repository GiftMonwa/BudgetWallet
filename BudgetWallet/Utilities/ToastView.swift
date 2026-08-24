import SwiftUI

struct ToastView: View {
    let message: String

    var body: some View {
        Text(message)
            .font(Theme.mono(12))
            .foregroundColor(Theme.paper)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Theme.ink)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .padding(.top, 8)
            .transition(.move(edge: .top).combined(with: .opacity))
    }
}
