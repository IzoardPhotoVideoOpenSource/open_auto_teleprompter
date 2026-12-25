# Tested configurations for Android

The following configurations were tested for Release 1.0, including final device acceptance of the signed production candidate 1.0.0+4 on 16 December 2026 and a supplementary Bluetooth microphone test on 23 December 2026.

## Device configurations

| Phone | Android version | Processor architecture | Normal teleprompter | Transparent camera overlay |
| --- | --- | --- | --- | --- |
| Oppo Find X9 Pro (CPH2791) | Android 17 | ARM64 | Pass | Pass |
| Samsung Galaxy Note 20 Ultra 5G (SM-N986B) | Android 13 | ARM64 | Pass | Pass |
| Samsung Galaxy Note 9 (SM-N960F) | Android 10 | ARM64 | Pass | Unavailable by design |

Fresh installation and updates from the preceding signed candidate passed on all three phones. Installation was tested using ADB on the Oppo and the Android package installer on both Samsung phones.

Applicable permissions, plain-text and Markdown script selection, English and French interface and [speech following](../glossary.md#speech-following), [speech model](../glossary.md#speech-recognition-model) acquisition, offline operation, display preferences, pausing and swipe-based repositioning were verified. Settings and downloaded speech models were retained after updating.

The [transparent overlay](../glossary.md#transparent-overlay) and floating restore control passed on the Oppo and Galaxy Note 20 Ultra. The Galaxy Note 9 correctly omitted the overlay permissions and controls. The overlay requires Android 11 or later and is unavailable on devices classified by Android as low-RAM. For use with a camera app, see [Controlling the overlay](../camera-overlay.md).

Android 7–9 meet the minimum installation requirement but have not been tested on physical devices. ARMv7 and x86-64 are included in the Android build but have not been tested on physical devices.

## Microphone configurations

The following configurations were tested on an Oppo Find X9 Pro (CPH2791), Android 17:

| Input | Connection | English | French |
| --- | --- | --- | --- |
| Oppo built-in microphone | Internal | Pass | Pass |
| RØDE Wireless PRO | USB-C receiver in Merged mode | Pass | Pass |
| DJI Mic 2 | USB receiver | Pass | Pass |
| DJI Mic 2 | Direct Bluetooth transmitter | Pass | Pass |

The final release tests also confirmed microphone operation and interruption recovery on the Galaxy Note 20 Ultra using its built-in microphone, the RØDE Wireless PRO and DJI Mic 2 USB receivers, and the DJI Mic 2 direct Bluetooth transmitter. On the Galaxy Note 9, the built-in microphone and the same two USB receivers passed operation and interruption recovery checks. In the supplementary Note 9 test, the DJI Mic 2 paired over Bluetooth but did not supply usable audio to the teleprompter. Individual English and French results for each Samsung microphone configuration were not separately recorded.

Direct Bluetooth microphone support in Release 1.0.0 is limited to compatible devices running Android 12 or later. It was verified on Android 13 and 17; Android 12 has not been separately tested. For earlier Android versions, use the device's built-in microphone, a compatible USB microphone, or a wireless microphone with a USB receiver.

In further tests on the Oppo, speech recognition continued after disconnecting the RØDE USB receiver and worked after reconnecting it. The DJI Mic 2 Bluetooth connection recovered after switching the transmitter off and on.

See [Microphones](../microphones/index.md) for setting up your microphone, or [Troubleshooting](../troubleshooting.md#my-external-microphone-is-not-being-used) if it is not working as expected.

## Release qualification evidence

The [Android release qualification and compatibility record](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/blob/main/documentation/development/android-release-qualification.md) in the source repository provides the full technical evidence, including the exact production candidate, test results and installation and update checks.
