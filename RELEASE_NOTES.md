# CashBook v2.2.2 (Build 104)

**Release date:** 12 December 2026
**Download:** `CashBook-v2.2.2-build104.apk`

CashBook v2.2.2 lets you choose whether money moved into or out of Savings comes from your Main Balance. It also includes the v2.2.1 fix that makes the daily reminder arrive as a real phone notification. Updating over an existing install keeps your data and Google Sign-In intact.

## New
- **Add to Savings, "From":** choose **Main Balance** or **Other source**. Main Balance also records a "Savings" expense in your main ledger, so your Main Balance goes down by that amount. It is refused if your Main Balance is too low.
- **Withdraw, "To":** choose **Main Balance** or **Spent elsewhere**. Main Balance also records a "Savings Withdrawal" income, so your Main Balance goes up.
- The sheet shows your current Main Balance and whether it will change before you save.
- Savings history labels these entries "Added from Main Balance" or "Withdrawn to Main Balance".

## Changed
- **Other source / Spent elsewhere is the default**, so savings work exactly as before unless you pick Main Balance. Existing savings entries are unchanged.
- Editing, deleting or undoing a Main Balance savings entry updates its main-ledger entry at the same time.
- The main-ledger entry created by a savings move can't be edited or deleted on its own from Home or Transactions; change it from Savings. "Delete month" leaves it in place.
- A savings move from Main Balance counts as an expense in that month's totals, reports and budgets.
- The Transactions list and PDF statement show each such move once, as the savings entry.
- The data check in Settings now also reports a savings entry whose Main Balance entry is missing.

## Fixed (from v2.2.1)
- **Daily reminder notification:** it now arrives as a normal Android notification in release builds. Before, the reminder could fail to schedule and only appeared as a banner inside the app.
- The app asks for notification permission if the reminder is already switched on.
- The reminder has its own bell icon in the status bar.

## Notes
- The app's database is upgraded on first launch (one new column, no data changed). A backup made with v2.2.2 still restores on older versions, but Main Balance savings entries lose their link there.

## Quality & Verification
- **136 automated tests pass** across all 7 pre-flight audit gates (`flutter analyze` clean).
- Installed and opened on a physical device over an existing install; data and the Savings screen loaded after the upgrade.
- Signed locally with the permanent release keystore (`SHA-1: 01:D1:FE:DE:79:81:2C:DA:86:24:16:40:77:41:FD:9C:8F:D3:7E:A8`).
