#import <UIKit/UIKit.h>

// The abstract classes of text input. A text input hands out its own
// subclasses of these; the base classes hold nothing. What a bare instance
// answers was read from the system's classes on Mac Catalyst 27.0 and is
// pinned by TextTests.

@implementation UITextPosition
@end

@implementation UITextRange

// QUIRK: a bare range is not empty and has no start or end; observed on Mac Catalyst 27.0, pinned by TextTests.
- (BOOL)isEmpty { return NO; }
- (UITextPosition *)start { return (UITextPosition *_Nonnull)nil; }
- (UITextPosition *)end { return (UITextPosition *_Nonnull)nil; }

@end

@implementation UITextSelectionRect

// QUIRK: a bare selection rectangle is the null rectangle, left to right, holding neither end, with the identity
// transform; observed on Mac Catalyst 27.0, pinned by TextTests.
- (CGRect)rect { return CGRectNull; }
- (NSWritingDirection)writingDirection { return NSWritingDirectionLeftToRight; }
- (BOOL)containsStart { return NO; }
- (BOOL)containsEnd { return NO; }
- (BOOL)isVertical { return NO; }
- (CGAffineTransform)transform { return CGAffineTransformIdentity; }

@end
