#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation NSTextFieldCell (NSTextFieldCellFieldEditing)

// QUIRK: a cell without a text color leaves the control text color a cell
// gives, and a cell that draws no background, or has no background color,
// turns the editor's background off. Observed on macOS 27.0.1; pinned by
// ClassAdditionTests.
- (NSText *)setUpFieldEditorAttributes:(NSText *)textObj {
    [super setUpFieldEditorAttributes:textObj];
    NSColor *textColor = self.textColor;
    if (textColor) textObj.textColor = textColor;
    NSColor *background = self.backgroundColor;
    if (self.drawsBackground && background) {
        textObj.drawsBackground = YES;
        textObj.backgroundColor = background;
    } else {
        textObj.drawsBackground = NO;
    }
    return textObj;
}

@end
#endif
