# IconServices

A private framework that makes the pictures of icons. It has no public header or documentation, so only the part that programs with layered icons
and icons of bundles need is here.

## Layout

- `include/IconServices`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Sources`: `ISImageDescriptor`, which picture is wanted; `ISIconLayerElement` and `ISIconLayerGroup`, the layers of an icon; and `ISIcon`.

It is built over IconFoundation.

## Behavior

- A bundle's icon is read from the file that its `CFBundleIconFile` names. The bundle must be the program's own or one that it has loaded.
- An icon of layers is drawn from its pictures, with the colors and opacities for the appearance asked for.
- An icon that isn't found is a gray square with round corners.

## Not implemented

- Shapes, borders, badges, tints, shadows, blur, translucency and highlights of icons. Their settings are kept, and nothing is drawn for them.
- Icons in asset catalogs, icons of files, types and programs that aren't loaded, symbols, the cache on disk and its service, archives, and all
  other classes and functions of the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh IconServices
```
