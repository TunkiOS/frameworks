// Swift can't implement -init for a class whose superclass has it as a convenience.
#import <MobileTimerUI/MTUITableViewCells.h>

@implementation MTUIBaseTableViewCell (WithoutStyle)

// QUIRK: without a style, a row has a second label below the first, and this identifier. Observed on macOS 27.0; pinned by testTableCells in
// Tests/main.swift.
- (instancetype)init {
    return [self initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"kMTUIBaseTableViewCellIdentifier"];
}

@end
