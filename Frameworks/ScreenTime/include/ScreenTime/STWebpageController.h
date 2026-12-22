#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ScreenTime/STWebHistory.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0))
@interface STWebpageController : NSViewController
@property (nonatomic) BOOL suppressUsageRecording;
@property (copy, nonatomic, nullable) NSURL *URL;
@property (nonatomic) BOOL URLIsPlayingVideo __attribute__((swift_name("urlIsPlayingVideo")));
@property (nonatomic) BOOL URLIsPictureInPicture __attribute__((swift_name("urlIsPictureInPicture")));
@property (readonly) BOOL URLIsBlocked __attribute__((swift_name("urlIsBlocked")));
@property (copy, nonatomic, nullable) STWebHistoryProfileIdentifier profileIdentifier API_AVAILABLE(ios(18.4), macos(15.4));
- (BOOL)setBundleIdentifier:(nonnull NSString *)bundleIdentifier error:(NSError * _Nullable * _Nullable)error;
- (nonnull instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
