Device configuration for the Samsung Galaxy J7 Prime

Copyright (C) 2017 The LineageOS Project
Copyright (C) 2017 Siddhant Naik

 Licensed under the Apache License, Version 2.0 (the "License");
 you may not use this file except in compliance with the License.
 You may obtain a copy of the License at

      http://www.apache.org/licenses/LICENSE-2.0

------------------------------------------------------------------

## Android 13 ARM64 boot (required for both SIM variants)

From the ROM source root after syncing, before the first build:

```sh
bash device/samsung/on7xelte/patches/prepare-legacy-hal.sh
```

This applies the RIL and GNSS service patches outside the device tree. The
Samsung GPS module and RIL shims are ARM32. Check the installed services after
building: both should be ELF 32-bit ARM even on an ARM64 system.

```sh
file "$ANDROID_PRODUCT_OUT"/system/vendor/bin/hw/{rild,android.hardware.gnss@1.0-service}
```

## Android 13 camera compatibility

See [camera/README.md](camera/README.md) for the camera fixes, blob verification,
and remote rebuild/device-test checklist.

## Android 13 IMS

Apply the NIST SIP patch once from the Android source root **before building**:

```sh
git -C external/nist-sip apply "$PWD/device/samsung/on7xelte/patches/external_nist-sip-locale.patch"
```

`ImsUri` uses the boot class path parser in `voip-common`. Its SIP tokens and
lookup tables need locale-independent casing, including on Turkish systems.
The patch targets Android 13 `external/nist-sip` (fd748a5). Keep the IMS APK
on the existing platform signing path. Include the updated legacy radio service
in the same build so the framework receives Base64 SIM authentication responses.

## In-call earpiece volume (Android 13)

Apply the audio HAL patch once from the Android source root before building:

```sh
git -C hardware/samsung apply "$PWD/device/samsung/on7xelte/patches/hardware_samsung-earpiece-volume.patch"
```

The patch targets LineageOS `hardware/samsung` branch `lineage-20` (65fcb7b).
`include/samsung_audio.h` opts this device into local receiver volume control.
Keep its DAC ceiling in sync with the NB and WB handset paths in
`configs/audio/mixer_paths_0.xml`. The patch is needed in addition to the
header: rebuild `audio.primary.universal7870` and include the 32-bit HAL.

On an active handset call, check single presses and held volume keys while
listening to continuous speech. `adb shell tinymix 84` should show `DAC Gain`
changing on both channels, with a maximum of 118. Switch to speaker and back,
check that the previous handset level returns, and check playback after hangup.
