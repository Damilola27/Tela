# Tela

An iOS app (Swift + SwiftUI) that helps tailors keep track of customer orders. "Tela" is the Hausa word for tailor.

## Problem and scope

**Problem.** Tailors take many orders at once, especially in aso-ebi and festive seasons, and track them on paper or from memory. Slips get lost, delivery dates are missed, and the tailor can't quickly see which orders are due soon or ready for pickup.

**Users.** Small tailors and fashion designers in Nigeria, often working alone on a mid-range phone with unreliable mobile data.

**Main screens.**
1. **Order list:** all orders, earliest delivery first, flagged "Due soon" or "Overdue". Shows an empty state when there are no orders.
2. **Order detail:** the full order, with a button to move it to the next status (Pending → Sewing → Ready → Delivered).
3. **Add/Edit form:** customer first name, style, fabric, price and delivery date, with input validation.

**What it leaves out, and why.**
- **No phone numbers, addresses or body measurements:** only a first name is stored. The app doesn't need more, and storing less personal data follows the Nigeria Data Protection Act's data-minimisation principle.
- **No login or online sync:** everything stays on the phone, so it works with no network and costs no data.
- **No payments or SMS reminders:** this keeps the app small and finishable.

## Setup

1. You need a Mac with Xcode 26 or later.
2. Clone this repository and open `Tela.xcodeproj`.
3. Choose an iPhone simulator and press **Run** (⌘R).
4. Run the unit tests with **Product → Test** (⌘U).

No API keys or accounts are needed.

## How the app is structured

The app uses **MVVM**. **Views** (`Views/`) only display data and pass taps on. **ViewModels** (`ViewModels/`) hold the logic: `OrdersViewModel` loads, sorts, flags and updates orders, and `OrderFormViewModel` validates the form. The **data layer** (`Data/`) is an `OrderRepository` protocol with one real implementation, `FileOrderRepository`, which saves all orders as a JSON file in the app's private Application Support folder. ViewModels depend only on the protocol, so the tests use an in-memory `FakeOrderRepository`. The **models** (`Models/`) are `TailorOrder`, `OrderStatus` and `OrderError`, which has a user-friendly message for every error.

## Large text

Text uses SwiftUI built-in text styles, so it scales with Dynamic Type and wraps instead of being cut off. Tested at the largest accessibility size:

<img src="Screenshots/large-list.png" width="250"> <img src="Screenshots/large-detail.png" width="250"> <img src="Screenshots/large-form.png" width="250">

## Tests

There are 17 unit tests in `TelaTests/`, using Swift Testing. They cover form validation, status changes, due-soon and overdue logic, sorting, deleting, load and save failures, and saving to a real file and reading it back.

## Security and release readiness

No passwords, keys or tokens are used or committed; `.gitignore` excludes secret files. The app stores only a customer's first name (no phone numbers, addresses or measurements), keeps everything on the device, and writes its file with iOS data protection so it is encrypted while the phone is locked.

To release on the App Store, the app needs an Apple Developer Program membership, an App Store Connect listing (app icon, screenshots, description, privacy policy and privacy details), and a signed release build uploaded from Xcode. It is then tested through TestFlight and submitted to Apple for review.

## AI-use disclosure
I used Claude (Anthropic) to help scope the idea, generate the  tests and README
