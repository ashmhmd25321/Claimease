# ClaimEase+ (Smart Claim Assistant)

A cross-platform mobile app built with Flutter for managing insurance claims with offline-first functionality.

## Features

- **User Authentication**: Email/Password and Google Sign-In
- **Smart Claim Form**: Create insurance claims with validation
- **Photo Management**: Capture/select photos with compression and Supabase storage
- **Offline Support**: Draft claims offline and sync when online
- **Claim History**: View and manage all your claims
- **Real-time Sync**: Automatic synchronization between devices

## Tech Stack

- **Frontend**: Flutter
- **State Management**: Riverpod
- **Local Storage**: Hive
- **Database & Auth**: Firebase (Firestore + Firebase Authentication)
- **Image Storage**: Supabase Storage
- **Camera Integration**: camera + image_picker + flutter_image_compress

## Setup Instructions

### Prerequisites

1. **Flutter SDK** (>=3.10.0)
2. **Firebase Project** with Firestore and Authentication enabled
3. **Supabase Project** with Storage enabled
4. **Android Studio** or **VS Code** with Flutter extensions

### 1. Clone and Install Dependencies

```bash
git clone <repository-url>
cd ClaimEase
flutter pub get
```

### 2. Firebase Setup

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication (Email/Password and Google Sign-In)
3. Create a Firestore database
4. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
5. Place them in the appropriate directories:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`

### 3. Supabase Setup

1. Create a new Supabase project at [Supabase Dashboard](https://supabase.com/dashboard)
2. Go to Storage and create a new bucket named `claim-photos`
3. Make the bucket public for easy access
4. Get your project URL and anon key from Settings > API
5. Update the Supabase configuration in `lib/main.dart`:

```dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
```

### 4. Generate Hive Adapters

```bash
flutter packages pub run build_runner build
```

### 5. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── core/
│   ├── theme/          # App theme and styling
│   └── router/         # Navigation routing
├── models/             # Data models
├── services/           # Business logic services
├── screens/
│   ├── auth/           # Authentication screens
│   ├── claims/         # Claim management screens
│   └── home/           # Home dashboard
├── widgets/            # Reusable UI components
├── utils/              # Utility functions and constants
└── main.dart           # App entry point
```

## Key Features Implementation

### Offline-First Architecture

- Claims are saved locally using Hive
- Automatic sync when device comes online
- Background sync with retry logic
- Conflict resolution for concurrent edits

### Photo Management

- Camera integration with permission handling
- Image compression before upload
- Multiple photo selection from gallery
- Supabase storage for scalable image hosting

### Smart Form Validation

- Real-time validation feedback
- Offline form drafting
- Auto-save functionality
- Comprehensive error handling

## Configuration

### Environment Variables

Create a `.env` file in the root directory:

```env
FIREBASE_PROJECT_ID=your-project-id
SUPABASE_URL=your-supabase-url
SUPABASE_ANON_KEY=your-supabase-anon-key
```

### Customization

- **Colors**: Update `lib/core/theme/app_theme.dart`
- **Fonts**: Add custom fonts to `pubspec.yaml` and update theme
- **Constants**: Modify `lib/utils/constants.dart`

## Building for Production

### Android

```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

## Troubleshooting

### Common Issues

1. **Firebase connection issues**: Verify `google-services.json` is properly placed
2. **Supabase upload failures**: Check bucket permissions and URL configuration
3. **Hive initialization errors**: Run `flutter packages pub run build_runner build`
4. **Camera permissions**: Ensure proper permissions are declared in platform-specific files

### Debug Mode

Enable debug logging by setting `isDebugMode = true` in `lib/utils/constants.dart`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support, email support@claimease.com or create an issue in the repository.

