#import <UIFoundation/UIFoundation.h>

// Swift cannot define exported data, so the constant is Objective-C's. Its
// value is the system's, read from the constant AppKit and UIKit export.
NSAttributedStringKey const NSAdaptiveImageGlyphAttributeName = @"CTAdaptiveImageProvider";
