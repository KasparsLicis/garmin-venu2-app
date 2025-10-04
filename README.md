# My Time Track Garmin Activity

## Overview
My Time Track is a Garmin Connect IQ activity tuned for cold plunges, pool recovery, and other wet sessions where touch input becomes unreliable. Built for the Venu 2, it keeps control on the hardware buttons so you can glance at the essentials—total time, interval splits, and live heart rate—without worrying about stray taps. Press Start once to begin tracking, tap Back to drop lap markers, press Start again to pause, and while paused press Back to jump into the summary. Garmin firmware still reserves the left-to-right swipe gesture to exit, but every other interaction stays in your hands; one final Start press leaves the summary and closes the app.

## Feature Highlights
- Minimal display focused on total elapsed time, current interval, and instantaneous heart rate.
- Button-first workflow: Start to run/pause, Back for laps, Back while paused for the summary, Start from the summary to exit.
- Continuous heart-rate sampling with graceful fallback when the sensor cannot provide data.
- Summary screen with compact totals and lap breakdowns sized for quick review.

## Project Structure
```
app/
  manifest.xml            # Connect IQ manifest targeting Venu 2
  resources/              # Layouts, fonts, and strings
  source/                 # Monkey C source files and services
monkey.jungle             # Build configuration for monkeyc/monkeydo
tests/                    # TimerService unit-test scaffold (manual)
```

## Prerequisites
- [Connect IQ SDK 8.x](https://developer.garmin.com/connect-iq/sdk/) installed via the Garmin SDK Manager, including the **Venu 2** device profile.
- Developer key at `%APPDATA%\Garmin\ConnectIQ\developer_key`. You can create it from VS Code by installing Garmin's **Monkey C** extension, opening the Command Palette (`Ctrl+Shift+P` / `Cmd+Shift+P`), and running **Garmin: Generate Developer Key** (choose a password when prompted).
- Garmin’s Monkey C VS Code extension if you prefer IDE build/debug commands (set the SDK path in the extension settings).
- (Recommended) Add the SDK `bin` directory to your `PATH` so `monkeyc` and `monkeydo` are available in any terminal.

## Build
You can build either from VS Code (extension) or the command line:

### VS Code
1. Install the Monkey C extension and point it to the SDK path in *Settings → Garmin Connect IQ → Sdk Path*.
2. Open this project folder in VS Code.
3. Run **Garmin: Build** from the Command Palette. The extension invokes `monkeyc` and writes the output to `build/garmin-app.prg`.

### Command Line
1. Open a terminal in the SDK `bin` directory (for example `C:\Users\<you>\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-8.x.x\bin`).
2. Compile for the Venu 2 simulator/device:
   ```powershell
   .\monkeyc.bat `
       -o "C:\Projects\garmin-app\build\garmin-app.prg" `
       -f "C:\Projects\garmin-app\monkey.jungle" `
       -y "%APPDATA%\Garmin\ConnectIQ\developer_key" `
       -d venu2
   ```
   This produces `build\garmin-app.prg` (simulator-compatible) plus debug XML metadata.

## Run in the Simulator
1. Launch the Connect IQ simulator (`simulator.exe`) and select the **Venu 2** profile.
2. Use either build method above to create `build\garmin-app.prg`.
3. Sideload the app:
   ```powershell
   .\monkeydo.bat "C:\Projects\garmin-app\build\garmin-app.prg" venu2
   ```
4. Drive the activity with the simulator’s Start/Stop and Back buttons. To see heart-rate values, open the simulator’s **Sensor Streams** panel and toggle the heart-rate stream on.

## Install on a Garmin Watch
1. Build the PRG file as described earlier.
2. Connect the Venu 2 over USB; it mounts as a storage device (typically `GARMIN`).
3. Copy the PRG into `GARMIN\APPS`—drag-and-drop in your file manager or run:
   ```powershell
   Copy-Item "C:\Projects\garmin-app\build\garmin-app.prg" "E:\GARMIN\APPS\"  # replace E: with the watch drive
   ```
   (You can also use the Connect IQ App Manager’s **Side Load App** if preferred.)
4. Safely eject the device. The activity appears on the watch as **My Time Track**.
5. Workflow recap on-device: Start begins timing, Back records laps, Start pauses, Back while paused opens the summary, Start from the summary exits the app.

## Troubleshooting
- Missing profile errors from `monkeyc`? Launch the Garmin SDK Manager and install the Venu 2 profile.
- `monkeydo` unable to connect? Confirm the simulator is running and set to Venu 2, or close other simulator instances.
- Seeing `--` for heart rate? In the simulator, enable the heart-rate stream; on the device, ensure Sensors permission is granted and the watch has a live lock.

### Heart-Rate Simulation Data
- The 	tests/simulated_hr_1min.fit file contains a one-minute heart-rate trace for the simulator. In the CIQ Simulator choose **Simulation → Activity Data → Load FIT/GPX Playable File**, select this FIT file, and press Play to stream realistic BPM values into the app.\n
