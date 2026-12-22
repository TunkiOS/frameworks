#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>
#import <QuickLook/QuickLook.h>

// What the functions share.

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

#define HIDDEN __attribute__((visibility("hidden")))

/// The numbers of QuickLook's types.
enum { QLTypeThumbnail = 0x514C0001, QLTypeThumbnailRequest, QLTypePreviewRequest };

/// The longest side of an image in a thumbnail, or 0 if there is no room for one.
extern HIDDEN NSInteger QLLongestSide(NSInteger width, NSInteger height, CGSize room, double scale);
