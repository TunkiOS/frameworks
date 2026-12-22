#import <Foundation/Foundation.h>

NSString *const UTTagClassFilenameExtension = @"public.filename-extension";
NSString *const UTTagClassMIMEType = @"public.mime-type";

// The system's types. The headers declare them constant, so they are defined here without the headers and
// set once, when the library loads: before any code of a program that links it runs.
@class UTType;
extern id UTTypeForConstant(NSString *identifier) __attribute__((visibility("hidden")));

#define TYPES(X) \
    X(UTType3DContent, "public.3d-content") \
    X(UTTypeAHAP, "com.apple.haptics.ahap") \
    X(UTTypeAIFF, "public.aiff-audio") \
    X(UTTypeARReferenceObject, "com.apple.arobject") \
    X(UTTypeAVI, "public.avi") \
    X(UTTypeAliasFile, "com.apple.alias-file") \
    X(UTTypeAppleArchive, "com.apple.archive") \
    X(UTTypeAppleProtectedMPEG4Audio, "com.apple.protected-mpeg-4-audio") \
    X(UTTypeAppleProtectedMPEG4Video, "com.apple.protected-mpeg-4-video") \
    X(UTTypeAppleScript, "com.apple.applescript.text") \
    X(UTTypeApplication, "com.apple.application") \
    X(UTTypeApplicationBundle, "com.apple.application-bundle") \
    X(UTTypeApplicationExtension, "com.apple.application-and-system-extension") \
    X(UTTypeArchive, "public.archive") \
    X(UTTypeAssemblyLanguageSource, "public.assembly-source") \
    X(UTTypeAudio, "public.audio") \
    X(UTTypeAudiovisualContent, "public.audiovisual-content") \
    X(UTTypeBMP, "com.microsoft.bmp") \
    X(UTTypeBZ2, "public.bzip2-archive") \
    X(UTTypeBinaryPropertyList, "com.apple.binary-property-list") \
    X(UTTypeBookmark, "public.bookmark") \
    X(UTTypeBundle, "com.apple.bundle") \
    X(UTTypeCHeader, "public.c-header") \
    X(UTTypeCPlusPlusHeader, "public.c-plus-plus-header") \
    X(UTTypeCPlusPlusSource, "public.c-plus-plus-source") \
    X(UTTypeCSS, "public.css") \
    X(UTTypeCSource, "public.c-source") \
    X(UTTypeCalendarEvent, "public.calendar-event") \
    X(UTTypeCommaSeparatedText, "public.comma-separated-values-text") \
    X(UTTypeCompositeContent, "public.composite-content") \
    X(UTTypeContact, "public.contact") \
    X(UTTypeContent, "public.content") \
    X(UTTypeDNG, "com.adobe.raw-image") \
    X(UTTypeData, "public.data") \
    X(UTTypeDatabase, "public.database") \
    X(UTTypeDelimitedText, "public.delimited-values-text") \
    X(UTTypeDirectory, "public.directory") \
    X(UTTypeDiskImage, "public.disk-image") \
    X(UTTypeEPUB, "org.idpf.epub-container") \
    X(UTTypeEXE, "com.microsoft.windows-executable") \
    X(UTTypeEXR, "com.ilm.openexr-image") \
    X(UTTypeEmailMessage, "public.email-message") \
    X(UTTypeExecutable, "public.executable") \
    X(UTTypeFileURL, "public.file-url") \
    X(UTTypeFlatRTFD, "com.apple.flat-rtfd") \
    X(UTTypeFolder, "public.folder") \
    X(UTTypeFont, "public.font") \
    X(UTTypeFramework, "com.apple.framework") \
    X(UTTypeGIF, "com.compuserve.gif") \
    X(UTTypeGZIP, "org.gnu.gnu-zip-archive") \
    X(UTTypeGeoJSON, "public.geojson") \
    X(UTTypeHEIC, "public.heic") \
    X(UTTypeHEICS, "public.heics") \
    X(UTTypeHEIF, "public.heif") \
    X(UTTypeHTML, "public.html") \
    X(UTTypeICNS, "com.apple.icns") \
    X(UTTypeICO, "com.microsoft.ico") \
    X(UTTypeImage, "public.image") \
    X(UTTypeInternetLocation, "com.apple.internet-location") \
    X(UTTypeInternetShortcut, "com.microsoft.internet-shortcut") \
    X(UTTypeItem, "public.item") \
    X(UTTypeJPEG, "public.jpeg") \
    X(UTTypeJPEGXL, "public.jpeg-xl") \
    X(UTTypeJSON, "public.json") \
    X(UTTypeJavaScript, "com.netscape.javascript-source") \
    X(UTTypeLinkPresentationMetadata, "com.apple.linkpresentation.metadata") \
    X(UTTypeLivePhoto, "com.apple.live-photo") \
    X(UTTypeLog, "public.log") \
    X(UTTypeM3UPlaylist, "public.m3u-playlist") \
    X(UTTypeMIDI, "public.midi-audio") \
    X(UTTypeMP3, "public.mp3") \
    X(UTTypeMPEG, "public.mpeg") \
    X(UTTypeMPEG2TransportStream, "public.mpeg-2-transport-stream") \
    X(UTTypeMPEG2Video, "public.mpeg-2-video") \
    X(UTTypeMPEG4Audio, "public.mpeg-4-audio") \
    X(UTTypeMPEG4Movie, "public.mpeg-4") \
    X(UTTypeMakefile, "public.make-source") \
    X(UTTypeMarkdown, "net.daringfireball.markdown") \
    X(UTTypeMessage, "public.message") \
    X(UTTypeMountPoint, "com.apple.mount-point") \
    X(UTTypeMovie, "public.movie") \
    X(UTTypeOSAScript, "com.apple.applescript.script") \
    X(UTTypeOSAScriptBundle, "com.apple.applescript.script-bundle") \
    X(UTTypeObjectiveCPlusPlusSource, "public.objective-c-plus-plus-source") \
    X(UTTypeObjectiveCSource, "public.objective-c-source") \
    X(UTTypePDF, "com.adobe.pdf") \
    X(UTTypePHPScript, "public.php-script") \
    X(UTTypePKCS12, "com.rsa.pkcs-12") \
    X(UTTypePNG, "public.png") \
    X(UTTypePackage, "com.apple.package") \
    X(UTTypePerlScript, "public.perl-script") \
    X(UTTypePlainText, "public.plain-text") \
    X(UTTypePlaylist, "public.playlist") \
    X(UTTypePluginBundle, "com.apple.plugin") \
    X(UTTypePresentation, "public.presentation") \
    X(UTTypePropertyList, "com.apple.property-list") \
    X(UTTypePythonScript, "public.python-script") \
    X(UTTypeQuickLookGenerator, "com.apple.quicklook-generator") \
    X(UTTypeQuickTimeMovie, "com.apple.quicktime-movie") \
    X(UTTypeRAWImage, "public.camera-raw-image") \
    X(UTTypeRTF, "public.rtf") \
    X(UTTypeRTFD, "com.apple.rtfd") \
    X(UTTypeRealityFile, "com.apple.reality") \
    X(UTTypeResolvable, "com.apple.resolvable") \
    X(UTTypeRubyScript, "public.ruby-script") \
    X(UTTypeSVG, "public.svg-image") \
    X(UTTypeSceneKitScene, "com.apple.scenekit.scene") \
    X(UTTypeScript, "public.script") \
    X(UTTypeShellScript, "public.shell-script") \
    X(UTTypeSourceCode, "public.source-code") \
    X(UTTypeSpotlightImporter, "com.apple.metadata-importer") \
    X(UTTypeSpreadsheet, "public.spreadsheet") \
    X(UTTypeSwiftSource, "public.swift-source") \
    X(UTTypeSymbolicLink, "public.symlink") \
    X(UTTypeSystemPreferencesPane, "com.apple.systempreference.prefpane") \
    X(UTTypeTIFF, "public.tiff") \
    X(UTTypeTabSeparatedText, "public.tab-separated-values-text") \
    X(UTTypeTarArchive, "public.tar-archive") \
    X(UTTypeText, "public.text") \
    X(UTTypeToDoItem, "public.to-do-item") \
    X(UTTypeURL, "public.url") \
    X(UTTypeURLBookmarkData, "com.apple.bookmark") \
    X(UTTypeUSD, "com.pixar.universal-scene-description") \
    X(UTTypeUSDZ, "com.pixar.universal-scene-description-mobile") \
    X(UTTypeUTF16ExternalPlainText, "public.utf16-external-plain-text") \
    X(UTTypeUTF16PlainText, "public.utf16-plain-text") \
    X(UTTypeUTF8PlainText, "public.utf8-plain-text") \
    X(UTTypeUTF8TabSeparatedText, "public.utf8-tab-separated-values-text") \
    X(UTTypeUnixExecutable, "public.unix-executable") \
    X(UTTypeVCard, "public.vcard") \
    X(UTTypeVideo, "public.video") \
    X(UTTypeVolume, "public.volume") \
    X(UTTypeWAV, "com.microsoft.waveform-audio") \
    X(UTTypeWebArchive, "com.apple.webarchive") \
    X(UTTypeWebP, "org.webmproject.webp") \
    X(UTTypeX509Certificate, "public.x509-certificate") \
    X(UTTypeXML, "public.xml") \
    X(UTTypeXMLPropertyList, "com.apple.xml-property-list") \
    X(UTTypeXPCService, "com.apple.xpc-service") \
    X(UTTypeYAML, "public.yaml") \
    X(UTTypeZIP, "public.zip-archive")

#define DEFINE(name, identifier) UTType *name;
TYPES(DEFINE)

__attribute__((constructor)) static void SetTypes(void) {
    @autoreleasepool {
#define SET(name, identifier) name = UTTypeForConstant(@identifier);
        TYPES(SET)
    }
}
