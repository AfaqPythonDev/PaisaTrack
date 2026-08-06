# PaisaTrack 🇵🇰 💰

**Personal Income, Expense & Savings Tracker (Android)**  
Version 1.0.0

PaisaTrack is a premium, ultra-simple personal finance app designed specifically for Pakistani users. It allows users to record daily **Income**, **Expenses** (with 12 rich local categories/sub-categories), and **Savings/Investments** (10 portfolio types).

---

## 🌟 Key Features

1. **3-Tap Action Flow**: Record expenses, income, or savings in ≤ 3 taps from the home screen via the central Floating Action Button.
2. **Negative Balance Handling**: Automatically calculates monthly net balance (`Income − Expenses`). If expenses exceed income, the balance turns **bold red with a minus sign** (`- Rs. 4,500`).
3. **Strict Expense vs. Savings Separation**: Savings deposits and investment portfolios are tracked independently and are **never counted as expenses**. "Spent this month" and "Saved this month" are always displayed as separate side-by-side cards.
4. **Daily & Monthly History**:
   - **Daily View**: Horizontal calendar strip with date picker, day subtotals, per-category breakdown bars, and transaction list.
   - **Monthly View**: Category pie/donut chart, 6-month comparison bar chart (`fl_chart`), and month selector.
5. **Comprehensive Savings & Investments Module**:
   - 10 Account Types: Bank Savings, Fixed Deposit, Stocks, Mutual Funds, Crypto, Committee (BC), Gold, Emergency Fund, Retirement, Other.
   - **Fluctuating Asset Valuation**: Update market value anytime to calculate profit/loss in amount and percentage (`+12% (Rs. 6,000 profit)`).
   - **Overdraw Protection**: Triggers warning dialog if withdrawal exceeds current balance.
   - **Savings Goals**: Gold progress bars with behind-pace indicators.
6. **Secure Auth & Offline Persistence**: Firebase Authentication (Email/Password) with Cloud Firestore offline persistence enabled.

---

## 🛠️ Tech Stack

- **Framework**: Flutter (stable channel 3.24.x)
- **Language**: Dart
- **Authentication**: Firebase Authentication
- **Database**: Cloud Firestore (offline cache enabled)
- **State Management**: Riverpod (`flutter_riverpod: ^2.5.1`)
- **Charts**: `fl_chart: ^0.69.0`
- **Typography**: Google Fonts Inter with tabular figures
- **CI/CD**: Codemagic (`codemagic.yaml`)

---

## 🚀 Codemagic CI/CD Build Setup

The repository includes a ready-to-use `codemagic.yaml` configured for building release APKs:

```yaml
workflows:
  android-release:
    name: Android Release APK
    max_build_duration: 60
    instance_type: mac_mini_m2
    environment:
      flutter: 3.24.5
      java: 17
    scripts:
      - name: Get Flutter packages
        script: flutter pub get
      - name: Analyze (non-blocking)
        script: flutter analyze || true
      - name: Build release APK
        script: flutter build apk --release
    artifacts:
      - build/app/outputs/flutter-apk/*.apk
```
