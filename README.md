# Hustle Village

A student-powered campus marketplace built with Flutter and Firebase. Hustle Village connects student buyers with student hustlers (sellers) who offer services like tutoring, design, tech help, food, and event planning — all within a university community.

---

## Features

### For Buyers
- Browse and search services by category
- View detailed service listings with seller profiles and live ratings
- Book a service and pay via MoMo or bank transfer
- Track order status in real time
- Message sellers directly
- Leave star ratings and written reviews on completed services
- View all past orders and their statuses from the profile screen

### For Hustlers (Sellers)
- Create and manage service listings with pricing, packages, and portfolio links
- Accept or decline incoming orders
- Mark orders as in-progress or completed
- View earnings and completed order count on the dashboard
- Request earnings withdrawal (saved to Firestore)
- Receive push notifications for new orders

### For Admins
- Dashboard with live KPI cards: total users, active services, registered hustlers, total transactions
- Category breakdown showing real service counts per category
- Search and browse all users by name or role
- View individual user profiles and ban accounts
- Notification bell showing the 10 most recent platform orders

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State Management | Riverpod |
| Navigation | GoRouter |
| Auth | Firebase Authentication |
| Database | Cloud Firestore |
| Media Hosting | Cloudinary |
| Push Notifications | Firebase Cloud Messaging (FCM) |
| Audio | `record` (recording) + `audioplayers` (playback) |
| PDF Receipts | `pdf` + `open_file` |
| Fonts | Google Fonts |

---

## Project Structure

```
lib/
├── core/
│   ├── constants/          # AppColors, AppSizes, AppStrings
│   └── theme/              # AppTheme
├── features/
│   ├── admin/              # Admin dashboard and user detail screen
│   ├── auth/               # Splash, sign in, register, auth provider
│   ├── booking/            # Booking confirmation, order tracking
│   ├── chat/               # Inbox and chat screens (text + voice)
│   ├── dashboard/          # Hustler dashboard, add/edit service
│   ├── home/               # Home screen, service card, category chip
│   ├── payment/            # Payment screen and success screen (PDF receipt)
│   ├── profile/            # My profile, hustler profile, edit profile
│   └── services/           # Services list, service detail, Riverpod provider
├── models/                 # UserModel, ServiceModel, OrderModel, ReviewModel, MessageModel
├── navigation/             # AppRouter — all GoRouter route definitions
├── services/               # FirestoreService, AuthService, CloudinaryService
├── firebase_options.dart
└── main.dart
```

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- A Firebase project with Firestore, Authentication, and Cloud Messaging enabled
- A Cloudinary account for media uploads

### 1. Clone the repo

```bash
git clone <repo-url>
cd hustle_village
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Firebase setup

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Email/Password** authentication
3. Enable **Cloud Firestore**
4. Enable **Firebase Cloud Messaging**
5. Run `flutterfire configure` to generate `lib/firebase_options.dart`
6. Place `google-services.json` in `android/app/`

### 4. Cloudinary setup

In `lib/services/cloudinary_service.dart` replace the cloud name and upload preset with your own Cloudinary credentials.

### 5. Run the app

```bash
flutter run
```

---

## Firestore Collections

| Collection | Purpose |
|---|---|
| `users` | Profiles — role, name, university, rating, earnings |
| `services` | Listings — title, category, price, sellerId, active flag |
| `orders` | Buyer orders — status, amounts, buyerId, sellerId |
| `reviews` | Reviews — rating, comment, reviewerId, serviceId, orderId |
| `messages` | Chat messages per conversation |
| `conversations` | Conversation metadata and last-message preview |
| `withdrawals` | Hustler withdrawal requests |

---

## Firestore Security Rules

The current `firestore.rules` file uses broad authenticated-user rules suitable for development. Before launching to production, tighten rules to enforce ownership checks on sensitive write operations (e.g. only a service owner can delete their listing, only the review author can edit their review).

---

## User Roles

| Role | Access |
|---|---|
| `buyer` | Browse services, book, chat, leave reviews |
| `hustler` | All buyer access + manage own services, accept orders, withdraw earnings |
| `admin` | Platform dashboard, user management, live analytics |

Role is set at registration and stored on the user's Firestore document.

---

## Key Flows

**Booking:**
Service Detail → Payment → Payment Success (downloads PDF receipt) → Booking Confirmation → Order Tracking

**Review:**
Order Tracking or My Profile → Rate button → star rating bottom sheet → saved to `reviews` collection → service average rating and seller rating auto-recalculated in Firestore

**Chat:**
Service Detail or Order Tracking → Message button → Inbox → Chat screen (supports text and long-press voice messages uploaded to Cloudinary)

---

## Dependencies

```yaml
go_router: ^13.0.0
flutter_riverpod: ^2.4.0
firebase_core: ^3.8.0
firebase_auth: ^5.4.0
cloud_firestore: ^5.6.0
firebase_messaging: ^15.1.0
cloudinary_public: ^0.23.1
flutter_rating_bar: ^4.0.1
record: ^5.1.2
audioplayers: ^6.1.0
pdf: ^3.10.7
path_provider: ^2.1.2
open_file: ^3.3.2
google_fonts: ^6.1.0
intl: ^0.18.1
shared_preferences: ^2.2.2
```

---

## License

This project is for educational and portfolio use. Not licensed for commercial redistribution.
