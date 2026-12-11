# CashBook v2.2.0 (Build 102)

**Release date:** 11 December 2026
**Download:** `CashBook-v2.2.0-build102.apk`

CashBook v2.2.0 is a full visual redesign: a new typeface, a cleaner layout on every screen, and cards that stand out from the background. The daily reminder is now a real phone notification. Updating over an existing install keeps your data and Google Sign-In intact.

## New
- **Redesigned screens:** Home, Transactions, Reports, Debt, Savings, Settings and every bottom sheet have a new Material 3 Expressive layout with rounded grouped cards, polygon badges and redrawn charts.
- **Cards with depth:** white cards sit on a soft tinted background with gentle shadows, and the navigation dock floats above the list. In dark mode the background is darker so cards separate clearly.
- **Outfit typeface:** used across the app, with aligned (tabular) digits for amounts.
- **OLED True Black mode:** a new option under Appearance for dark theme.
- **Custom amount keypad:** amount fields open a built-in keypad with `+ − × ÷` and a live total, instead of the system keyboard.
- **Real daily reminder:** the Daily Expense Reminder is now a phone notification at your chosen time, and it skips days where you have already logged something. Android will ask for notification permission when you turn it on.

## Changed
- The default backdrop is now plain. If you never picked a backdrop, the app will look plainer until you choose one under Appearance.
- Income, expense and warning colours are adjusted for readable contrast in both light and dark themes.
- The app now requests two new permissions: notifications, and start-on-boot (so the reminder survives a restart).

## Quality & Verification
- **124 automated tests pass** across all 7 pre-flight audit gates (`flutter analyze` clean).
- Signed locally with the permanent release keystore (`SHA-1: 01:D1:FE:DE:79:81:2C:DA:86:24:16:40:77:41:FD:9C:8F:D3:7E:A8`).
