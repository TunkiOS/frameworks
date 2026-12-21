// The title and image sliders were declared with but never showed. The
// getters answer nothing and the setters keep nothing.
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation NSSliderCell (NSSliderCellDeprecated)
- (void)setTitleCell:(NSCell *)cell {}
- (id)titleCell { return nil; }
- (void)setTitleColor:(NSColor *)newColor {}
- (NSColor *)titleColor { return nil; }
- (void)setTitleFont:(NSFont *)fontObj {}
- (NSFont *)titleFont { return nil; }
// QUIRK: the title reads as an empty string, not nil; observed on macOS
// 27.0.1, pinned by ControlFillTests.
- (NSString *)title { return @""; }
- (void)setTitle:(NSString *)string {}
- (void)setImage:(NSImage *)backgroundImage {}
- (NSImage *)image { return nil; }
@end

@implementation NSSlider (NSSliderDeprecated)
- (void)setTitleCell:(NSCell *)cell {}
- (id)titleCell { return nil; }
- (void)setTitleColor:(NSColor *)newColor {}
- (NSColor *)titleColor { return nil; }
- (void)setTitleFont:(NSFont *)fontObj {}
- (NSFont *)titleFont { return nil; }
- (NSString *)title { return @""; }
- (void)setTitle:(NSString *)string {}
- (void)setImage:(NSImage *)backgroundImage {}
- (NSImage *)image { return nil; }
@end

#endif
