#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#import <ImageKit/ImageKitBase.h>

@interface IKFilterUIView : NSView {
@private
    void *_priv[8];
}
+ (id)viewWithFrame:(NSRect)frameRect filter:(CIFilter *)inFilter;
- (id)initWithFrame:(NSRect)frameRect filter:(CIFilter *)inFilter;
- (CIFilter *)filter;
- (NSObjectController *)objectController;
@end
