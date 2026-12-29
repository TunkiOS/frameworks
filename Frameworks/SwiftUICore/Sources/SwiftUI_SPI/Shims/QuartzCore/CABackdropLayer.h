//  CABackdropLayer.h
//  SwiftUI_SPI

#ifndef CABackdropLayer_h
#define CABackdropLayer_h

#if __has_include(<QuartzCore/CALayer.h>)

#import <Foundation/Foundation.h>
#import <QuartzCore/CALayer.h>
#import <TargetConditionals.h>

#if __has_include(<QuartzCore/CABackdropLayer.h>)
// A QuartzCore whose own headers declare the class gives it.
#import <QuartzCore/CABackdropLayer.h>
#else
@interface CABackdropLayer : CALayer

@property (nonatomic) CGFloat scale;
@property (nonatomic) BOOL allowsInPlaceFiltering;
@property (nonatomic, copy, nullable) NSString *groupName;
#if TARGET_OS_VISION
@property (nonatomic) BOOL captureOnly;
#endif

@end
#endif

#endif /* __has_include(<QuartzCore/CALayer.h>) */

#endif /* CABackdropLayer_h */
