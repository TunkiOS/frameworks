#import <Foundation/Foundation.h>
#import <TargetConditionals.h>
#import <objc/runtime.h>
#import <dlfcn.h>

// Where the system keeps the classes AppKit and UIKit share, which is what this repository's layering
// follows. Two things are recorded, on macOS 27.0 and Mac Catalyst 27.0 with the 27.3 SDK:
// - the image each class comes from in a process that has loaded AppKit (macOS) or UIKit (Mac Catalyst),
//   read with class_getImageName;
// - the library the SDK's stub lists the class under: AppKit.tbd and UIKit.tbd carry the stubs of the private
//   libraries they re-export, and the constraint classes are listed by Foundation.tbd.
// Neither AppKit's nor UIKit's own binary has any of them. A program that names one of the text or
// collection classes is bound to AppKit or UIKit, which re-export the library, and one that names a
// constraint class to Foundation (read from the undefined symbols of a program linked against the SDK).
//
// Run by Scripts/test-uifoundation.sh, with the SDK's path as the argument.

static int failures = 0;
static void check(BOOL isTrue, NSString *what) {
    if (!isTrue) { failures += 1; printf("FAIL: %s\n", what.UTF8String); }
}

/// The classes of each library, as the system has them.
static NSDictionary<NSString *, NSArray<NSString *> *> *sharedClasses(void) {
    return @{
        @"UIFoundation": @[
            @"NSParagraphStyle", @"NSMutableParagraphStyle", @"NSTextTab", @"NSTextList", @"NSTextBlock", @"NSTextTable", @"NSTextTableBlock",
            @"NSShadow", @"NSStringDrawingContext", @"NSAdaptiveImageGlyph", @"NSTextAttachment", @"NSTextAttachmentViewProvider", @"NSDataAsset",
            @"NSTextStorage", @"NSLayoutManager", @"NSTextContainer", @"NSTextContentManager", @"NSTextContentStorage", @"NSTextLayoutManager",
            @"NSTextLayoutFragment", @"NSTextLineFragment", @"NSTextRange", @"NSTextSelection", @"NSTextSelectionNavigation", @"NSTextElement",
            @"NSTextParagraph", @"NSTextListElement", @"NSTextViewportLayoutController", @"NSTextGraphicsContextProvider",
        ],
        @"CollectionViewCore": @[
            @"NSCollectionLayoutAnchor", @"NSCollectionLayoutBoundarySupplementaryItem", @"NSCollectionLayoutDecorationItem", @"NSCollectionLayoutDimension",
            @"NSCollectionLayoutEdgeSpacing", @"NSCollectionLayoutGroup", @"NSCollectionLayoutGroupCustomItem", @"NSCollectionLayoutItem",
            @"NSCollectionLayoutSection", @"NSCollectionLayoutSize", @"NSCollectionLayoutSpacing", @"NSCollectionLayoutSupplementaryItem",
            @"NSDiffableDataSourceSnapshot",
        ],
        @"CoreAutoLayout": @[@"NSLayoutConstraint", @"NSLayoutAnchor", @"NSLayoutXAxisAnchor", @"NSLayoutYAxisAnchor", @"NSLayoutDimension"],
    };
}

/// The classes a stub file lists, by the install name of the library each part of the file describes.
static NSDictionary<NSString *, NSSet<NSString *> *> *stubClasses(NSString *path, NSMutableDictionary<NSString *, NSString *> *reexports) {
    NSString *text = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:NULL];
    NSMutableDictionary *found = [NSMutableDictionary dictionary];
    NSRegularExpression *name = [NSRegularExpression regularExpressionWithPattern:@"install-name:\\s+'?([^'\\n]+)'?" options:0 error:NULL];
    NSRegularExpression *list = [NSRegularExpression regularExpressionWithPattern:@"objc-classes:\\s+\\[([^\\]]*)\\]" options:0 error:NULL];
    NSRegularExpression *libraries = [NSRegularExpression regularExpressionWithPattern:@"reexported-libraries:[^\\[]*\\[[^\\]]*\\][^\\[]*\\[([^\\]]*)\\]" options:0 error:NULL];
    for (NSString *part in [text componentsSeparatedByString:@"--- !tapi-tbd"]) {
        NSTextCheckingResult *match = [name firstMatchInString:part options:0 range:NSMakeRange(0, part.length)];
        if (!match) continue;
        NSString *install = [part substringWithRange:[match rangeAtIndex:1]];
        NSMutableSet *classes = [NSMutableSet set];
        for (NSTextCheckingResult *each in [list matchesInString:part options:0 range:NSMakeRange(0, part.length)]) {
            for (NSString *item in [[part substringWithRange:[each rangeAtIndex:1]] componentsSeparatedByString:@","]) {
                [classes addObject:[item stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@" \n'"]]];
            }
        }
        found[install] = classes;
        NSTextCheckingResult *again = [libraries firstMatchInString:part options:0 range:NSMakeRange(0, part.length)];
        if (again) reexports[install] = [part substringWithRange:[again rangeAtIndex:1]];
    }
    return found;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc < 2) { fprintf(stderr, "usage: %s <SDK>\n", argv[0]); return 2; }
        NSString *sdk = @(argv[1]);
#if TARGET_OS_MACCATALYST
        NSString *framework = @"/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit";
        NSString *stub = [sdk stringByAppendingPathComponent:@"System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit.tbd"];
        // UIKit's binary re-exports UIKitCore, which re-exports the two libraries.
        NSString *reexporter = @"/System/iOSSupport/System/Library/PrivateFrameworks/UIKitCore.framework/Versions/A/UIKitCore";
#else
        NSString *framework = @"/System/Library/Frameworks/AppKit.framework/AppKit";
        NSString *stub = [sdk stringByAppendingPathComponent:@"System/Library/Frameworks/AppKit.framework/AppKit.tbd"];
        NSString *reexporter = @"/System/Library/Frameworks/AppKit.framework/Versions/C/AppKit";
#endif
        check(dlopen(framework.UTF8String, RTLD_NOW) != NULL, [framework stringByAppendingString:@" loads"]);
        NSMutableDictionary *reexports = [NSMutableDictionary dictionary];
        NSDictionary *inKit = stubClasses(stub, reexports);
        NSDictionary *inFoundation = stubClasses([sdk stringByAppendingPathComponent:@"System/Library/Frameworks/Foundation.framework/Foundation.tbd"], [NSMutableDictionary dictionary]);
        NSDictionary<NSString *, NSArray<NSString *> *> *shared = sharedClasses();
        for (NSString *library in shared) {
            NSString *install = [NSString stringWithFormat:@"/System/Library/PrivateFrameworks/%@.framework/Versions/A/%@", library, library];
            for (NSString *name in shared[library]) {
                Class type = objc_getClass(name.UTF8String);
                const char *image = type ? class_getImageName(type) : NULL;
                check(image && [@(image) isEqualToString:install], [NSString stringWithFormat:@"%@ comes from %@, not %s", name, install, image ?: "nowhere"]);
                if ([library isEqualToString:@"CoreAutoLayout"]) {
                    // The stubs name no CoreAutoLayout: programs bind its classes to Foundation.
                    check([inFoundation[@"/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation"] containsObject:name],
                          [NSString stringWithFormat:@"Foundation's stub lists %@", name]);
                    continue;
                }
                check([inKit[install] containsObject:name], [NSString stringWithFormat:@"the stub of %@ lists %@", library, name]);
                for (NSString *other in inKit) {
                    if (![other isEqualToString:install]) check(![inKit[other] containsObject:name], [NSString stringWithFormat:@"%@ is not listed under %@", name, other]);
                }
            }
            if (![library isEqualToString:@"CoreAutoLayout"]) {
                check([reexports[reexporter] containsString:install], [NSString stringWithFormat:@"%@ re-exports %@", reexporter, library]);
            }
        }
        NSOperatingSystemVersion version = NSProcessInfo.processInfo.operatingSystemVersion;
        if (failures == 0) printf("ok (%ld.%ld)\n", (long)version.majorVersion, (long)version.minorVersion);
    }
    return failures == 0 ? 0 : 1;
}
