# Guide: Running RescueLink in Android Studio

Follow these steps to set up and run the RescueLink Flutter app in Android Studio.

## Prerequisites

1.  **Flutter SDK**: Ensure Flutter is installed. (Current local path: `C:\src\flutter`)
2.  **Android Studio**: Install Android Studio with the **Flutter** and **Dart** plugins.
3.  **Android SDK**: Ensure the Android SDK is configured in Android Studio.

## Steps to Run (Mobile/Emulator)

1.  **Open the Project**:
...
5.  **Running the Web App**:
    - Select **Chrome (web)** or **Edge (web)** in the device dropdown menu.
    - Click the **green "Run" button**.

## Running the Backend (Required for SOS Features)

The web app requires the Python backend to be running for real-time SOS updates.
1. Open a new terminal in Android Studio.
2. Run these commands:
   ```bash
   # Create a Windows-native virtual environment if not already there
   py -m venv .venv_win
   # Activate it
   .\.venv_win\Scripts\activate
   # Install dependencies
   pip install -r backend/requirements.txt
   # Start the server
   cd backend
   python app.py
   ```
    - Launch Android Studio.
    - Click **Open** and select the `flutter_app` folder (located at `d:\DYP_Hackathon\DYP_Hackathon\flutter_app`).
    - *Note: Open the `flutter_app` directory, NOT the `android` directory, for full Flutter support.*

2.  **Get Dependencies**:
    - Once the project is open, a bar may appear at the top saying "Pubspec has been edited". Click **'Pub get'**.
    - Alternatively, open the terminal in Android Studio and run:
      ```bash
      flutter pub get
      ```

3.  **Set Up a Device**:
    - Open the **Device Manager** in Android Studio (top right icons).
    - Start an existing **Android Emulator** or connect a **Physical Android Device** via USB (ensure USB Debugging is enabled).

4.  **Run the App**:
    - Select your device in the dropdown menu in the top toolbar.
    - Click the **green "Run" button** (or press `Shift + F10`).
    - The app will build and launch on your device/emulator.

## Troubleshooting

- **"Unknown run configuration type" Error**:
  - This means the **Flutter Plugin** is not installed or enabled in Android Studio.
  1. Go to **File > Settings** (on Windows).
  2. Select **Plugins** in the left sidebar.
  3. Go to the **Marketplace** tab and search for **"Flutter"**.
  4. Click **Install**. It will ask to also install the "Dart" plugin; click **Yes**.
  5. **Restart Android Studio** after installation.
  6. After restart, the Run button should work.

- **Wait for Device**: If the dropdown says "Select Device" or "Connecting...", the run button will be disabled until a device is fully ready. Wait for the emulator to finish booting.

- **SDK Paths**: If Android Studio complains about SDK paths, go to **File > Settings > Languages & Frameworks > Flutter** and ensure the Flutter SDK path is correct.
- **Gradle Sync**: If you see Gradle errors, try **File > Invalidate Caches... > Invalidate and Restart**.
