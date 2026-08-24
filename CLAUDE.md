# CLAUDE.md — BudgetWallet

Instructions and context for Claude Code when working in this repository.

## Working rules

- **Always ask for permission before running a command.** Show the exact command
  you want to run and why, then wait for approval — don't just execute it.
- This applies especially to anything that **deletes files outside this project**,
  or **reads/accesses anything outside this project's folder**. Flag those clearly
  and get explicit sign-off before running them.
- Prefer showing a diff or a clear description of a change before writing it,
  the same way you'd want a command reviewed.

## Project structure (condensed — see README.md for the full version)

```
BudgetWalletApp.swift   → creates the single BudgetStore, injects into ContentView
Models.swift             → Envelope, Debt structs + BudgetStore (the only source of
                            truth: @Published income/envelopes/debts, auto-saves to
                            UserDefaults on every change, exposes computed values
                            like totalAllocated/unallocated/sortedDebts and actions
                            like logSpend/addEnvelope/addDebt/startNewMonth)
ContentView.swift         → root layout: HeaderView (editable income) + tab picker
                            switching between EnvelopesView and DebtsView; renders
                            store.toast banners
EnvelopesView.swift       → envelope budgeting tab: summary cards + EnvelopeRow list,
                            reads/writes only through BudgetStore methods
DebtsView.swift           → debt payoff tab: summary cards + DebtRow list (sorted
                            highest interest first), same read/write-through-store
                            pattern
Theme.swift               → shared fonts + adaptive light/dark colors used by every
                            view (Theme.ink, Theme.mono(...), etc.)
Item.swift                → unused SwiftData leftover from Xcode's template; no
                            ModelContainer is wired up anywhere. Slated for removal.
```

Dependency direction: `BudgetWalletApp` creates `BudgetStore` → injects into
`ContentView` → `EnvelopesView` / `DebtsView` (both read/write the same store).
`Theme.swift` has no dependency on the store and is used everywhere for styling.

## Pending cleanup / commit plan (as of 2026-08-24)

Status: not yet executed — waiting on the user to clear a stale `.git/index.lock`
file and to approve each step below.

1. `git rm BudgetWallet/Item.swift` — remove the unused file.
2. Strip the Xcode auto-generated placeholder comments from the test files:
   - `BudgetWalletTests/BudgetWalletTests.swift`
   - `BudgetWalletUITests/BudgetWalletUITests.swift`
   - `BudgetWalletUITests/BudgetWalletUITestsLaunchTests.swift`
3. `git add -A`
4. `git commit -m "..."` — commit the README, .gitignore, dark-mode/color/keyboard
   fixes already made to Theme.swift, ContentView.swift, EnvelopesView.swift,
   DebtsView.swift, Models.swift, plus the Item.swift removal and test cleanup.
5. `git remote add origin https://github.com/GiftMonwa/BudgetWallet.git`
6. `git push -u origin main`

Note: `xcuserdata` / `.xcuserstate` files were checked and were never actually
committed to git in the first place, so no untracking is needed there — the
`.gitignore` already added covers them going forward.
