#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

@implementation NSBundle (NSBundleHelpExtension)

// Help.plist among the resources maps each key to plain text, or to the data
// of an RTFD or RTF document.
- (nullable NSAttributedString *)contextHelpForKey:(NSHelpManagerContextHelpKey)key {
    NSString *path = [self pathForResource:@"Help" ofType:@"plist"];
    NSDictionary *entries = path != nil ? [NSDictionary dictionaryWithContentsOfFile:path] : nil;
    id entry = entries[key];
    if ([entry isKindOfClass:[NSString class]]) return [[NSAttributedString alloc] initWithString:entry];
    if (![entry isKindOfClass:[NSData class]]) return nil;
    return [[NSAttributedString alloc] initWithRTFD:entry documentAttributes:NULL] ?: [[NSAttributedString alloc] initWithRTF:entry documentAttributes:NULL];
}

@end

NS_ASSUME_NONNULL_END
#endif
