# Internet Tile

An Xposed module that brings back the combined Internet quick settings tile on Android 17.

Android 17 splits the Internet tile into separate Wi-Fi and mobile data tiles: System UI turns `internet` in the saved tile list into `wifi` and reports the Internet tile as unavailable. The module keeps the saved list as it is and makes the tile available again; tapping it opens the Internet panel with Wi-Fi and mobile data together.

<p align="center">
  <img src=".github/assets/tile.png" alt="The Internet tile in quick settings" height="360">
  <img src=".github/assets/panel.png" alt="The Internet panel with Wi-Fi and mobile data" height="360">
</p>

## Installing

Needs Android 17 and an Xposed framework with the [libxposed](https://github.com/libxposed/api) API 101 or later. Tested with stock Pixel 7a CP4A.261205.008.B2 and [Vector](https://github.com/JingMatrix/Vector) 2.2.

1. Install [the APK from the latest release](https://github.com/hilorioze/internet-tile/releases/latest/download/internet-tile-release.apk) and enable the module in the framework's manager; its scope is System UI
2. Reboot
3. Add the Internet tile in the quick settings editor

## Development

[devenv](https://devenv.sh/) provides the JDK and the Android SDK; `./gradlew assembleDebug` builds an APK signed with the debug key. Release builds are signed with the keystore at the `hiloriozeKeystore` Gradle property and the password in `hiloriozeKeystorePassword`; CI takes them from the `KEYSTORE` and `KEYSTORE_PASSWORD` secrets.

`devenv test` runs treefmt (alejandra, deadnix, statix, keep-sorted), actionlint, eclint and a merge conflict check.

## License

[MIT](LICENSE)
