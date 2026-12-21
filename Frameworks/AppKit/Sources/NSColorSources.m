#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Swift sees these factories as initializers, which an @implementation in
// Swift cannot provide, so they pass to Swift entries here.
@interface NSColor (NSColorSourcesEntries)
+ (NSColor *)_appKitColorWithPatternImage:(NSImage *)image;
+ (NSColor *)_appKitColorWithCIColor:(CIColor *)color;
+ (nullable NSColor *)_appKitColorNamed:(NSString *)name bundle:(nullable NSBundle *)bundle;
@end

@implementation NSColor (NSColorSources)

+ (nullable NSColor *)colorNamed:(NSColorName)name bundle:(nullable NSBundle *)bundle {
    return [self _appKitColorNamed:name bundle:bundle];
}

+ (nullable NSColor *)colorNamed:(NSColorName)name {
    return [self _appKitColorNamed:name bundle:nil];
}

+ (NSColor *)colorWithPatternImage:(NSImage *)image {
    return [self _appKitColorWithPatternImage:image];
}

+ (NSColor *)colorWithCIColor:(CIColor *)color {
    return [self _appKitColorWithCIColor:color];
}

@end
#endif
