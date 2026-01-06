# سنبلة - Sunbula

### تطبيق للتذكير بالصدقة والزكاة | Sadaqah & Zakat Reminder App

A beautiful Islamic charity reminder app for iOS devices, designed to help Muslims remember their daily Sadaqah (voluntary charity) and Athkar (daily remembrance).

---

## 👤 Author & Copyright

**Abdullah Alowais | عبدالله العويس**

© 2026 Abdullah Alowais. All rights reserved.

جميع الحقوق محفوظة © 2026 عبدالله العويس

---

## Screenshots

The app includes 4 main screens:

1. **Home Screen** - Displays reminder status with next scheduled reminder
2. **Edit Reminder** - Configure day and time for weekly reminders
3. **Notification Preview** - Preview how the notification will appear
4. **Trusted Charities** - Quick links to trusted Islamic charity organizations

## Features

- 🕐 Weekly reminder scheduling with day and time selection
- 🔔 Push notification preview
- ❤️ Quick access to trusted Islamic charities
- 🎨 Beautiful teal gradient design
- 📱 iOS-optimized interface
- ✨ Inspirational hadith quotes

## Color Palette

- Primary: `#1B4B5A` (Deep Teal)
- Secondary: `#2D6A7A` (Light Teal)
- Background: `#F5F5F5` (Light Gray)
- Cards: `#FFFFFF` (White)

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Xcode (for iOS development)
- CocoaPods

### Installation

1. Clone or download the project

2. Navigate to the project directory:
   ```bash
   cd sadaqah_reminder
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. For iOS, install pods:
   ```bash
   cd ios
   pod install
   cd ..
   ```

5. Run the app:
   ```bash
   flutter run
   ```

### iOS Setup for Notifications

To enable push notifications on iOS, add the following to your `ios/Runner/Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>remote-notification</string>
</array>
```

## Project Structure

```
lib/
├── main.dart                          # App entry point
└── screens/
    ├── home_screen.dart              # Main home screen
    ├── edit_reminder_screen.dart     # Edit reminder settings
    ├── notification_preview_screen.dart  # Preview notifications
    └── trusted_charities_screen.dart # List of charities
```

## Dependencies

- `cupertino_icons` - iOS style icons
- `url_launcher` - Open charity websites
- `flutter_local_notifications` - Local push notifications
- `shared_preferences` - Persist user settings

## Customization

### Changing Colors

Update the primary color in `main.dart`:

```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: const Color(0xFF1B4B5A),
  primary: const Color(0xFF1B4B5A),
),
```

### Adding More Charities

Edit `trusted_charities_screen.dart` and add entries to the `charities` list:

```dart
{
  'name': 'Charity Name',
  'description': 'Short description',
  'url': 'https://charity-website.org',
},
```

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Inspired by the Islamic principle of Sadaqah (voluntary charity)
- "Charity does not decrease wealth." - Prophet Muhammad ﷺ
