# Distributing "Entropy" for iPad

Congratulations on finishing your app! Since you built this in **Swift Playgrounds** on iPad, you have a streamlined path to both personal use and the App Store.

## Option 1: Personal Use (and sharing with friends)

If you just want to use the app yourself or share it with a few people who have Swift Playgrounds:

1.  **Run on Your iPad**:
    *   Simply keep the project in Swift Playgrounds. You can run it anytime.
    *   To "install" it to your Home Screen: Tap the **App Settings** (icon at top left) -> **Install on this iPad**.
        *   *Note: This creates a shortcut that launches the app directly without opening the editor first.*

2.  **Share the Project File**:
    *   Go to the main "My Apps" screen in Swift Playgrounds.
    *   Long-press your "Entropy" app project.
    *   Tap **Share** -> **AirDrop** (to friends) or **Save to Files**.
    *   Anyone with an iPad and Swift Playgrounds can open this file and run your app.

---

## Option 2: Public Distribution (App Store & TestFlight)

To release it to the world, you need to upload it to **App Store Connect**. You can do this *directly* from Swift Playgrounds!

### Prerequisites
*   You must have enrolled in the **Apple Developer Program** ($99/year).
*   You need an active internet connection.

### Steps to Submit

1.  **Prepare App Settings**:
    *   Open your App Settings (top left icon).
    *   **Name**: Ensure it is "Entropy".
    *   **Accent Color**: Choose your brand color.
    *   **Capabilities**: Ensure you have only what you need (likely nothing special for this app).
    *   **Version**: Set to `1.0`.

2.  **Upload to App Store Connect**:
    *   In the App Settings menu, tap **Upload to App Store Connect**.
    *   Sign in with your Apple ID (Developer Account).
    *   Swift Playgrounds will check your code for errors and then upload the build.

3.  **TestFlight (Beta Testing)**:
    *   Once uploaded, go to [App Store Connect](https://appstoreconnect.apple.com) in Safari.
    *   Go to **My Apps** -> **Entropy**.
    *   Click **TestFlight**.
    *   Add yourself (and friends) as testers. You will get an email to install the "Real" app via the TestFlight app.
    *   *This works exactly like a real App Store app!*

4.  **Publish to App Store**:
    *   In App Store Connect, go to the **App Store** tab.
    *   Fill in your screenshots (you can take them on your iPad!), description, and keywords.
    *   Submit for Review.
    *   Once approved (usually 24-48 hours), your app will be live for everyone to download!

### Tips for Approval
*   **Screenshots**: Make sure to take beautiful screenshots of your Shelves, Note Editor, and Calculator.
*   **Privacy Policy**: You might need a simple website with a privacy policy. Since your app saves data locally (`EntropyStore` uses JSON/UserDefaults), you can state "Data is stored locally on the user's device."

---

## Option 3: Free Side-loading (Mac Required)

If you cannot pay the $99 fee but have access to a Mac (your friend's), you can install the app for **FREE**.

**limitations**: The app will expire every **7 days**. You must reconnect to the Mac to "refresh" it.

### Step 1: Export from iPad
1.  Open Swift Playgrounds on iPad.
2.  Go to the "My Apps" gallery.
3.  Long-press "Entropy" -> **Share**.
4.  **AirDrop** it to your friend's Mac (or save to Files and email it). It will be a file ending in `.swiftpm`.

### Step 2: Install via Xcode (on Mac)
1.  Open the `.swiftpm` file on the Mac. It will open in **Xcode**.
2.  Connect your iPad to the Mac via USB cable.
3.  In Xcode, look at the top toolbar (Scheme selector). Select your **iPad** as the destination (instead of a Simulator).
4.  **Signing Setup**:
    *   Click the Project icon (blue icon on left) -> **Signing & Capabilities**.
    *   **Team**: Click "Add an Account" -> Log in with **YOUR Apple ID** (it's free).
    *   Select your "Personal Team".
5.  **Run**: Click the "Play" (Run) button.
    *   Unlock your iPad. The app will install!

### Step 3: Trust Developer (on iPad)
1.  The app will appear but won't launch yet ("Untrusted Developer").
2.  On iPad, go to **Settings** -> **General** -> **VPN & Device Management**.
3.  Tap your email address under "Developer App".
4.  Tap **Trust**.

**Done!** You now have "Entropy" on your Home Screen as a real app.
