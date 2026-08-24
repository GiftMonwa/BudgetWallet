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
│   ├── BudgetWalletApp.swift       # App entry point (@main)
│   ├── ContentView.swift           # Root screen: header + tab switcher
│   ├── EnvelopesView.swift         # Envelope budgeting tab
│   ├── DebtsView.swift             # Debt payoff tab
│   ├── Models.swift                # Data models + BudgetStore (app state)
│   ├── Theme.swift                 # Shared fonts and colors (light/dark aware)
│   ├── Item.swift                  # Unused SwiftData leftover from the Xcode template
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

**`Models.swift`** is the source of truth. It defines:
- `Envelope` and `Debt` — plain `Codable` structs for the two kinds of data the app
  tracks.
- `BudgetStore` — an `ObservableObject` holding `@Published income`, `envelopes`,
  and `debts`. Any view holding a reference to it (via `@EnvironmentObject` or
  `@ObservedObject`) automatically redraws when these change. Every mutation
  (`didSet`) triggers `save()`, which encodes the whole state to JSON and writes it
  to `UserDefaults` — this is the entire persistence layer. It also exposes
  computed values views rely on (`totalAllocated`, `unallocated`, `sortedDebts`,
  `totalDebt`, …) and the actions views call (`logSpend`, `addEnvelope`, `addDebt`,
  `startNewMonth`, …), so the views themselves stay free of business logic.

**`ContentView.swift`** is the root layout. Its `HeaderView` shows the title and an
editable "monthly income" field bound straight to `store.income`. Below that, a
segmented `Picker` swaps between `EnvelopesView` and `DebtsView` depending on which
tab is selected. It also renders the toast banner whenever `store.toast` is set
(e.g. after logging a spend or going over budget).

**`EnvelopesView.swift`** reads `store.envelopes` to build the summary cards
(Income / Allocated / Unallocated / Spent) and the list of `EnvelopeRow`s. Adding an
envelope, logging spend, deleting one, or starting a new month all call straight
into the corresponding `BudgetStore` method — the view never mutates data itself.

**`DebtsView.swift`** mirrors the same pattern for debts: it reads
`store.sortedDebts` (debts ordered highest interest rate first) to build the
summary cards and `DebtRow` list, and each row's balance/rate/name fields write
back into `store.debts` through a `Binding` built from the row's own helper
functions.

**`Theme.swift`** has no dependency on the store — it's a static namespace of
fonts and colors that every other view file imports implicitly (all files share one
module) and calls as `Theme.ink`, `Theme.mono(...)`, etc. Colors are defined as
adaptive `Color` values that switch automatically between light and dark variants
based on the system appearance setting.

**`Item.swift`** is left over from Xcode's default project template (it uses
SwiftData's `@Model`) but nothing in the app currently references it — there's no
`ModelContainer` wired up in `BudgetWalletApp.swift`. It's safe to delete unless
you plan to adopt SwiftData later.

In short, the dependency direction is:

```
BudgetWalletApp
   └─ creates BudgetStore, injects into ─▶ ContentView
                                              ├─▶ HeaderView (reads/writes store.income)
                                              ├─▶ EnvelopesView ─▶ EnvelopeRow, SummaryCard
                                              └─▶ DebtsView ─▶ DebtRow, SummaryCard

Models.swift (BudgetStore, Envelope, Debt)  ◀── read/written by every view above
Theme.swift (fonts & colors)                ◀── used by every view above
```

## Running the app

1. Open `BudgetWallet.xcodeproj` in Xcode.
2. Select an iOS Simulator (e.g. "iPhone 17") from the scheme/destination dropdown
   next to the Run button.
3. Press `⌘R`.

To run on a physical device instead, select the `BudgetWallet` target →
**Signing & Capabilities** and choose a development team under **Team** (a free
personal team works fine), then select your device as the destination.
