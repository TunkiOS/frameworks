#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The window's members from before Mac OS X 10.7, which Swift does not import,
// defined over the newer conversions, and its answer to services requests.

@implementation NSWindow (NSWindowDeprecated)

- (NSPoint)convertBaseToScreen:(NSPoint)point { return [self convertPointToScreen:point]; }

- (NSPoint)convertScreenToBase:(NSPoint)point { return [self convertPointFromScreen:point]; }

- (CGFloat)userSpaceScaleFactor { return 1; }

+ (void)menuChanged:(NSMenu *)menu {}

- (NSInteger)gState { return 0; }

- (BOOL)canStoreColor { return YES; }

// There are no Carbon windows, so there is nothing to wrap.
- (NSWindow *)initWithWindowRef:(void *)windowRef { return nil; }

@end

@implementation NSWindow (NSWindowServices)

// The delegate answers for the window when it can, as the window has no services of its own.
- (id)validRequestorForSendType:(NSPasteboardType)sendType returnType:(NSPasteboardType)returnType {
    id delegate = self.delegate;
    if ([delegate respondsToSelector:_cmd]) return [delegate validRequestorForSendType:sendType returnType:returnType];
    return nil;
}

@end
#endif
