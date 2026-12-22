#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation NSAppleScript (NSExtensions)

// QUIRK: the compiled source comes back as one run in Geneva 12, with no
// colors (macOS 27.0.1, a one-line script, checked by hand: compiling loads
// the system's AppKit into a test). DeprecatedServicesTests pins the
// uncompiled case.
- (nullable NSAttributedString *)richTextSource {
    NSString *source = self.source;
    if (!self.isCompiled || source == nil) return nil;
    NSFont *font = [NSFont fontWithName:@"Geneva" size:12] ?: [NSFont userFontOfSize:12];
    return [[NSAttributedString alloc] initWithString:source attributes:@{NSFontAttributeName: font}];
}

@end
#endif
