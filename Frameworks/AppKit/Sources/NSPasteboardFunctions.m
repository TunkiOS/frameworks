#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// QUIRK: the name starts "NXTypedFileContentsPboardType:" and keeps the
// whole file type, an extension or not; an empty type gives nil (macOS
// 27.0.1, calling the function with extensions, file names, identifiers and
// file type codes). Pinned by runPasteboardFunctionTests.
NSPasteboardType _Nullable NSCreateFileContentsPboardType(NSString *fileType) {
    if (fileType.length == 0) return nil;
    return [@"NXTypedFileContentsPboardType:" stringByAppendingString:fileType];
}
#endif
