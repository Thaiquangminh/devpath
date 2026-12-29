# Mobile app (iOS and Android)

Three levels, easiest first. For personal study, level 1 or 2 is enough.

## Level 1: install the web app (PWA), free
Open the deployed Miu site on your phone.
- iPhone (Safari): Share > Add to Home Screen.
- Android (Chrome): menu ⋮ > Install app.

It opens full screen with its own icon and bottom navigation. The site must be deployed over HTTPS.

## Level 2: a real app with Capacitor, installed on your own device
Capacitor wraps the deployed site in a native shell. The React code is unchanged, so updating the site updates the app without releasing a new version. Configuration is in `frontend/capacitor.config.js`.

You need: the site deployed over HTTPS (e.g. `https://devpath.example.com`), Node 20 or later. iOS needs a Mac with Xcode; Android needs Android Studio.

    cd frontend
    npm install
    export MIU_URL=https://miu.example.com      # the old name DEVPATH_URL still works
    npx cap add ios        # once; needs Mac, Xcode and CocoaPods
    npx cap add android    # once
    npm run cap:assets     # build icons and splash screens from frontend/resources
    npm run cap:sync       # whenever MIU_URL changes or plugins are updated
    npm run cap:ios        # open Xcode: pick a device, press Run
    npm run cap:android    # open Android Studio: press Run

On a real device:
- **iPhone**: Xcode > Signing & Capabilities, choose a Team (a free Apple ID works, but the install expires after 7 days). Connect the cable, pick the device, Run.
- **Android**: enable Developer options > USB debugging, connect, Run. Or Build > Build APK and copy the .apk to the phone.

To test against a server on your computer over the same Wi-Fi: set `MIU_URL=http://<computer IP>:5173` (run `npm run dev -- --host`). The config enables cleartext for http addresses. For testing only; never deploy this way, since passwords travel unencrypted.

## Level 3: publish on the App Store / Google Play
The code is easy. The work is accounts, signing and review.

| | iOS (App Store) | Android (Google Play) |
|---|---|---|
| Account | Apple Developer Program, **99 USD/year** | Google Play Console, **25 USD once** |
| Signing | Xcode manages certificates (Automatic signing) | Create a keystore, **keep it safe**: losing it means no more updates |
| Build | Xcode > Product > Archive > Distribute App | Android Studio > Build > Generate Signed Bundle (.aab) |
| Closed testing | **TestFlight**: invite up to 100 people by email, no full review | **Internal testing**: invite by email, ready in minutes |
| Review | Usually 1–2 days, may be rejected | A few days for new accounts; new personal accounts must run closed testing with at least 12 people for 14 days before going public |
| Prepare | Screenshots, description, privacy policy (URL), 1024×1024 icon | Similar, plus data safety and age forms |

Notes:
- **Apple may reject an app that is just a wrapped website** (guideline 4.2: minimum functionality). TestFlight for friends or a small group is usually fine. For public release, add native features (daily study reminders, offline storage) or explain the app's value when submitting.
- With accounts and user data you need a public **privacy policy** and an in-app **delete account** button (already in Settings; both stores require it).
- Change `appId` (`com.miuhoc.app`) to your own (e.g. `com.yourname.miu`) **before** `cap add`: it cannot change after publishing.
- Increase the version number (`versionCode` on Android, `CFBundleVersion` on iOS) for every release.

## What the server needs first
The app is only a shell, so the server must run on the internet:
1. Deploy the C# backend (there is a `Dockerfile`) to Render, Railway or Fly.io, and PostgreSQL to Neon or Supabase. Set `ConnectionStrings__Default` and (for the Claude assistant) `Anthropic__ApiKey`.
2. The backend already serves the React UI (`wwwroot`), so **one address** covers web and API. That is also `MIU_URL`, and the login cookie works normally because the origin is the same.
3. HTTPS is required.

Hosting only the UI on Netlify would need CORS and cross-site cookie setup; deploying everything together as above is simpler.

## Name and icon

The app name is **Miu**, app id `com.miuhoc.app` (set in `frontend/capacitor.config.js`). If you already ran `npx cap add ios/android` with the old id `com.devpath.app`, delete `ios/` or `android/` and run `npx cap add` again (once on a store the id cannot change). Icons and splash screens (Miu) are in `frontend/resources/`; run `npm run cap:assets` to generate all sizes.

Speaking practice: speech recognition does not work in the iOS WebView. On iPhone, open the web version in Safari (or add it to the home screen) to use Read aloud, Shadowing and Talk with AI with the microphone.
