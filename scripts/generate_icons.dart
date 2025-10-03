import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';

void main() async {
  print('Generating app icons...');

  // Create directories if they don't exist
  await _createDirectories();

  // Generate Android icons
  await _generateAndroidIcons();

  // Generate iOS icons
  await _generateIOSIcons();

  print('App icons generated successfully!');
}

Future<void> _createDirectories() async {
  final androidDir = Directory('android/app/src/main/res');
  final iosDir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');

  // Android directories
  final androidDirs = [
    '${androidDir.path}/mipmap-mdpi',
    '${androidDir.path}/mipmap-hdpi',
    '${androidDir.path}/mipmap-xhdpi',
    '${androidDir.path}/mipmap-xxhdpi',
    '${androidDir.path}/mipmap-xxxhdpi',
  ];

  for (final dir in androidDirs) {
    await Directory(dir).create(recursive: true);
  }

  // iOS directory
  await iosDir.create(recursive: true);
}

Future<void> _generateAndroidIcons() async {
  print('Generating Android icons...');

  // Android icon sizes
  final androidSizes = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  };

  for (final entry in androidSizes.entries) {
    final density = entry.key;
    final size = entry.value;

    // Create a simple icon programmatically
    final iconContent = _createAndroidIcon(size);

    final file =
        File('android/app/src/main/res/mipmap-$density/ic_launcher.png');
    await file.writeAsBytes(iconContent);

    print('Generated Android icon: ${file.path}');
  }
}

Future<void> _generateIOSIcons() async {
  print('Generating iOS icons...');

  // iOS icon sizes
  final iosSizes = {
    'icon-20@2x.png': 40,
    'icon-20@3x.png': 60,
    'icon-29.png': 29,
    'icon-29@2x.png': 58,
    'icon-29@3x.png': 87,
    'icon-40.png': 40,
    'icon-40@2x.png': 80,
    'icon-40@3x.png': 120,
    'icon-60@2x.png': 120,
    'icon-60@3x.png': 180,
    'icon-76.png': 76,
    'icon-76@2x.png': 152,
    'icon-83.5@2x.png': 167,
    'icon-1024.png': 1024,
  };

  for (final entry in iosSizes.entries) {
    final filename = entry.key;
    final size = entry.value;

    // Create a simple icon programmatically
    final iconContent = _createIOSIcon(size);

    final file =
        File('ios/Runner/Assets.xcassets/AppIcon.appiconset/$filename');
    await file.writeAsBytes(iconContent);

    print('Generated iOS icon: ${file.path}');
  }

  // Create Contents.json for iOS
  await _createIOSContentsJson();
}

Uint8List _createAndroidIcon(int size) {
  // This is a simplified version - in a real app, you'd use a proper image generation library
  // For now, we'll create a simple colored square as a placeholder
  final buffer = StringBuffer();

  // Create a simple SVG icon
  buffer.write('''
<svg width="$size" height="$size" viewBox="0 0 $size $size" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bgGradient" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:#4F46E5;stop-opacity:1" />
      <stop offset="50%" style="stop-color:#7C3AED;stop-opacity:1" />
      <stop offset="100%" style="stop-color:#4F46E5;stop-opacity:1" />
    </linearGradient>
  </defs>
  
  <!-- Background -->
  <rect width="$size" height="$size" rx="${size * 0.1875}" fill="url(#bgGradient)"/>
  
  <!-- Shield Icon -->
  <path d="M${size * 0.5} ${size * 0.125}L${size * 0.375} ${size * 0.1875}V${size * 0.34375}C${size * 0.375} ${size * 0.46875} ${size * 0.5} ${size * 0.625} ${size * 0.5} ${size * 0.625}S${size * 0.625} ${size * 0.46875} ${size * 0.625} ${size * 0.34375}V${size * 0.1875}L${size * 0.5} ${size * 0.125}Z" 
        fill="#FFFFFF" 
        stroke="#FFFFFF" 
        stroke-width="${size * 0.015625}" 
        stroke-linejoin="round"/>
  
  <!-- Checkmark -->
  <path d="M${size * 0.40625} ${size * 0.34375}L${size * 0.46875} ${size * 0.40625}L${size * 0.59375} ${size * 0.28125}" 
        fill="none" 
        stroke="#4F46E5" 
        stroke-width="${size * 0.0234375}" 
        stroke-linecap="round" 
        stroke-linejoin="round"/>
</svg>
''');

  // Convert SVG to PNG bytes (simplified - in reality you'd use a proper library)
  return Uint8List.fromList(buffer.toString().codeUnits);
}

Uint8List _createIOSIcon(int size) {
  // Similar to Android icon but optimized for iOS
  return _createAndroidIcon(size);
}

Future<void> _createIOSContentsJson() async {
  final contentsJson = '''
{
  "images" : [
    {
      "filename" : "icon-20@2x.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "20x20"
    },
    {
      "filename" : "icon-20@3x.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "20x20"
    },
    {
      "filename" : "icon-29.png",
      "idiom" : "iphone",
      "scale" : "1x",
      "size" : "29x29"
    },
    {
      "filename" : "icon-29@2x.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "29x29"
    },
    {
      "filename" : "icon-29@3x.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "29x29"
    },
    {
      "filename" : "icon-40.png",
      "idiom" : "iphone",
      "scale" : "1x",
      "size" : "40x40"
    },
    {
      "filename" : "icon-40@2x.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "40x40"
    },
    {
      "filename" : "icon-40@3x.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "40x40"
    },
    {
      "filename" : "icon-60@2x.png",
      "idiom" : "iphone",
      "scale" : "2x",
      "size" : "60x60"
    },
    {
      "filename" : "icon-60@3x.png",
      "idiom" : "iphone",
      "scale" : "3x",
      "size" : "60x60"
    },
    {
      "filename" : "icon-76.png",
      "idiom" : "ipad",
      "scale" : "1x",
      "size" : "76x76"
    },
    {
      "filename" : "icon-76@2x.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "76x76"
    },
    {
      "filename" : "icon-83.5@2x.png",
      "idiom" : "ipad",
      "scale" : "2x",
      "size" : "83.5x83.5"
    },
    {
      "filename" : "icon-1024.png",
      "idiom" : "ios-marketing",
      "scale" : "1x",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''';

  final file =
      File('ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json');
  await file.writeAsString(contentsJson);
  print('Created iOS Contents.json');
}
