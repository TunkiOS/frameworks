#import <UIKit/UIKit.h>

// Image renderer formats for trait collections, a class factory that Swift
// sees as an initializer and so is written here.

@implementation UIGraphicsImageRendererFormat (UIGraphicsImageRendererFormatTraits)

// QUIRK: a P3 gamut gives the extended range, and a collection with no
// scale the screen's; observed on Mac Catalyst 27.0, pinned by
// runRendererExtrasTests.
+ (instancetype)formatForTraitCollection:(UITraitCollection *)traitCollection {
    UIGraphicsImageRendererFormat *format = [[self alloc] init];
    CGFloat scale = traitCollection.displayScale;
    format.scale = scale > 0 ? scale : UIScreen.mainScreen.scale;
    if (traitCollection.displayGamut == UIDisplayGamutP3) format.preferredRange = UIGraphicsImageRendererFormatRangeExtended;
    return format;
}

@end
