// The constants PencilKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <PencilKit/PencilKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const CFStringRef _Nonnull PKAppleDrawingTypeIdentifier = CFSTR("com.apple.drawing");
const PKInkType PKInkTypeCrayon = @"com.apple.ink.crayon";
const PKInkType PKInkTypeFountainPen = @"com.apple.ink.fountainpen";
const PKInkType PKInkTypeMarker = @"com.apple.ink.marker";
const PKInkType PKInkTypeMonoline = @"com.apple.ink.monoline";
const PKInkType PKInkTypePen = @"com.apple.ink.pen";
const PKInkType PKInkTypePencil = @"com.apple.ink.pencil";
const PKInkType PKInkTypeReed = @"com.apple.ink.reedcalligraphy";
const PKInkType PKInkTypeWatercolor = @"com.apple.ink.watercolor";
