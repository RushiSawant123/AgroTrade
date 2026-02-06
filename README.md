# Agro Trade – Agro Waste Management Platform

Agro Trade is an open-source mobile application that connects **farmers** and **buyers** to enable efficient trading and management of agricultural waste and by-products.  
The goal is to reduce waste, increase farmer income, and promote sustainable agricultural practices.

This app is built with **Flutter** and is designed to work without proprietary Google services, making it suitable for **F-Droid distribution**.

---

## 🌾 Key Features

### 👨‍🌾 Farmer Side
- Register and manage farmer profile
- List available agro waste (crop residue, by-products, etc.)
- Add quantity, location, and pricing details
- Manage listings (edit / delete)
- View buyer requests

### 🏭 Buyer Side
- Register as a buyer or organization
- Browse available agro waste by category and location
- Create purchase requests
- Track request status
- Direct farmer–buyer interaction

### 🌍 General
- Multilingual support
- Location-based filtering
- Secure authentication (phone/email based)
- Clean and minimal UI
- No Google Play Services dependency

---

## 🔐 Privacy & Data Usage

- User data is collected only for app functionality (authentication, listings, and requests).
- No data is sold or shared with third parties.
- No ads or trackers are used.
- Internet access is required for backend communication.

---

## 🛠 Tech Stack

- **Frontend:** Flutter
- **Backend:** Supabase (PostgreSQL, Auth, Storage)
- **State Management:** Provider / Riverpod (as used in the app)
- **Authentication:** Phone OTP / Email
- **Localization:** Flutter localization (`l10n`)

---

## 📦 Installation (F-Droid)

1. Install **F-Droid** from https://f-droid.org
2. Search for **Agro Trade**
3. Install and start using the app

> APKs provided on F-Droid are built from the source code available in this repository.

---

## 🧑‍💻 Build From Source

### Prerequisites
- Flutter SDK
- Android SDK
- Git

### Steps
```bash
git clone https://github.com/your-username/agro-trade.git
cd agro-trade
flutter pub get
flutter run
