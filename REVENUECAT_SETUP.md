# Quick RevenueCat Setup Guide

## Step 1: Get Your API Keys

1. Go to [app.revenuecat.com](https://app.revenuecat.com)
2. Create account and new app
3. Get your public API keys from the dashboard:
   - Apple App Store API Key
   - Google Play Store API Key

## Step 2: Update the Code

Open `lib/services/subscription_service.dart` and replace these lines (around line 25-26):

```dart
const String appleApiKey = "YOUR_APPLE_API_KEY_HERE";
const String androidApiKey = "YOUR_GOOGLE_API_KEY_HERE";
```

With your actual keys:

```dart
const String appleApiKey = "appl_AbCdEfGhIjKlMnOp";  // Your actual Apple key
const String androidApiKey = "goog_XyZaBcDeFgHiJk";  // Your actual Google key
```

## Step 3: Create Products in RevenueCat

1. In RevenueCat dashboard, create an entitlement called: `premium`

2. Create two products:
   - **Monthly**: `premium_monthly` or `pet_premium_monthly` - $1.49/month
   - **Yearly**: `premium_yearly` or `pet_premium_yearly` - $12.99/year

3. Attach both products to the `premium` entitlement

## Step 4: Configure App Stores

### Apple App Store Connect
1. Create in-app purchases matching your product IDs
2. Set prices: $1.49/month and $12.99/year
3. Add service credentials to RevenueCat

### Google Play Console
1. Create subscription products matching your product IDs
2. Set prices: $1.49/month and $12.99/year  
3. Add service credentials to RevenueCat

## Step 5: Test

1. Use sandbox/test accounts
2. Try purchasing both monthly and yearly
3. Test "Restore Purchases" button
4. Verify premium features unlock

## That's it! 🎉

For detailed instructions, see `PUBLISH_GUIDE.md`

## Need Help?

- RevenueCat Docs: [docs.revenuecat.com](https://docs.revenuecat.com)
- RevenueCat Quickstart: [docs.revenuecat.com/docs/getting-started](https://docs.revenuecat.com/docs/getting-started)
