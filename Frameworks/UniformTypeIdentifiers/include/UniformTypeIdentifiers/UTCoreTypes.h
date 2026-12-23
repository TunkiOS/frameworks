#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UTDefines.h>
#import <UniformTypeIdentifiers/UTType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Anything in a file system: files, folders and links.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeItem __attribute__((swift_private));
/// Anything that holds content for people, such as a document.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeContent __attribute__((swift_private));
/// Content of several kinds together.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeCompositeContent __attribute__((swift_private));
/// A file that can be mounted as a disk.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeDiskImage __attribute__((swift_private));
/// Any row of bytes.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeData __attribute__((swift_private));
/// A folder or a package.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeDirectory __attribute__((swift_private));
/// Something that points to something else.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeResolvable __attribute__((swift_private));
/// A symbolic link.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeSymbolicLink __attribute__((swift_private));
/// Something that can be run.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeExecutable __attribute__((swift_private));
/// A folder where a volume is mounted.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMountPoint __attribute__((swift_private));
/// A Finder alias.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAliasFile __attribute__((swift_private));
/// Bookmark data for a URL.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeURLBookmarkData __attribute__((swift_private));
/// A URL.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeURL __attribute__((swift_private));
/// A URL of a file.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeFileURL __attribute__((swift_private));
/// Text of any kind, with markup or without.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeText __attribute__((swift_private));
/// Text without markup.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePlainText __attribute__((swift_private));
/// Plain text as UTF-8.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeUTF8PlainText __attribute__((swift_private));
/// Plain text as UTF-16 for exchange, with a byte order mark.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeUTF16ExternalPlainText __attribute__((swift_private));
/// Plain text as UTF-16 in the machine's byte order.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeUTF16PlainText __attribute__((swift_private));
/// Values with a separator between them.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeDelimitedText __attribute__((swift_private));
/// Values with commas between them.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeCommaSeparatedText __attribute__((swift_private));
/// Values with tabs between them.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeTabSeparatedText __attribute__((swift_private));
/// Values with tabs between them, as UTF-8.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeUTF8TabSeparatedText __attribute__((swift_private));
/// Rich text.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeRTF __attribute__((swift_private));
/// A document in HTML.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeHTML __attribute__((swift_private));
/// A document in XML.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeXML __attribute__((swift_private));
/// A document in YAML.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeYAML __attribute__((swift_private));
/// A document in CSS.
__attribute__((visibility("default"))) extern UTType *const UTTypeCSS __attribute__((swift_private)) API_AVAILABLE(macos(15.0), macCatalyst(18.0), ios(18.0), watchos(11.0), tvos(18.0));
/// Source code of any language.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeSourceCode __attribute__((swift_private));
/// Source code in assembly language.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAssemblyLanguageSource __attribute__((swift_private));
/// Source code in C.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeCSource __attribute__((swift_private));
/// Source code in Objective-C.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeObjectiveCSource __attribute__((swift_private));
/// Source code in Swift.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeSwiftSource __attribute__((swift_private));
/// Source code in C++.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeCPlusPlusSource __attribute__((swift_private));
/// Source code in Objective-C++.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeObjectiveCPlusPlusSource __attribute__((swift_private));
/// A header for C.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeCHeader __attribute__((swift_private));
/// A header for C++.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeCPlusPlusHeader __attribute__((swift_private));
/// A script of any language.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeScript __attribute__((swift_private));
/// An AppleScript as text.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAppleScript __attribute__((swift_private));
/// A compiled script for the Open Scripting Architecture.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeOSAScript __attribute__((swift_private));
/// The same as a bundle.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeOSAScriptBundle __attribute__((swift_private));
/// JavaScript.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeJavaScript __attribute__((swift_private));
/// A shell script.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeShellScript __attribute__((swift_private));
/// A Perl script.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePerlScript __attribute__((swift_private));
/// A Python script.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePythonScript __attribute__((swift_private));
/// A Ruby script.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeRubyScript __attribute__((swift_private));
/// A PHP script.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePHPScript __attribute__((swift_private));
/// A makefile.
__attribute__((visibility("default"))) extern UTType *const UTTypeMakefile __attribute__((swift_private)) API_AVAILABLE(macos(12.0), macCatalyst(15.0), ios(15.0), watchos(8.0), tvos(15.0));
/// A document in JSON.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeJSON __attribute__((swift_private));
/// A document in Markdown.
__attribute__((visibility("default"))) extern UTType *const UTTypeMarkdown __attribute__((swift_private)) API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0));
/// A property list in any form.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePropertyList __attribute__((swift_private));
/// A property list as XML.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeXMLPropertyList __attribute__((swift_private));
/// A property list in its binary form.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeBinaryPropertyList __attribute__((swift_private));
/// A PDF document.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePDF __attribute__((swift_private));
/// A rich text document with its attachments, as a package.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeRTFD __attribute__((swift_private));
/// Rich text with its attachments, in one piece.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeFlatRTFD __attribute__((swift_private));
/// A web page with all that belongs to it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeWebArchive __attribute__((swift_private));
/// An image of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeImage __attribute__((swift_private));
/// Data in the format JPEG.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeJPEG __attribute__((swift_private));
/// Data in the format TIFF.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeTIFF __attribute__((swift_private));
/// Data in the format GIF.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeGIF __attribute__((swift_private));
/// Data in the format PNG.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePNG __attribute__((swift_private));
/// Icons for the Mac.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeICNS __attribute__((swift_private));
/// Data in the format BMP.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeBMP __attribute__((swift_private));
/// Icons for Windows.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeICO __attribute__((swift_private));
/// What a camera's sensor saw, in any form.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeRAWImage __attribute__((swift_private));
/// An SVG image.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeSVG __attribute__((swift_private));
/// A photo with a short movie.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeLivePhoto __attribute__((swift_private));
/// Data in the format HEIF.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeHEIF __attribute__((swift_private));
/// Data in the format HEIC.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeHEIC __attribute__((swift_private));
/// Several HEIC images in a row.
__attribute__((visibility("default"))) extern UTType *const UTTypeHEICS __attribute__((swift_private)) API_AVAILABLE(macos(15.0), macCatalyst(18.0), ios(18.0), watchos(11.0), tvos(18.0));
/// Data in the format WebP.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeWebP __attribute__((swift_private));
/// Data in the format EXR.
__attribute__((visibility("default"))) extern UTType *const UTTypeEXR __attribute__((swift_private)) API_AVAILABLE(macos(15.0), macCatalyst(18.0), ios(18.0), watchos(11.0), tvos(18.0));
/// Data in the format DNG.
__attribute__((visibility("default"))) extern UTType *const UTTypeDNG __attribute__((swift_private)) API_AVAILABLE(macos(15.0), macCatalyst(18.0), ios(18.0), watchos(11.0), tvos(18.0));
/// Data in the format JPEGXL.
__attribute__((visibility("default"))) extern UTType *const UTTypeJPEGXL __attribute__((swift_private)) API_AVAILABLE(macos(15.2), macCatalyst(18.2), ios(18.2), watchos(11.2), tvos(18.2));
/// Three-dimensional content of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTType3DContent __attribute__((swift_private));
/// A Universal Scene Description.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeUSD __attribute__((swift_private));
/// The same with all that belongs to it, in one file.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeUSDZ __attribute__((swift_private));
/// A scene for RealityKit.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeRealityFile __attribute__((swift_private));
/// A scene for SceneKit.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeSceneKitScene __attribute__((swift_private));
/// An object that ARKit can recognize.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeARReferenceObject __attribute__((swift_private));
/// Sound, pictures, or both.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAudiovisualContent __attribute__((swift_private));
/// Moving pictures, with or without sound.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMovie __attribute__((swift_private));
/// Moving pictures without sound.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeVideo __attribute__((swift_private));
/// Sound without pictures.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAudio __attribute__((swift_private));
/// A QuickTime movie.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeQuickTimeMovie __attribute__((swift_private));
/// An MPEG movie.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMPEG __attribute__((swift_private));
/// MPEG-2 video.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMPEG2Video __attribute__((swift_private));
/// An MPEG-2 transport stream.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMPEG2TransportStream __attribute__((swift_private));
/// MP3 audio.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMP3 __attribute__((swift_private));
/// An MPEG-4 movie.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMPEG4Movie __attribute__((swift_private));
/// MPEG-4 audio.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMPEG4Audio __attribute__((swift_private));
/// MPEG-4 audio that Apple protects.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAppleProtectedMPEG4Audio __attribute__((swift_private));
/// MPEG-4 video that Apple protects.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAppleProtectedMPEG4Video __attribute__((swift_private));
/// Data in the format AVI.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAVI __attribute__((swift_private));
/// Data in the format AIFF.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAIFF __attribute__((swift_private));
/// Data in the format WAV.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeWAV __attribute__((swift_private));
/// Notes to play, as MIDI.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMIDI __attribute__((swift_private));
/// A playlist of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePlaylist __attribute__((swift_private));
/// An M3U playlist.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeM3UPlaylist __attribute__((swift_private));
/// A folder that the user sees as one.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeFolder __attribute__((swift_private));
/// The top of a volume.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeVolume __attribute__((swift_private));
/// A folder that the user sees as a file.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePackage __attribute__((swift_private));
/// A folder with a fixed inside, as Bundle reads it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeBundle __attribute__((swift_private));
/// A plug-in.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePluginBundle __attribute__((swift_private));
/// A plug-in that reads files for Spotlight.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeSpotlightImporter __attribute__((swift_private));
/// A plug-in that shows files in Quick Look.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeQuickLookGenerator __attribute__((swift_private));
/// An XPC service.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeXPCService __attribute__((swift_private));
/// A framework.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeFramework __attribute__((swift_private));
/// An app of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeApplication __attribute__((swift_private));
/// An app as a bundle.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeApplicationBundle __attribute__((swift_private));
/// An extension of an app.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeApplicationExtension __attribute__((swift_private));
/// A program for the command line.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeUnixExecutable __attribute__((swift_private));
/// A program for Windows.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeEXE __attribute__((swift_private));
/// A pane for the system's settings.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeSystemPreferencesPane __attribute__((swift_private));
/// Files packed into one, in any form.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeArchive __attribute__((swift_private));
/// A gzip archive.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeGZIP __attribute__((swift_private));
/// A bzip2 archive.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeBZ2 __attribute__((swift_private));
/// A zip archive.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeZIP __attribute__((swift_private));
/// An Apple Archive.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeAppleArchive __attribute__((swift_private));
/// A tar archive.
__attribute__((visibility("default"))) extern UTType *const UTTypeTarArchive __attribute__((swift_private)) API_AVAILABLE(macos(15.0), macCatalyst(18.0), ios(18.0), watchos(11.0), tvos(18.0));
/// A spreadsheet of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeSpreadsheet __attribute__((swift_private));
/// A presentation of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePresentation __attribute__((swift_private));
/// A database of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeDatabase __attribute__((swift_private));
/// A message of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeMessage __attribute__((swift_private));
/// What is known of a person.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeContact __attribute__((swift_private));
/// The same as a vCard.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeVCard __attribute__((swift_private));
/// Something to do.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeToDoItem __attribute__((swift_private));
/// An event in a calendar.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeCalendarEvent __attribute__((swift_private));
/// An email message.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeEmailMessage __attribute__((swift_private));
/// A file that leads to a place on the internet.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeInternetLocation __attribute__((swift_private));
/// The same as Windows writes it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeInternetShortcut __attribute__((swift_private));
/// A font of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeFont __attribute__((swift_private));
/// A bookmark of any kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeBookmark __attribute__((swift_private));
/// Keys and certificates as PKCS #12.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypePKCS12 __attribute__((swift_private));
/// An X.509 certificate.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeX509Certificate __attribute__((swift_private));
/// An EPUB book.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeEPUB __attribute__((swift_private));
/// What a program wrote down.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern UTType *const UTTypeLog __attribute__((swift_private));
/// A pattern of haptics and sound.
__attribute__((visibility("default"))) extern UTType *const UTTypeAHAP __attribute__((swift_private)) API_AVAILABLE(macos(14.0), macCatalyst(17.0), ios(17.0), watchos(10.0), tvos(17.0));
/// A document in GeoJSON.
__attribute__((visibility("default"))) extern UTType *const UTTypeGeoJSON __attribute__((swift_private)) API_AVAILABLE(macos(15.0), macCatalyst(18.0), ios(18.0), watchos(11.0), tvos(18.0));
/// What is known of a link.
__attribute__((visibility("default"))) extern UTType *const UTTypeLinkPresentationMetadata __attribute__((swift_private)) API_AVAILABLE(macos(15.0), macCatalyst(18.0), ios(18.0), watchos(11.0), tvos(18.0));

#ifdef __cplusplus
}
#endif
