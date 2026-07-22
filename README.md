# 🏨 StayEase

A modern Flutter hotel booking application powered by **Supabase**, featuring secure authentication, role-based access control, room reservations, payment verification, and booking management.

---

## ✨ Features

### 👤 User
- Register and log in using email and password
- Browse available hotel rooms
- View detailed room information
- Book rooms
- Upload payment screenshots
- View booking history
- Manage personal profile

### 👨‍💼 Manager
- View booking requests
- Approve or reject bookings
- Monitor room reservations

### 🛡️ Admin
- Manage hotel rooms
- Manage users
- Monitor bookings
- Oversee overall hotel operations

---

## 🛠️ Tech Stack

- **Framework:** Flutter
- **Language:** Dart
- **Backend:** Supabase
- **Authentication:** Supabase Auth
- **Database:** PostgreSQL (Supabase)
- **Storage:** Supabase Storage
- **State Management:** Provider
- **Navigation:** Go Router
- **Maps:** Flutter Map
- **Image Upload:** Image Picker

---

## 📂 Project Structure

```
lib/
├── models/
├── screens/
│   ├── admin/
│   ├── auth/
│   ├── manager/
│   ├── shared/
│   └── user/
├── services/
├── app_router.dart
├── main.dart
└── supabase_config.dart
```

---

## 🔐 Authentication

- Email & Password Authentication
- Role-Based Access Control
- Secure Supabase Authentication

---

## 💳 Booking Workflow

1. User registers or logs in.
2. Browse available hotel rooms.
3. Select a room and submit a booking.
4. Upload payment proof.
5. Manager reviews the booking.
6. Booking is approved or rejected.
7. User can view booking status from the app.

---

## 📸 Screenshots

| Login | Sign Up |
|-------|---------|
| ![](screenshots/login.jpeg) | ![](screenshots/signup.jpeg) |

| Home | Room Details |
|------|--------------|
| ![](screenshots/home.jpeg) | ![](screenshots/room_details.jpeg) |

| Booking | Payment Upload |
|---------|----------------|
| ![](screenshots/booking.jpeg) | ![](screenshots/payment_upload.jpeg) |

| Profile | Manager Dashboard |
|---------|-------------------|
| ![](screenshots/profile.jpeg) | ![](screenshots/manager_dashboard.jpeg) |

| Admin Dashboard |
|-----------------|
| ![](screenshots/admin_dashboard.jpeg) |

---

## 🚀 Getting Started

### Clone the repository

```bash
git clone https://github.com/anum-zafar/flutter-hotel-booking-app.git
```

### Install dependencies

```bash
flutter pub get
```

### Create an environment file

Create a `.env` file in the project root.

Example:

```env
SUPABASE_URL=YOUR_SUPABASE_URL
SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

### Run the application

```bash
flutter run
```

---

## 📦 Dependencies

- flutter_dotenv
- supabase_flutter
- provider
- go_router
- flutter_map
- image_picker
- cached_network_image
- intl

---

## 🔮 Future Improvements

- Push Notifications
- Online Payment Gateway Integration
- Room Reviews & Ratings
- Booking Analytics Dashboard
- Dark Mode

---

## 👩‍💻 Developer

**Anum Zafar**

- GitHub: https://github.com/anum-zafar

---

## 📄 License

This project is licensed under the MIT License.