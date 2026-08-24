# BudgetWallet

A personal budgeting app for iOS built with SwiftUI. BudgetWallet is split into two
tools: an **envelope budgeting** screen (allocate your monthly income into spending
categories and log spend against each one) and a **debt payoff** screen (list your
debts and see them ranked highest-interest-first, avalanche-method style). All data
is stored locally on-device — nothing leaves your phone.

## Folder structure

```
BudgetWallet/                       # Repo root — open BudgetWallet.xcodeproj in Xcode
├── BudgetWallet.xcodeproj/         # Xcode project file (build settings, targets)
├── BudgetWallet/                   # App source (the "BudgetWallet" target)
│   ├── App/                        # App entry point & root layout
│   │   ├── BudgetWalletApp.swift   # @main entry point
│   │   ├── ContentView.swift       # Root screen: header + tab switcher
│   │   └── HeaderView.swift        # Header with income field + hide toggle
│   ├── Features/                   # Feature-grouped views
│   │   ├── Envelopes/
│   │   │   ├── EnvelopesView.swift # Envelope budgeting tab
│   │   │   ├── EnvelopeRow.swift   # Single envelope row
│   │   │   └── SummaryCard.swift   # Summary stat cards
│   │   └── Debts/
│   │       ├── DebtsView.swift     # Debt payoff tab
│   │       └── DebtRow.swift       # Single debt row
│   ├── Models/                     # Data structures & state
│   │   ├── BudgetStore.swift       # @ObservableObject with all state + actions
│   │   ├── Envelope.swift          # Envelope data model
│   │   └── Debt.swift              # Debt data model
│   ├── Utilities/                  # Shared utilities
│   │   ├── Theme.swift             # Fonts & colors (light/dark aware)
│   │   ├── Formatters.swift        # formatRand() + formatting helpers
│   │   └── ToastView.swift         # Toast notification component
│   └── Assets.xcassets/            # App icon, accent color
├── BudgetWalletTests/              # Unit test target (Swift Testing)
├── BudgetWalletUITests/            # UI test target (XCTest)
└── README.md
```

## How the files feed into each other

**`BudgetWalletApp.swift`** is where the app starts. It creates a single
`BudgetStore` instance and hands it to `ContentView` as an `@EnvironmentObject`.
Because it's injected at the very top of the view hierarchy, every screen below can
read and write the same shared state without it being passed down manually.

**`Models/`** folder contains the source of truth:
- `Envelope.swift` and `Debt.swift` — plain `Codable` structs for the app's data.
- `BudgetStore.swift` — an `@ObservableObject` holding `@Published income`, 
  `envelopes`, `debts`, `hideSensitiveInfo`, and `toast`. Every mutation (`didSet`) 
  triggers `save()`, which encodes the whole state to JSON and persists it to 
  `UserDefaults`. The store also exposes computed values (`totalAllocated`, 
  `unallocated`, `sortedDebts`, `totalDebt`, …) and actions (`logSpend`, 
  `addEnvelope`, `addDebt`, `startNewMonth`, `toggleHideSensitive`, …), so views 
  stay free of business logic.

**`App/ContentView.swift`** is the root layout. It holds a tab picker that swaps 
between `EnvelopesView` and `DebtsView`, and renders the toast banner whenever 
`store.toast` is set.

**`App/HeaderView.swift`** shows the title, an editable "monthly income" field 
bound to `store.income`, and a hide/show toggle that sets `store.hideSensitiveInfo`. 
Income displays as "••••" when hidden.

**`Features/Envelopes/`** contains the envelope budgeting tab:
- `EnvelopesView.swift` — reads `store.envelopes` and builds summary cards and the 
  envelope list.
- `EnvelopeRow.swift` — a single envelope with progress bar, spend logging, and 
  delete button. Shows allocated amounts as "••••" when sensitive info is hidden.
- `SummaryCard.swift` — displays stat cards (Income / Allocated / Unallocated / Spent).

**`Features/Debts/`** contains the debt payoff tab:
- `DebtsView.swift` — reads `store.sortedDebts` (highest interest first) and builds 
  summary cards and the debt list.
- `DebtRow.swift` — a single debt with editable name/balance/rate fields. Shows 
  balances as "••••" when sensitive info is hidden.

**`Utilities/`** contains shared utilities:
- `Theme.swift` — static namespace of fonts and colors (light/dark aware). Called as 
  `Theme.ink`, `Theme.mono(...)`, etc.
- `Formatters.swift` — `formatRand()` and other formatting helpers.
- `ToastView.swift` — reusable toast notification component.

Dependency direction:

```
BudgetWalletApp
   └─ creates BudgetStore, injects into ─▶ ContentView
                                              ├─▶ HeaderView (reads/writes store.income, store.hideSensitiveInfo)
                                              ├─▶ EnvelopesView ─▶ EnvelopeRow, SummaryCard
                                              └─▶ DebtsView ─▶ DebtRow, SummaryCard

Models/ (BudgetStore, Envelope, Debt)    ◀── read/written by every view above
Utilities/ (Theme, Formatters, ToastView) ◀── used by every view above
```

## Privacy: Hiding Sensitive Information

Tap the **eye icon** in the header to toggle between showing and hiding sensitive 
amounts. When hidden:
- Monthly income displays as `••••`
- Allocated budget amounts in envelopes display as `••••`
- Debt balances display as `••••`

Interest rates, names, and spending progress remain visible (they're less sensitive). 
The preference is saved to the device and persists across app launches.

## Running the app

1. Open `BudgetWallet.xcodeproj` in Xcode.
2. Select an iOS Simulator (e.g. "iPhone 17") from the scheme/destination dropdown
   next to the Run button.
3. Press `⌘R`.

To run on a physical device instead, select the `BudgetWallet` target →
**Signing & Capabilities** and choose a development team under **Team** (a free
personal team works fine), then select your device as the destination.
