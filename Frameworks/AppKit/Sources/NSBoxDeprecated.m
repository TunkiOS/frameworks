#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The box's member from before Mac OS X 10.8, which Swift does not import.

@implementation NSBox (NSBoxDeprecated)

// QUIRK: only the first ampersand goes, so a doubled one leaves one behind (observed on macOS
// 27.0.1); pinned by ApplicationPlaceholderTests.
- (void)setTitleWithMnemonic:(NSString *)stringWithAmpersand {
    NSString *string = stringWithAmpersand ?: @"";
    NSRange mark = [string rangeOfString:@"&"];
    self.title = mark.location == NSNotFound ? string : [string stringByReplacingCharactersInRange:mark withString:@""];
}

@end
#endif
