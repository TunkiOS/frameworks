#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreImage/CoreImage.h>
#import <ImageKit/ImageKitBase.h>
#import <ImageKit/IKFilterUIView.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *IKUISizeFlavor;
extern NSString *IKUISizeMini;
extern NSString *IKUISizeSmall;
extern NSString *IKUISizeRegular;
extern NSString *IKUImaxSize;
extern NSString *IKUIFlavorAllowFallback;

@interface CIFilter(IKFilterUIAddition)
- (IKFilterUIView *)viewForUIConfiguration:(NSDictionary *)inUIConfiguration excludedKeys:(NSArray *)inKeys;
@end

@protocol IKFilterCustomUIProvider
- (IKFilterUIView *)provideViewForUIConfiguration:(NSDictionary *)inUIConfiguration excludedKeys:(NSArray *)inKeys;
@end

#ifdef __cplusplus
}
#endif
