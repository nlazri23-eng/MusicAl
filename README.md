# CrowDJ

A collaborative music and customer engagement platform for physical venues. Built with Flutter and Firebase.

---

## Table of Contents

- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Firebase Setup](#firebase-setup)
- [Running the App](#running-the-app)
- [Setting Up a Virtual Android Device](#setting-up-a-virtual-android-device)
- [Dev Quick Login](#dev-quick-login)

---

## Prerequisites

Make sure the following are installed before proceeding:

| Tool | Version | Download |
|---|---|---|
| Flutter SDK | 3.24.x or later | https://docs.flutter.dev/get-started/install |
| Dart SDK | Included with Flutter | — |
| Android Studio | Latest stable | https://developer.android.com/studio |
| Git | Any recent version | https://git-scm.com |
| Node.js | 18 or later (for Firebase CLI) | https://nodejs.org |

---

## Installation

### 1. Clone the repository

```bash
git clone https://your-bitbucket-repo-url/crowdj.git
cd crowdj
```

### 2. Install Flutter

Follow the official guide for your OS:
https://docs.flutter.dev/get-started/install/windows/mobile

After installing, verify everything is working:

```bash
flutter doctor
```

All items should show a green checkmark. If Android toolchain shows issues, see the [Android Studio section](#setting-up-a-virtual-android-device) below.

### 3. Accept Android licenses

```bash
flutter doctor --android-licenses
```

Type `y` and press Enter for each prompt.

### 4. Install project dependencies

```bash
flutter pub get
```

### 5. Install the FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
```

Then add the Pub cache to your system PATH (Windows):

- Open **Start** → search **"Environment Variables"**
- Under **User variables**, select **Path** → click **Edit**
- Click **New** and add:
  ```
  C:\Users\<YourUsername>\AppData\Local\Pub\Cache\bin
  ```
- Click **OK** and restart your terminal

### 6. Install the Firebase CLI

```bash
npm install -g firebase-tools
```

---

## Firebase Setup

### 1. Log in to Firebase

```bash
firebase login
```

This opens a browser — sign in with the Google account that owns the Firebase project.

### 2. Connect the app to Firebase

```bash
flutterfire configure
```

- Select the **CrowDJ (crowdj-spm26)** project
- Select platforms: **android, ios, web, windows**
- This generates `lib/firebase_options.dart` automatically — do not edit it manually

### 3. Enable Firebase services

In the [Firebase Console](https://console.firebase.google.com/project/crowdj-spm26):

- **Authentication** → Sign-in method → enable **Email/Password**
- **Firestore Database** → Create database → choose a region → start in **test mode** for development

---

## Running the App

### On the Android emulator

```bash
flutter run -d emulator-5554
```

Or list all available devices first:

```bash
flutter devices
flutter run -d <device-id>
```

### On Chrome (web)

```bash
flutter run -d chrome
```

### Hot reload vs hot restart

While the app is running:

| Key | Action |
|---|---|
| `r` | Hot reload — applies UI changes instantly |
| `R` | Hot restart — restarts the app and clears state |
| `q` | Quit |

---

## Setting Up a Virtual Android Device

### 1. Open Android Studio

Launch Android Studio. If it's your first time, let it finish installing the Android SDK.

### 2. Open the Device Manager

- From the welcome screen: click **More Actions → Virtual Device Manager**
- From inside a project: go to **View → Tool Windows → Device Manager**

### 3. Create a new virtual device

1. Click **+ Create Virtual Device**
2. Choose a device — recommended: **Pixel 8** (under the Phone category)
3. Click **Next**
4. Select a system image — recommended: **API 35 (Android 15)** or **API 36 (Android 16)**
   - If it shows a download icon next to the image, click it and wait for the download to finish
5. Click **Next** → **Finish**

### 4. Start the emulator

In the Device Manager, click the **play button (▶)** next to your new device. Wait for it to fully boot — you will see the Android home screen.

### 5. Run CrowDJ on the emulator

Once the emulator is running, in your terminal:

```bash
flutter run
```

Flutter will automatically detect the running emulator and deploy to it.

---

## Dev Quick Login

During development, the login screen shows three quick-login buttons at the bottom to bypass Firebase authentication. These only appear in **debug builds** and are invisible in production.

| Button | Role | Lands on |
|---|---|---|
| Blue — Alex Johnson | Registered User | Join Room screen |
| Orange — Sarah Mitchell | Business Owner | Business Dashboard |
| Red — CrowDJ Admin | Platform Admin | Admin Panel |

These are defined in `lib/config/dev_users.dart` and can be updated freely during development.
