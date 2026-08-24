import Foundation
import SwiftUI
import Combine

private struct SavedState: Codable {
    var income: Double
    var envelopes: [Envelope]
    var debts: [Debt]
}

final class BudgetStore: ObservableObject {
    @Published var income: Double {
        didSet { save() }
    }
    @Published var envelopes: [Envelope] {
        didSet { save() }
    }
    @Published var debts: [Debt] {
        didSet { save() }
    }
    @Published var hideSensitiveInfo: Bool {
        didSet { UserDefaults.standard.set(hideSensitiveInfo, forKey: "hide-sensitive-info") }
    }
    @Published var toast: String? = nil

    private let key = "budget-wallet-state-v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: "budget-wallet-state-v1"),
           let decoded = try? JSONDecoder().decode(SavedState.self, from: data) {
            self.income = decoded.income
            self.envelopes = decoded.envelopes
            self.debts = decoded.debts
        } else {
            self.income = 35000
            self.envelopes = BudgetStore.defaultEnvelopes
            self.debts = BudgetStore.defaultDebts
        }
        self.hideSensitiveInfo = UserDefaults.standard.bool(forKey: "hide-sensitive-info")
    }

    func save() {
        let state = SavedState(income: income, envelopes: envelopes, debts: debts)
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func toggleHideSensitive() {
        hideSensitiveInfo.toggle()
    }

    func flash(_ message: String) {
        toast = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in
            if self?.toast == message { self?.toast = nil }
        }
    }

    // MARK: - Envelope actions

    func logSpend(envelopeId: UUID, amount: Double) {
        guard amount > 0, let idx = envelopes.firstIndex(where: { $0.id == envelopeId }) else { return }
        envelopes[idx].spent += amount
        let env = envelopes[idx]
        if env.remaining < 0 {
            flash("\(env.name) is now \(formatRand(abs(env.remaining))) over budget")
        } else {
            flash("Logged \(formatRand(amount)) to \(env.name)")
        }
    }

    func addEnvelope(name: String, allocated: Double) {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty, allocated > 0 else { return }
        envelopes.append(Envelope(name: name, allocated: allocated))
    }

    func removeEnvelope(_ id: UUID) {
        envelopes.removeAll { $0.id == id }
    }

    func startNewMonth() {
        for i in envelopes.indices { envelopes[i].spent = 0 }
        flash("New month started — all envelopes reset to zero spent")
    }

    // MARK: - Debt actions

    func addDebt() {
        debts.append(Debt(name: "New debt", balance: 0, rate: 0))
    }

    func removeDebt(_ id: UUID) {
        debts.removeAll { $0.id == id }
    }

    var sortedDebts: [Debt] {
        debts.sorted { $0.rate > $1.rate }
    }

    var totalAllocated: Double { envelopes.reduce(0) { $0 + $1.allocated } }
    var totalSpent: Double { envelopes.reduce(0) { $0 + $1.spent } }
    var unallocated: Double { income - totalAllocated }
    var totalDebt: Double { debts.reduce(0) { $0 + $1.balance } }

    // MARK: - Defaults (matches the original budget breakdown)

    static let defaultEnvelopes: [Envelope] = [
        Envelope(name: "Rent", allocated: 7500),
        Envelope(name: "Groceries", allocated: 3000),
        Envelope(name: "Transport", allocated: 2000),
        Envelope(name: "Medical aid", allocated: 2800),
        Envelope(name: "RA + life cover", allocated: 2100),
        Envelope(name: "iPhone", allocated: 1800),
        Envelope(name: "Sister", allocated: 1000),
        Envelope(name: "Family / Mom", allocated: 1000),
        Envelope(name: "Insurance (funeral + house)", allocated: 300),
        Envelope(name: "Subscriptions (Netflix, storage, other)", allocated: 970),
        Envelope(name: "Gym", allocated: 350),
    ]

    static let defaultDebts: [Debt] = [
        Debt(name: "Credit card", balance: 35000, rate: 24),
        Debt(name: "Clothing account", balance: 5000, rate: 22),
    ]
}
