# App Icon Setup Instructions

## Overview
This document explains how to set up the app icon for ClaimEase+.

## Icon Design
The app icon should feature:
- **Background**: Blue to purple gradient (#4F46E5 to #7C3AED)
- **Foreground**: White shield with checkmark icon
- **Style**: Modern, rounded corners
- **Size**: 1024x1024 pixels
- **Format**: PNG

## Quick Setup

### Option 1: Using the Setup Script
```bash
./setup_icons.sh
```

### Option 2: Manual Setup
1. Create a 1024x1024 PNG image with the design above
2. Save it as `assets/icons/app_icon.png`
3. Run: `flutter pub get`
4. Run: `flutter pub run flutter_launcher_icons:main`

## Icon Design Details

### Color Scheme
- Primary: #4F46E5 (Indigo)
- Secondary: #7C3AED (Purple)
- Accent: #FFFFFF (White)

### Visual Elements
1. **Shield**: Represents security and protection
2. **Checkmark**: Represents verification and approval
3. **Document**: Represents claims and paperwork
4. **Gradient**: Modern, professional appearance

### Technical Requirements
- Minimum size: 1024x1024 pixels
- Format: PNG with transparency support
- Background: Solid gradient (no transparency)
- Foreground: White icons with good contrast

## Generated Files
After running the icon generation, the following files will be created:

### Android
- `android/app/src/main/res/mipmap-*/ic_launcher.png`
- Various sizes: mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi

### iOS
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png`
- Various sizes for different devices and contexts

### Web
- `web/icons/icon-*.png`
- Various sizes for web app manifest

## Testing
After setup, test the icons by:
1. Running the app: `flutter run`
2. Checking the splash screen appears correctly
3. Verifying the app icon shows in the device launcher

## Troubleshooting
- If icons don't appear, ensure the PNG file is exactly 1024x1024
- Check that the file path is correct: `assets/icons/app_icon.png`
- Verify the flutter_launcher_icons configuration in pubspec.yaml
- Try cleaning and rebuilding: `flutter clean && flutter pub get`
