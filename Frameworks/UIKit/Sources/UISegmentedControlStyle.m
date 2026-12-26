// A segmented control's style of before iOS 7, written in Objective-C because Swift has no such member to implement.

#import <UIKit/UIKit.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

@implementation UISegmentedControl (UISegmentedControlStyle)

// QUIRK: the style reads as 5, which no constant names, whatever was set; observed through key-value coding on Mac Catalyst
// 27.0, pinned by runSegmentImageTests in Tests/SegmentedAppearanceTests.swift.
- (UISegmentedControlStyle)segmentedControlStyle { return (UISegmentedControlStyle)5; }
- (void)setSegmentedControlStyle:(UISegmentedControlStyle)segmentedControlStyle {}

@end

#pragma clang diagnostic pop
