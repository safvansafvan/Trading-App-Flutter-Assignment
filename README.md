# Trading App (Flutter)

A mock trading app with a simulated live market: **watchlists**, a **live
prices** market overview, a **buy/sell ticket** with a persistent wallet, and
**holdings** with live P&L. There is no backend. A built-in feed produces the
prices, and everything you do (watchlists, wallet, holdings, orders) survives
an app restart.

| Market | Watchlist | Holdings | Ticket | Orders |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/market.png" width="160"> | <img src="docs/screenshots/watchlist.png" width="160"> | <img src="docs/screenshots/holdings.png" width="160"> | <img src="docs/screenshots/ticket.png" width="160"> | <img src="docs/screenshots/orders.png" width="160"> |

> The screenshots are rendered from the real widget tree on a phone-sized
> viewport. Prices in them come from the same feed engine the app uses.

---

## Quick start

```bash
flutter pub get
flutter run
```

That is all that is needed. There are no keys, no servers and no code
generation.

- **Flutter** 3.41.x (stable) · **Dart** ^3.11.5 (see `pubspec.yaml`)
- Runs on any Android or iOS device or emulator. The repo ships the `android/`
  and `ios/` runners. For desktop or web, add the platform once, for example
  `flutter create --platforms=linux .`, then `flutter run -d linux`. I booted
  the app that way on Linux desktop while building it.

```bash
flutter analyze   # static analysis, zero issues
flutter test      # 176 tests: unit, cubit, widget and architecture tests
```

### Things to try in the first minute

1. **Market** tab: ten stocks tick and flash green or red. Tap the tune icon
   (top right) to change the tick rate. 20/s and 50/s are the stress levels.
2. Tap any stock to open the **ticket**. Enter a quantity and watch the order
   value follow the live price. Buy it.
3. **Holdings** tab: the position is there with live P&L. The summary on top
   equals the sum of the rows. Re-sort with the chips.
4. **Orders** tab: wallet balance and history. The ⋮ menu has *Reset account*.
5. Kill the app and reopen it. Wallet, holdings, orders and watchlists are
   still there.

---

## Features and where each requirement lives

### 1. Watchlist
- **Multiple watchlists**: create with *+ New*, rename and delete from the ⋮
  menu. Up to 10, with names up to 24 characters. Names are validated (empty,
  duplicate and over-long names are rejected).
- **Add stocks** through a multi-select picker of the 10 stocks (*Add N
  stocks*). **Remove** by swiping left, with an *Undo* toast that puts the
  stock back where it was.
- **Reorder** by dragging the handle.
- Each row shows symbol, LTP, change and change %, updating in place.
- **Persisted** across restarts, with a starter list on first launch.
- Tapping a row opens the **ticket pre-filled** with that stock.
- **Empty states** for "no watchlists" and "no stocks in this list".
- Rows are bound to a **symbol**, not to a list position. After a reorder each
  row still shows its own stock's price, and the same stock in two lists shows
  an identical price at any instant because both read the one feed.
  (`watchlist_screen_test.dart` drags a row and then asserts every row against
  its own quote.)

### 2. Live prices (mock feed)
- The market tab shows RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT,
  BHARTIARTL and AXISBANK.
- Cells **flash green or red** on an up or down tick (`PriceFlash`, an
  `AnimationController`, 450 ms).
- **Tick rate is configurable** (1, 2, 5, 10, 20 or 50 ticks per second *per
  stock*) from the *Feed settings* sheet, which also has a live "ticks
  generated / UI updates" counter and a pause/resume button. 20/s and 50/s
  mean 200 and 500 ticks per second across the ten stocks.
- The feed is the **single source of price data**. Market, watchlist, holdings
  and ticket all read from it, and order execution reads it directly.
- **Only affected cells rebuild.** See [the feed design](#the-mock-market-feed).
- Returning to a tab always shows current prices. Only the visible tab is built,
  so nothing is ever stale.

### 3. Buy / Sell ticket
- Opens pre-filled with the stock. Side toggle (Buy/Sell) and quantity
  field, with −/+ steppers and a **Max** shortcut (largest affordable quantity
  when buying, shares held when selling).
- Shows **live LTP** and **projected order value** (quantity × LTP) updating on
  every tick, plus available balance and balance after the order.
- **Validation** runs on every keystroke *and* on every price tick, with inline
  errors that block the submit button:
  - fractional (`2.5`), negative (`-4`), zero and non-numeric quantity
  - quantity above the safety cap (100,000)
  - buy: order value above the wallet balance
  - sell: quantity above what you hold, or a stock you do not hold
- **Executes at the LTP at the moment of submission**, not the price on screen
  a few hundred milliseconds earlier. The order reads the live book when you
  tap Buy. A test submits against a deliberately stale UI to prove it.
- Deducts or credits the wallet, updates the holding, records the order, then
  shows a **confirmation screen** with shortcuts to Holdings and Orders.
- Wallet, holdings and order history are **persisted**.

### 4. Holdings
- Per holding: symbol, quantity, average cost, LTP, current value, P&L in ₹
  and %, all live.
- **Sort** by P&L (default, highest first), symbol, or current value. Tap the
  active chip again to flip the direction.
- **Summary** card on top: invested, current value, total P&L (₹ and %). It is
  computed from the very rows shown, in one pass, so it always equals their sum.
- Tap a row to open the ticket. **Empty state** with an *Explore market*
  button. Selling a holding to zero removes the row. Holdings persist.
- Stays smooth with all ten stocks held at 50 ticks/s. See the notes below.

---

## Architecture

Clean architecture per feature, in the same shape as the reference project
(`accukount_pharma`): `data` → `domain` ← `presentation`. The domain layer
depends on nothing.

```
lib/
├── main.dart                    # providers, lifecycle gate, app root
├── core/
│   ├── app_config/              # every tunable constant (feed speed, wallet, limits)
│   ├── constants/               # enums, storage keys, stock seed data
│   ├── di/                      # get_it composition root
│   ├── extension/               # number / date / string helpers
│   ├── routes/                  # AppNavigation + page transitions
│   ├── theme/                   # AppColors, AppSize, AppTheme, Responsive
│   └── utils/                   # Money, formatters, local storage, ResponseModel, UiMessage
└── features/
    ├── market/                  # the feed
    │   ├── data/                #   MockMarketDataSource (engine), repository impl
    │   ├── domain/              #   Stock, Quote, FeedMetrics, MarketRepository
    │   └── presentation/        #   MarketCubit, FeedSettingsCubit, screens, widgets
    ├── watchlist/               # data + domain + presentation (Cubits, picker, rows)
    ├── trading/                 # Ledger aggregate, ValidateOrder, PlaceOrder, Ticket/Orders cubits
    ├── holdings/                # BuildPortfolio use case, HoldingsCubit, screen, tiles
    ├── home/                    # bottom navigation shell
    └── widgets/                 # shared UI: KLabel, KButton, KChip, PriceFlash, empty states…
```

Every feature follows `data/{models,datasource,repository}`,
`domain/{entities,repository,usecases}` and
`presentation/{cubit,screens,widgets}`. A screen only composes widgets, and
every component lives in its own file under `widgets/`.

**State management: Cubit only** (`flutter_bloc`).
- There is **no `setState` anywhere in `lib/`**, and no Bloc event classes.
  `test/architecture_test.dart` fails the build if either appears.
- The same test enforces the layering: `domain/` imports no Flutter, `data/`
  or `presentation/` code, and `presentation/` never reaches into a data source
  or model.
- Animations (`PriceFlash`) use an `AnimationController` driven through
  `AnimatedBuilder`, so they need no `setState` either.
- One-shot UI messages (toasts, errors) travel as `UiMessage` objects with a
  unique id, shown by a `BlocListener`, so a rebuild never replays one.

**Dependency injection:** `get_it`, with a single `setup()` that wires
storage → feed → repositories → use cases. Cubits receive repositories through
their constructors, which is what lets the tests swap in a deterministic feed.

---

## The mock market feed

`features/market/data/datasource/mock_market_datasource.dart`

**Two clocks, deliberately decoupled:**

1. **Tick clock**: the engine wakes every 20 ms and generates an *exact*
   integer budget of ticks (`rate × stocks × elapsed`). It applies them to the
   live price book immediately. At 50/s/stock that is 500 ticks per second, and
   no tick is ever dropped or skipped.
2. **Publish clock**: at most every 100 ms the engine emits **one coalesced
   snapshot containing only the symbols that changed**.

So the cost of the UI is bounded (≤ 10 publications per second) no matter how
fast the feed runs, while the *live book*, which order execution reads, is
always exactly current.

**Realism:**
- Prices move on the **NSE ₹0.05 tick grid** and never leave the **±10 %
  circuit band** around the previous close.
- Gaussian steps (Box–Muller) with a small volatility and weak mean reversion,
  so a long session stays in a believable intraday range instead of random-
  walking away.
- A catch-up cap (250 ms) stops a stalled app from replaying a burst of old
  ticks when it wakes up.
- The feed **pauses when the app goes to the background** and resumes on return
  (`AppLifecycleGate`). A manual pause from the settings sheet is respected and
  is not overridden by a resume.

**Rebuild discipline (why it is smooth):**
- `MarketCubit` holds the quotes map. Each row is a
  `BlocSelector<MarketCubit, …, Quote?>` selecting **its own symbol**, so a
  tick rebuilds only the rows whose quote changed. List widgets rebuild only
  when the *set or order* of symbols changes.
- Rows carry `ValueKey(symbol)`. The holdings list, which re-sorts live, also
  maps keys to item indexes (`findItemIndexCallback`), so a re-sort moves
  existing elements instead of recreating them. A row's flash animation stays
  attached to its own stock.
- Each tile sits in a `RepaintBoundary`, and numbers use tabular figures so
  digits do not jitter horizontally as they change.

Every constant above is in `lib/core/app_config/app_config.dart`.

---

## Money and numbers

Floating point is never used for money.

- **`Money` is an integer number of paise** (`lib/core/utils/money.dart`).
  Addition, subtraction and `price × quantity` are exact integer arithmetic.
- Division (average cost) uses `roundedDiv`, rounding half away from zero.
  Percentages are carried as **basis points** (integers) and only formatted
  into text at the very edge.
- Display uses **Indian digit grouping**: `₹12,34,567.89`.
- **Cost basis is stored as the total amount invested**, and average cost is
  derived from it. Storing a rounded average would let `qty × avg` drift from
  what was actually paid. Selling part of a position reduces the invested
  amount in exact proportion, so P&L stays correct across partial sells.
- Quantities are parsed as integers. `2.5`, `-4`, `0` and `abc` are all
  rejected before any maths happens.

---

## Persistence and consistency

- `shared_preferences`, as JSON, behind a small `LocalStorage` wrapper, with
  one key for watchlists and one for the whole ledger (`watchlists_v1`,
  `ledger_v1`).
- **Wallet + holdings + orders are one aggregate (`Ledger`).** An order
  produces a *new* ledger that either contains every change or does not exist
  at all. That ledger is **written to disk first and swapped in memory only if
  the write succeeds**, so a failed save can never leave memory and disk
  disagreeing.
- Writes are **serialised** through a future-chain lock. Two taps in quick
  succession cannot interleave, and the second order is validated against the
  result of the first.
- Corrupt or missing data falls back to a clean default instead of crashing.
  Watchlist data is sanitised on load (unknown symbols dropped, duplicates
  removed).
- Watchlist edits are **optimistic**: the UI updates instantly and reverts
  with a message if the save fails.

---

## Edge cases handled

| Area | Case | Behaviour |
| --- | --- | --- |
| Ticket | fractional, negative, zero or non-numeric quantity | inline error, submit disabled |
| Ticket | buy above balance / sell above holding / sell unheld stock | inline error, submit disabled |
| Ticket | price moves while the form is open | value and validation re-evaluated every tick |
| Ticket | price moves between tap and execution | fills at the live price at execution |
| Ticket | double-tap on submit | second tap ignored while submitting |
| Ticket | save fails | no state change, error shown |
| Holdings | sell to zero | row removed, summary updated |
| Holdings | equal P&L / value | stable tie-break by symbol, rows never shuffle |
| Holdings | no holdings | empty state with a way to the market |
| Holdings | narrow screen or large system font | sort chips wrap rather than overflow |
| Watchlist | empty name, duplicate name, over-long name | rejected with a message |
| Watchlist | last list deleted | empty state with *create a watchlist* |
| Watchlist | corrupt stored data | falls back to the starter list |
| Feed | 50 ticks/s/stock, all ten held | UI updates bounded at 10 Hz |
| Feed | app backgrounded | feed pauses and resumes |
| App | restart | everything restored from disk |

---

## Testing

`flutter test` runs **176 tests**, in-process with no devices needed. The feed
is driven by hand (`advance(Duration)`), so the tests are deterministic and do
not use real timers.

| Area | What is verified |
| --- | --- |
| `core/money_test` | rounding, grouping, parsing, basis points, signs |
| `market/mock_market_datasource_test` | tick grid, circuit band, exact tick budget, coalescing, determinism, pause/resume, rate change |
| `market/market_cubit_test` | full snapshot of all 10 stocks at start, a new state per publication, no stale prices for a re-created cubit, tick-rate clamping, background pause/resume |
| `watchlist/*` | entity operations, persistence and sanitising, cubit (optimistic + revert), screen: reorder keeps price binding, same stock in two lists identical |
| `trading/validate_order_test` | every validation rule and boundary |
| `trading/ledger_test` | buy/sell maths, average cost, partial sells, sell to zero, realised P&L, history cap |
| `trading/trading_repository_test` | atomic persistence, failed-write rollback, serialised concurrent orders, restart |
| `trading/ticket_cubit_test` and `ticket_screen_test` | live LTP and value, validation on tick, execution at live price with a stale UI, confirmation |
| `holdings/build_portfolio_test` | valuation, sorts and direction, tie-break, summary equals the sum of rows over many price sets, re-ranking as prices move, missing quote |
| `holdings/holdings_cubit_test` | buy/sell lifecycle, live following, summary invariant over 60 ticks with all ten held, sort toggling, restart |
| `holdings/holdings_screen_test` | empty state, row content, live updates, summary equals rows with all ten held, sort chips, tap to ticket |
| `architecture_test` | no `setState`, no Bloc events, layering rules |

---

## Assumptions and decisions

- **Selling credits the wallet** with `price × quantity` at the execution price.
  Realised P&L is recorded on the order. There are no brokerage, tax or margin
  rules. This is a simulation.
- **Market orders only.** No limit or stop orders, and no short selling.
- The **tick rate is a session setting** and is not persisted. The app always
  starts at the default of 5 ticks/s/stock.
- The feed is a **random walk**, not real market data. Previous close is the
  seed price for the session, so "change" is relative to that.
- **Starting balance is ₹10,00,000.** *Reset account* in the Orders menu
  restores it and clears holdings and history.
- Order history keeps the latest 500 orders. Order ids keep increasing
  (`ORD-000001`…) even after old orders are trimmed.
- `google_fonts` was deliberately **not** used, to avoid a network font fetch.
  The default platform font is used with tabular figures for numbers.

---

## Walkthrough script (≈ 5 minutes)

A suggested path for the demo video:

1. **Market** *(0:00)*: show the ten stocks flashing. Open *Feed settings* and
   point at the live counters. Switch to **50/s** and show it stays smooth, then
   back to 5/s.
2. **Watchlist** *(0:45)*: create a second list, add stocks with the picker,
   drag to reorder and point out each row keeps its own price. Swipe to
   remove, then *Undo*. Rename and delete a list.
3. **Ticket** *(1:45)*: open a stock from the watchlist and type `2.5`, `-4`
   and `0` to show the errors. Enter a huge quantity to show the balance error.
   Enter a valid quantity and watch the value tick. Buy it and show the
   confirmation.
4. **Holdings** *(2:45)*: show the position and its live P&L, then buy a few
   more stocks. Show the summary equals the rows. Switch the sort to Symbol and
   Value, tapping again to flip. Sell a position to zero and show the row go.
   Try selling more than you hold to show that error.
5. **Persistence** *(3:45)*: open *Orders* for the wallet and history. Fully
   close and reopen the app and show watchlists, wallet, holdings and orders
   intact.
6. **Code** *(4:15)*: show the folder structure, `Money`, the feed engine's two
   clocks, and `architecture_test.dart`.

---

## Project conventions

- Cubit-only state management. No `setState`, enforced by a test.
- `flutter analyze` is clean, with lints such as `prefer_single_quotes`,
  `always_use_package_imports`, `prefer_const_constructors` and
  `unawaited_futures`.
- Commits are small and use `feat:`, `update:` and `fix:` prefixes.
