# BackgroundAssets

Downloads of an app's assets, by the app itself or as asset packs.

## What is here

- `BackgroundAssetsPrivate`: the list of downloads and whose turn it is. It builds and is tested on Linux.
- `BADownloadManager` loads downloads over `NSURLSession`, those in the foreground at once and the others one after the other by
  their priority, and tells its delegate. The files are kept in the app's caches folder.
- `BADownload` and `BAURLDownload`, with copies and archives.

## What is not

- Downloads while the app isn't running, and app extensions. A download ends with the program, and an essential one is refused
  with `BAErrorCodeDownloadEssentialDownloadNotPermitted`.
- Application groups: the identifier is kept and not checked. The system raises an exception when the group isn't
  available to the program.
- Asset packs: there are none, so that no file or language is found, and no data is read as a manifest, whose format isn't
  documented.
- Exclusive control among several programs: it is given to one handler after the other in this one.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
swift test --filter BackgroundAssetsPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh BackgroundAssets
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh BackgroundAssets .build/scaffolds/BackgroundAssets
Scripts/check-scaffold.py BackgroundAssets
```
