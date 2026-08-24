import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: BudgetStore
    @State private var tab: Int = 0

    var body: some View {
        ZStack(alignment: .top) {
            Theme.paper.ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView()

                Picker("", selection: $tab) {
                    Text("Envelopes").tag(0)
                    Text("Debt payoff").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)

                if tab == 0 {
                    EnvelopesView()
                } else {
                    DebtsView()
                }
            }

            if let toast = store.toast {
                ToastView(message: toast)
                    .animation(.easeInOut, value: store.toast)
                    .zIndex(1)
            }
        }
    }
}
