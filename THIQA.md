# Thiqa Player (ثقة بلاير)

Android app built from the SkyStream codebase (https://github.com/akashdh11/skystream, commit f5523ae07d729b579be30976df8783a0b98c4559, GPL-3.0). The original SkyStream player (`lib/features/player`, `packages/vlc_player`) is kept unmodified.

## Changes from upstream
- App id `dev.thiqa.player`, label "ثقة بلاير".
- `AndroidManifest.xml`: ACTION_VIEW intent filters (video/*, HLS/DASH/mkv/mp4 mime types, content/file/http/https schemes) so the app is offered in "Open with".
- `MainActivity.kt`: reads the VIEW intent and passes the URI to Dart (`dev.thiqa.player/video_intent`).
- `lib/core/services/video_intent_service.dart` + 2 lines in `lib/main.dart`: opens the received video in the original player as a direct "Local" source.
- CI: `.github/workflows/build-apk.yml` (upstream workflows removed).

## License
GPL-3.0, see LICENSE. Corresponding source for any APK from this repo is this repo at the same commit.

## Status
See STATUS.md.
