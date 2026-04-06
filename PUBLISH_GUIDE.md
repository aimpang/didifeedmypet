# Did I Feed My Pet Today? - Publish Guide

## Pre-Publish Checklist

### 1. RevenueCat Configuration

Before publishing, you **MUST** configure RevenueCat for in-app purchases:

1. **Create a RevenueCat account** at [app.revenuecat.com](https://app.revenuecat.com)

2. **Set up your app** in RevenueCat:
   - Create a new app in the RevenueCat dashboard
   - Add your iOS and Android app configurations
   - Create an entitlement called `premium`

3. **Create subscription products**:
   - **Monthly subscription**: Price $1.49/month
     - Product ID suggestion: `premium_monthly` or `pet_premium_monthly`
   - **Yearly subscription**: Price $12.99/year  
     - Product ID suggestion: `premium_yearly` or `pet_premium_yearly`

4. **Update API keys** in `lib/services/subscription_service.dart`:
   ```dart
   const String appleApiKey = "YOUR_APPLE_API_KEY_HERE";
   const String androidApiKey = "YOUR_GOOGLE_API_KEY_HERE";
   ```
   Replace with your actual public API keys from RevenueCat dashboard.

5. **Configure App Store Connect / Google Play Console**:
   - Set up the same subscription products in your app store accounts
   - Link them to RevenueCat using the Service Credentials

### 2. App Icon

The app icon is located at `assets/icons/dreamflow_icon.jpg`. You should:
- Replace this with your custom pet-themed icon (1024x1024 PNG recommended)
- Update `pubspec.yaml` if you change the file name
- Run `flutter pub run flutter_launcher_icons` to generate all platform icons

### 3. App Name & Bundle ID

Update the following files with your desired app name and bundle identifier:

- **iOS**: `ios/Runner/Info.plist` - Update `CFBundleDisplayName`
- **Android**: `android/app/src/main/AndroidManifest.xml` - Update `android:label`
- **Android**: `android/app/build.gradle` - Update `applicationId`
- **iOS**: Open `ios/Runner.xcworkspace` in Xcode and update Bundle Identifier

### 4. Privacy & Terms

The paywall screen includes links to "Terms of Service" and "Privacy Policy". You should:
- Create these documents
- Host them on a website
- Make the text clickable and link to your hosted pages

To do this, update `lib/screens/paywall_screen.dart` around lines 240-247 to use `GestureDetector` with `url_launcher` package.

### 5. App Permissions

The app requests notification permissions. Verify these in:
- **iOS**: `ios/Runner/Info.plist` - Already configured
- **Android**: `android/app/src/main/AndroidManifest.xml` - Already configured

### 6. Testing

Before publishing:

1. **Test in-app purchases**:
   - Use RevenueCat's sandbox environment
   - Test purchase flow on both iOS and Android
   - Test restore purchases functionality
   - Verify premium features unlock correctly

2. **Test on real devices**:
   - Download code using "Menu > Download Code"
   - Build and run on physical iOS and Android devices
   - Test offline functionality (no internet required)

3. **Test all features**:
   - Onboarding flow
   - Adding/editing pets
   - Recording feedings
   - Calendar history
   - Notifications
   - Premium paywall
   - Settings & data clearing

### 7. App Store Metadata

Prepare your app store listings:

**App Name**: "Did I Feed My Pet Today?"

**Short Description**: Track your pet's feeding schedule with a simple, private, offline app.

**Full Description**:
```
Never forget if you fed your furry friend! "Did I Feed My Pet Today?" is a clean, minimalist tracker that helps you remember daily feedings with just a tap.

🐾 100% Private & Offline
Your data never leaves your device. No accounts, no sign-ups, no internet required.

✨ Simple & Beautiful
Gorgeous charts, streak tracking, and celebration animations make feeding time fun!

📅 Smart History
View your feeding calendar and build consistent routines.

🔔 Gentle Reminders
Optional notifications help you stay on schedule.

💎 Premium Features (Optional)
• Track up to 3 pets
• Support for 3 meals per day
• Custom pet photos & icons
• Premium themes & sounds
• Home screen widgets

Free users get 1 pet with core features. Premium unlocks the full experience for just $1.49/month or $12.99/year.

Perfect for dogs, cats, birds, reptiles, fish, and any pet that depends on you!
```

**Keywords**: pet, feeding, tracker, reminder, cat, dog, schedule, care, private, offline

**Screenshots**: Capture screenshots of:
- Home screen with feeding chart
- Onboarding flow
- Calendar/history view
- Premium paywall
- Settings screen

### 8. Build & Submit

When ready to publish:

1. Update version number in `pubspec.yaml`
2. Use the **Publish** button in Dreamflow (top right corner)
3. Follow the deployment wizard for App Store and Google Play
4. Or download code and build locally if needed

### 9. Post-Launch

- Monitor RevenueCat dashboard for subscription analytics
- Check crash reports and user feedback
- Be prepared to update API keys if they get exposed

---

## Important Notes

- **Web Platform**: The app is configured for mobile but will run in preview mode on web. For web, in-app purchases are currently mocked (free access). Consider using Stripe or another web payment provider for actual web deployment.

- **RevenueCat Setup**: The app will function without RevenueCat configured, but payments won't work. Users can still use free tier features.

- **Data Privacy**: This app stores everything locally using SharedPreferences. Emphasize this in your privacy policy and app store description.

## Support

If you need help:
- RevenueCat docs: [docs.revenuecat.com](https://docs.revenuecat.com)
- Flutter deployment: [docs.flutter.dev/deployment](https://docs.flutter.dev/deployment)

Good luck with your launch! 🚀
