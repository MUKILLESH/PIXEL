# Ashvale website and mobile player

Publish the contents of ../Ashvale-Website/ together on a static HTTPS host. Keep game/ beside play.html. The server must serve .wasm as application/wasm and allow files up to at least 123 MB for the standalone Windows build. Enable gzip or Brotli on the host to reduce transfer size. The single-threaded build needs no cross-origin isolation headers.

For local desktop testing run `python -m http.server 8080 --bind 127.0.0.1 --directory ../Ashvale-Website` from the repository root and open http://127.0.0.1:8080/. Opening HTML directly from disk cannot load the game. On a phone, open the hosted site in a WebGL 2 browser and select Play in browser. Tap Start fullscreen, then hold the phone sideways. The touch controls overlay the game. If the browser denies fullscreen or landscape locking, the player fills the viewport and rotates its layout in portrait. The game keeps its original 16:9 proportions. Save before leaving. Browser storage is local to that browser and origin.

The mobile player uses the bundled Godot Web export. It works independently of the Windows, Android and itch.io links in ../Ashvale-Website/releases.js. The pad maps to WASD, Act to E, Back to Escape, Menu to M, Bag to I, Save to F5 and Skip to X. Some in-game prompts still display keyboard labels.

To refresh the game after changing Godot content, put the official 4.7.2 stable web_nothreads_release.zip template in dist/ and run ./build-mobile.ps1 from PowerShell 7 in the repository root. The script uses the bundled Godot console executable, stages a copy of the game under dist/ and replaces ../Ashvale-Website/game/. The landing page and controls remain unchanged.


## Native builds (1.0.0)

The downloads directory contains a Windows x86-64 EXE with an embedded game pack and a signed Android APK for ARMv7 and ARM64. Allow downloads for both extensions when hosting. The website ZIP includes both builds. If changing links, update releases.js and the matching fallback hrefs in index.html.

On this machine the native build scripts and isolated toolchain are in dist/. Use PowerShell 7 from the project root. Run dist/build-pc.ps1 first to stage a fresh project, then dist/export-android.ps1 and dist/sign-android.ps1. Check the logs for errors before signing. Android uses scripts/ui/android_controls.gd as a staged autoload with fractional scaling and fullscreen landscape. Increase version/code for updates and keep io.itch.srmukillesh.ashvale and the signing key unchanged. After rebuilding, dist/verify-package.py creates and checks the website ZIP.

The local Android release keystore is in %USERPROFILE%\.android\ashvale-release\ashvale.p12. Its password is encrypted with Windows DPAPI in password.dpapi for this Windows account. Back up the keystore and its recovered password securely before moving machines or resetting the account. Keep them outside the repository and website.
