# Spotify — UIKit Music Player

Open `Spotify.xcodeproj` in Xcode. Select an iPhone simulator and press Run. No packages or network connection are required. For a physical iPhone, choose your development team in Signing & Capabilities.

The screen uses three nested UIStackViews, a square cover, and safe-area constraints exclusively in Main.storyboard. Swift connects to the storyboard with IBOutlet and IBAction. TrackLibrary contains ten tracks; AVAudioPlayer handles pause/resume, previous/next, wrap-around, and automatic advance. Missing or invalid audio produces an alert.

## Audio and artwork
All ten 16-second instrumental demo loops and cover images were synthesized for this project. They are not Spotify recordings or commercial songs. You may use and modify these generated assets without royalties. No Spotify API or account is used. Replace bundled resources and TrackLibrary entries to use your own licensed tracks.

## Manual lab check
Run on iPhone SE (3rd generation) and iPhone 16 Pro Max in portrait. Verify the cover is square, text is visible, and all controls fit. Play, pause, change tracks while playing and paused, go previous from the first track and next from the last, and let a track finish. Capture screenshots on both devices and a 20–30 second recording for your submission. Those captures and GitHub publication are not included in this project.

## Verification in this environment
Project syntax and bundled MP3 files were validated. The Xcode build could not finish because Interface Builder reported “iOS 26.2 Platform Not Installed” and CoreSimulator services were unavailable. Device screenshots and playback have not been verified.
