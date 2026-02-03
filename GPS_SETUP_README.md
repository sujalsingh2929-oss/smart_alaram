# GPS Setup Instructions

## Google Maps API Key Setup

To enable Google Maps in your app, you need to add an API key:

### 1. Get a Google Maps API Key
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable "Maps SDK for Android" API
4. Go to "Credentials" → "Create Credentials" → "API Key"
5. Copy your API key

### 2. Add API Key to Android

Open `android/app/src/main/AndroidManifest.xml` and add this inside the `<application>` tag (before the closing `</application>`):

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY_HERE"/>
```

Replace `YOUR_API_KEY_HERE` with your actual Google Maps API key.

### 3. For iOS (if you want to run on iOS)

Open `ios/Runner/AppDelegate.swift` and add:

```swift
import GoogleMaps

GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

### 4. Permissions

Location permissions have already been added to AndroidManifest.xml.

## Features Implemented

✅ **Smart Alarm System**
- Set alarms with arrival time
- Automatic wake time calculation based on:
  - Estimated travel time
  - Traffic delay
  - Buffer time
- Manual time input or GPS-based location selection

✅ **GPS/Location-Based Alarms**
- Pick destination on map
- Auto-calculate travel time from current location
- Store GPS coordinates with alarm
- Traffic-aware wake time adjustment

✅ **Stopwatch**
- Start/Stop/Reset functionality
- Lap recording with individual and cumulative times
- Clean, modern UI with responsive layout

## How to Use

### Create a Regular Alarm
1. Tap "Add Alarm" button
2. Set wake time
3. Add optional label
4. Save

### Create a Smart GPS Alarm
1. Tap "Add Alarm" button
2. Enable "Location-based alarm"
3. Set your desired arrival time
4. Enter destination name
5. Tap "Pick" button to select location on map
6. Travel time will auto-calculate
7. Adjust traffic delay and buffer if needed
8. Review suggested wake time
9. Save

### Use Stopwatch
1. Tap the timer icon in the app bar
2. Tap "Start" to begin
3. Tap "Lap" to record lap times
4. Tap "Pause" to pause
5. Tap "Reset" to clear

## Running the App

Make sure the Android emulator is authorized (check the emulator screen for authorization dialog), then run:

```bash
flutter run
```

Or for Windows desktop:
```bash
flutter run -d windows
```

## Notes

- The app uses Hive for local data storage
- Alarms persist across app restarts
- Location permissions are requested at runtime
- Google Maps requires an API key to function
- For production, restrict your API key to your app's package name
