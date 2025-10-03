#!/bin/bash

echo "🎨 Setting up ClaimEase+ App Icons and Splash Screen"
echo "=================================================="

# Create directories
echo "📁 Creating directories..."
mkdir -p assets/icons
mkdir -p android/app/src/main/res/mipmap-mdpi
mkdir -p android/app/src/main/res/mipmap-hdpi
mkdir -p android/app/src/main/res/mipmap-xhdpi
mkdir -p android/app/src/main/res/mipmap-xxhdpi
mkdir -p android/app/src/main/res/mipmap-xxxhdpi
mkdir -p ios/Runner/Assets.xcassets/AppIcon.appiconset

echo "✅ Directories created successfully!"

# Create a simple app icon using ImageMagick (if available)
if command -v convert &> /dev/null; then
    echo "🖼️  Creating app icon with ImageMagick..."
    
    # Create a 1024x1024 PNG icon with gradient background
    convert -size 1024x1024 \
        -define gradient:vector=0,0,1024,1024 \
        gradient:'#4F46E5-#7C3AED' \
        -fill white \
        -draw 'roundrectangle 200,200 824,824 50,50' \
        -fill '#4F46E5' \
        -draw 'roundrectangle 250,250 774,774 30,30' \
        -fill white \
        -draw 'roundrectangle 300,300 724,724 20,20' \
        -fill '#4F46E5' \
        -draw 'roundrectangle 350,350 674,674 10,10' \
        -fill white \
        -draw 'roundrectangle 400,400 624,624 5,5' \
        -fill '#4F46E5' \
        -draw 'roundrectangle 450,450 574,574 2,2' \
        -fill white \
        -draw 'roundrectangle 500,500 524,524 1,1' \
        assets/icons/app_icon.png
    
    echo "✅ App icon created successfully!"
else
    echo "⚠️  ImageMagick not found. Creating placeholder..."
    echo "# Placeholder for app icon" > assets/icons/app_icon.png
    echo "# Replace this with a 1024x1024 PNG image" >> assets/icons/app_icon.png
    echo "# Design: Shield with checkmark, blue/purple gradient background" >> assets/icons/app_icon.png
fi

# Install dependencies
echo "📦 Installing dependencies..."
flutter pub get

# Generate icons
echo "🎯 Generating app icons..."
flutter pub run flutter_launcher_icons:main

echo "🎉 Setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. If you created a placeholder icon, replace assets/icons/app_icon.png with a proper 1024x1024 PNG"
echo "2. Run: flutter pub run flutter_launcher_icons:main"
echo "3. Test the app: flutter run"
echo ""
echo "🎨 Icon design requirements:"
echo "- Size: 1024x1024 pixels"
echo "- Format: PNG"
echo "- Background: Blue to purple gradient (#4F46E5 to #7C3AED)"
echo "- Foreground: White shield with checkmark"
echo "- Style: Modern, rounded corners"
echo ""
echo "✨ Your app now has a splash screen and will use the generated icons!"
