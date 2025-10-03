#!/bin/bash

# ClaimEase+ Setup Script
echo "🚀 Setting up ClaimEase+ (Smart Claim Assistant)..."

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    echo "Visit: https://flutter.dev/docs/get-started/install"
    exit 1
fi

# Check Flutter version
echo "📱 Checking Flutter version..."
flutter --version

# Get dependencies
echo "📦 Installing dependencies..."
flutter pub get

# Generate Hive adapters
echo "🔧 Generating Hive adapters..."
flutter packages pub run build_runner build --delete-conflicting-outputs

# Create necessary directories
echo "📁 Creating necessary directories..."
mkdir -p assets/fonts
mkdir -p assets/images
mkdir -p assets/icons

# Download Poppins font (if not present)
if [ ! -f "assets/fonts/Poppins-Regular.ttf" ]; then
    echo "🔤 Please download Poppins fonts and place them in assets/fonts/"
    echo "Download from: https://fonts.google.com/specimen/Poppins"
fi

echo ""
echo "✅ Setup completed!"
echo ""
echo "🔧 Next steps:"
echo "1. Configure Firebase:"
echo "   - Create a Firebase project"
echo "   - Enable Authentication and Firestore"
echo "   - Download google-services.json (Android) and GoogleService-Info.plist (iOS)"
echo "   - Place them in the appropriate directories"
echo ""
echo "2. Configure Supabase:"
echo "   - Create a Supabase project"
echo "   - Create a bucket named 'claim-photos'"
echo "   - Update the URL and anon key in lib/main.dart"
echo ""
echo "3. Run the app:"
echo "   flutter run"
echo ""
echo "📚 For detailed setup instructions, see README.md"

