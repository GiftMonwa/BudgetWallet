import Foundation

func formatRand(_ value: Double) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = 0
    formatter.groupingSeparator = " "
    let number = formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    return "R\(number)"
}

func formatRandOrMasked(_ value: Double, hidden: Bool) -> String {
    hidden ? "••••" : formatRand(value)
}
