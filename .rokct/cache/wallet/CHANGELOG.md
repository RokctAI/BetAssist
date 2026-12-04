## 1.12.0

- feat: send, receive, top-up and loan sheets open through base_sdk's shared app sheet (showAppSheet) with the shared head (AppSheetHead), instead of showCustomModalBottomSheet and their own handle and title (Ray, 29 Nov: no old-style modals). Receive no longer paints its own light box in dark mode.

## 1.11.0

- feat: the transaction detail sheet opens on the shared app sheet (showAppSheet with AppSheetHead) instead of a hand-made sheet shell. The WalletRowDetailSheet API is unchanged. Needs base_sdk 1.118.2.

## 1.10.0

- feat: the remove-card confirmation opens in the shared app sheet (base_sdk app_sheet.dart) as a danger question instead of an AlertDialog; same wording and buttons. Needs base_sdk 1.118.2.

## 1.9.5

- feat(i18n): Afrikaans copy for 30 translation keys this SDK uses and English copy for 12, so both languages are complete. No behaviour change in English except proper wording where a key was humanized.

## 1.9.4

- chore(render): render fragment `templates/render/wallet.render.yaml` binds the tour screens (wallet_topup, wallet_history) to their route views so the render strip can draw them from the tour plan. Templates only; no code change.

## 1.9.3

- fix(loading): page-level spinners replaced by the base_sdk shimmer `Loading()` (Ray, 2026-11-13: "Remove spinners where you can and use shimmers in the apps").

## 1.9.2

- chore(compliance): compliance-ignore comments with reasons for the sdk_validator --compliance findings; no behaviour change.

## 1.9.1

* chore(guide): version for the coach-mark guide mounted on this SDK's primary page (base_sdk GuideHost and GuideAnchor). The mount landed without a version change. Needs base_sdk >= 1.92.0.

## 1.9.0

* feat(topup): "Pay with a new card". It opens the payment gateway's own
  card page (PayFast or Paystack) with no order behind it, and the money
  reaches the wallet once the gateway confirms the payment.
* feat(topup): "Save this card for automatic renewals", off until the
  payer ticks it. Ticking shows the consent: renewals are charged to the
  card automatically, with no reminder before each charge, and the card
  can be removed in the wallet under Saved cards. The server records the
  consent on the card.
* feat(wallet): the wallet page lists saved cards, each with a remove
  button. Cards that pay renewals say so.
* feat(wallet): tapping a wallet row opens its details. Another SDK can add
  to them through `WalletHistoryPage.rowDetailBuilder`; lms_sdk shows the
  billing record (student, plan, period) behind a subscription payment.
* New strings go through new tr_keys with bundled English; no base_sdk
  change. New dependency: webview_flutter (base_sdk's pin).

## 1.8.0

* fix(topup): "Top up now" / "Pay with new card" is gone. It opened a card
  list with no way to add a card, and crashed in supacharge. There is no
  card form yet (it needs the payment gateway's own card page), so a
  top-up uses a card saved at a checkout. With no saved card, the page
  says so. The default card is preselected.
* fix(topup, send): no double charges. Each top-up and phone send carries
  a one-time key; a retry of the same top-up or send reuses it, and the
  server answers the first result instead of charging or paying again.
* fix(topup, send): the wallet card shows the new balance straight after a
  top-up or a send.
* fix(currency): the top-up, send and receive screens show the backend's
  currency symbol. Rand ("R") is only the fallback.
* docs: the README describes the package instead of the Flutter template.

## 1.7.3

* fix(wallet): the Loan button shows only in apps that have a loan screen
  (polaris today). In supacharge it showed but did nothing. It also needs
  lending to be enabled, as before.

## 1.7.2

* fix(icons): Material `Icons.*` replaced with Remixicon (`Remix.*`) per
  the fleet icon standard; adds the `remixicon: ^1.4.1` dependency.

## 1.7.1

* fix(topup): "Pay with new card" no longer calls process_wallet_top_up
  without a card. It opens the host card-capture screen, then charges the
  newly saved card. The backend has no redirect top-up.

## 1.7.0

* Demo runs the real wallet-history fetch through base_sdk 1.73.0's
  `DemoGatewayInterceptor`: `WalletSdkDependencies` registers
  `assets/demo/wallet`, whose `api.user.get_wallet_history.json` carries
  the same five-row ledger. Deleted `DemoWalletHistory` and the history
  page's demo branches. Requires base_sdk 1.73.0.

## 1.6.6

* Dark mode: the receive screen amount chips and active claim card now use
  `AppStyle.cardFor(brightness)` instead of a fixed white fill.

## 1.6.5

* fix(send): the Send money sheet follows light/dark mode; typed text is
  readable in both.
* feat(topup): Top-up opens as a modal sheet like Send
  (`WalletTopUpPage.showAsSheet`); the /wallet-topup route is unchanged.

## 1.6.4

* **Fix: wallet history compiles against base_sdk >= 1.65.0.** `base_sdk`
  deleted `AppConstants.isDemo` (the `--dart-define=IS_DEMO=true` build
  flag) in 1.65.0, but `WalletHistoryPage` still read it in five places, so
  any host that composes this SDK - supacharge reaches it transitively
  through payments_sdk - died at the kernel snapshot with `Member not
  found: 'isDemo'`, taking the Android and Windows builds with it. All five
  reads now ask `DemoSession.demoActive`, base_sdk's one demo switch (the
  guided-tour build OR a live server-marked demo session), which is what
  every one of these sites meant: serve the in-app seed because there is no
  backend to ask. None of the five was a tour-only check, so none became
  `AppConstants.isTour`. Each site reads the switch where the decision is
  taken - at the fetch in `initState`, once per `build` for the bound rows
  and the spinner, and inside the pull-to-refresh and load-more callbacks -
  rather than caching it at construction, so a demo session activated by a
  sign-in after the page mounted is honoured. Behaviour is unchanged in a
  real session and under the tour.

## 1.6.3

* **Fix: top-up and history pages now follow the app's colour mode.**
  Both pages pinned light-only tokens (`bgGrey` grounds, `white` cards,
  `black` ink and dividers, `borderColor` strokes, `textGrey` secondary
  text, and `isDarkMode: false` on their bottom sheets), so the guided
  tour captured them light while the rest of the app was dark. They now
  read base_sdk's mode-resolving tokens (`surfaceDark`, `cardDark`,
  `strokeDark`, `textPrimary`, `textDarkSecondary`, `AppStyle.isDark`)
  and render correctly in both modes. Brand-on-primary labels (white on
  the primary buttons) are unchanged.

## 1.6.2

* **Fix: wallet history no longer shows a permanent spinner in demo
  builds;** the loading flag is ignored when the demo history is bound
  (`isLoadingHistory` defaults to `true` and the demo path never fetched).

## 1.6.1

* **Wallet history header no longer overflows on tablets.** The
  `CommonAppBar` child on `/wallet-history` stacked a rigid
  `55.verticalSpace` above the Transactions/Top-up/Send row, but the app
  bar's box is `76.h` plus the status-bar inset less `20.h` of padding, so
  the row only ever had `1.h + inset` of room. Wherever ScreenUtil scales
  1:1 (any window >= 600 dp wide, i.e. the guided tour's tablet leg) that
  is 25 dp for a 35 dp row - the "BOTTOM OVERFLOWED BY 10.0 PIXELS" stripe
  in the tablet still. The spacer is now `Flexible`, so it keeps its full
  height wherever it fits (phones render pixel-identically) and yields
  only the shortfall elsewhere.
* **Demo history seeded; empty state actually shows.** A demo build
  (`--dart-define=IS_DEMO=true`) talks to no backend and users_sdk's
  `UserRepositoryFacade.getWalletHistories` has no demo variant, so the
  tour captured a blank list. New `DemoWalletHistory` (five Rand rows:
  a card top-up, purchases at Corner Kitchen and Nonna's Pizzeria, a
  partial refund and a cash-out, timestamps relative to now) renders in
  place of the fetch under `AppConstants.isDemo`; pull-to-refresh and
  load-more complete locally there. Independently, the page now falls
  through to its `EmptyBadge` whenever the bound list is empty - base_sdk's
  notifier never sets `isEmptyWallet`, so a real account with no rows (or
  a failed fetch) previously rendered nothing at all. Guarded by
  `test/demo_wallet_history_test.dart`.

## 1.6.0

* **Design strip frames 49g/49h/49i — the bank-deposit route (client
  half).** A driver whose wallet went negative (cash docked at Delivered)
  pays into the tenant's bank account, photographs the slip, and a person
  approves it; nothing moves in the wallet until then. New, exported from
  the barrel: `WalletDepositRepositoryFacade` (this SDK's own seam —
  base_sdk carries no deposit facade), `WalletDepositRepository` over the
  platform gateway (`cmd: api.wallet.get_deposit_destination /
  submit_deposit_request / list_deposit_requests /
  list_pending_deposit_requests / approve_deposit_request /
  reject_deposit_request`), and the typed records
  `WalletDepositDestination`, `WalletDepositRecord`, `WalletDepositStatus`,
  `WalletDepositSubmitResponse`, `WalletDepositResolution`.
  `WalletSdkDependencies.register` registers the facade (guarded). The slip
  is uploaded through the fleet's multipart gallery seam by the caller;
  only its URL rides the envelope. Guarded by
  `test/wallet_deposit_repository_gateway_test.dart`. Requires the
  matching wallet backend (frappe manifest keys `{app_name}.api.wallet.*`,
  doctypes `Wallet Deposit Request` + `Wallet Deposit Settings`, Wallet
  History type `Deposit`).

## 1.5.0

* Implements base_sdk's `AppRoutes.pushWalletHistoryRoute` seam: the
  manifest now declares an `app_routes` entry whose body pushes the
  `WalletHistoryRoute` this SDK already declares at `/wallet-history`.
  Hosts that compose wallet_sdk get the method injected into
  `_HostAppRoutes` (the seam previously threw `noSuchMethod`'s
  StateError from marketplace_sdk's profile page). Guarded by
  `test/manifest_wiring_test.dart`.

## 1.4.2

* `WalletRepository.getWalletHistory` goes through the platform gateway
  (`POST /api/v1/method/rokct.platform.api`, `cmd:
  api.user.get_wallet_history`, payload `{start, limit}`) instead of the
  legacy per-method `/api/method/paas.api.user.get_wallet_history` GET,
  which no composed backend serves. The response is unwrapped per the
  gateway envelope (`api_response(data=rows)`). Optional `start`/`limit`
  kwargs mirror the server signature; facade callers get the first page
  as before. Cross-SDK edge: the `api.user.get_wallet_history` alias is
  whitelisted by the users frappe half, not this SDK's.

## 1.4.0

* Saved-card top-up no longer handles the gateway reuse credential.
  `get_saved_cards` stopped returning it, so `WalletTopUpScreen` picks a
  card by its docname and `walletTopUp` sends that on `saved_card`. The
  credential is resolved server-side. Requires the matching wallet
  backend: an older backend reads `token` and will reject the top-up
  rather than charge the wrong thing.

## 1.3.0

* Floating-nav back conversion (approved design strip section 12, "no
  double back buttons" — base_sdk 1.39.0 / core#125): `WalletHistoryPage`
  replaces its standalone `PopButton` with the shared `FloatingBottomNav`
  carrying only the leading back segment — one back per screen. Back-only
  (empty tab list) because the host app's root tabs are not reachable
  from this SDK's pushed route; embedded hosts that pass
  `isBackButton: false` still render no back at all.

## 0.0.1

* TODO: Describe initial release.
