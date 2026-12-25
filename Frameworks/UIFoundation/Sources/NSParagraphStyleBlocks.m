#import <UIFoundation/NSParagraphStyle.h>

// The lists and blocks of a paragraph style. Their arrays pass through here untouched, so that an array AppKit
// or UIKit made of its own lists is the one it reads back.

@implementation NSParagraphStyle (UIFoundationBlocks)
- (NSArray *)textLists { return [self _compatTextLists]; }
- (NSArray *)textBlocks { return [self _compatTextBlocks]; }
@end

@implementation NSMutableParagraphStyle (UIFoundationBlocks)
- (void)setTextLists:(NSArray *)textLists { [self _compatSetTextLists:[textLists copy]]; }
- (void)setTextBlocks:(NSArray *)textBlocks { [self _compatSetTextBlocks:[textBlocks copy]]; }
@end
