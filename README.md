# VCamPro (experimental)

An early Theos / rootless jailbreak project for Dopamine. This repository is a **preview-overlay proof of concept**, not a complete virtual camera.

## Current behavior

- Hooks `AVCaptureVideoPreviewLayer` when a capture session is assigned.
- If enabled, displays a selected local image or video over the camera preview.
- Video playback is configured to loop.

## Important limitation

This version overlays the on-screen preview only. It does **not** replace camera sample buffers, so it does not change the actual image/video captured or frames delivered to other applications. It is not yet the requested full fake-camera implementation.

No Settings UI or in-app media picker is included in this first prototype. Configure it by creating:

`/var/mobile/Library/Preferences/com.vcampro.tweak.plist`

Example image configuration:

```plist
{
    Enabled = true;
    MediaType = "image";
    MediaPath = "/var/mobile/Media/VCamPro/sample.jpg";
}
```

Example looping video configuration:

```plist
{
    Enabled = true;
    MediaType = "video";
    MediaPath = "/var/mobile/Media/VCamPro/clip.mp4";
}
```

Ensure the media file exists at the exact path and is readable by the target app. After changing preferences, restart the target app.

## Build

Requires Theos and an iOS SDK.

```sh
make package
```

The rootless package should be generated under `packages/`.

## Install

Copy the generated `.deb` to the iPhone and install with Sileo or:

```sh
dpkg -i com.vcampro.tweak_*.deb
```

## GitHub Actions

The workflow in `.github/workflows/build.yml` attempts a Theos rootless build on pushes and pull requests. Check the Actions log; a successful workflow is not proof that the tweak works on-device.

## Compatibility

Targeted at Dopamine rootless on iOS 17.3.1 (arm64/arm64e). Not yet device-tested. APIs and preview-layer behavior may differ by app.
