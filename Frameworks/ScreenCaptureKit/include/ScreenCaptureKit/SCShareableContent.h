#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CGWindow.h>
#import <CoreGraphics/CGDirectDisplay.h>

@class SCContentFilter;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCShareableContentStyle : NSInteger;
typedef enum SCShareableContentStyle SCShareableContentStyle;

enum API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) SCShareableContentStyle : NSInteger {
    SCShareableContentStyleNone,
    SCShareableContentStyleWindow API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)),
    SCShareableContentStyleDisplay API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos),
    SCShareableContentStyleApplication API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos)
};

API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos)
@interface SCRunningApplication : NSObject
@property (readonly) NSString * _Nonnull bundleIdentifier;
@property (readonly) NSString * _Nonnull applicationName;
@property (readonly) pid_t processID;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos)
@interface SCWindow : NSObject
@property (readonly) CGWindowID windowID;
@property (readonly) CGRect frame;
@property (readonly, nullable) NSString *title;
@property (readonly) NSInteger windowLayer;
@property (readonly, nullable) SCRunningApplication *owningApplication;
@property (readonly, getter=isOnScreen) BOOL onScreen;
@property (readonly, getter=isActive) BOOL active API_AVAILABLE(macCatalyst(18.2), macos(13.1)) API_UNAVAILABLE(ios, tvos, visionos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos)
@interface SCDisplay : NSObject
@property (readonly) CGDirectDisplayID displayID;
@property (readonly) NSInteger width;
@property (readonly) NSInteger height;
@property (readonly) CGRect frame;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(14.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos)
@interface SCShareableContentInfo : NSObject
@property (readonly, nonatomic) SCShareableContentStyle style;
@property (readonly, nonatomic) float pointPixelScale;
@property (readonly, nonatomic) CGRect contentRect;
@end

API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos)
@interface SCShareableContent : NSObject
+ (void)getShareableContentWithCompletionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(not_swift_private, 1))) __attribute__((swift_async_name("getter:current()")));
+ (void)getCurrentProcessShareableContentWithCompletionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(not_swift_private, 1))) __attribute__((swift_async_name("getter:currentProcess()"))) API_AVAILABLE(macos(14.4), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
+ (void)getShareableContentExcludingDesktopWindows:(BOOL)excludeDesktopWindows onScreenWindowsOnly:(BOOL)onScreenWindowsOnly completionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (void)getShareableContentExcludingDesktopWindows:(BOOL)excludeDesktopWindows onScreenWindowsOnlyBelowWindow:(nonnull SCWindow *)window completionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (void)getShareableContentExcludingDesktopWindows:(BOOL)excludeDesktopWindows onScreenWindowsOnlyAboveWindow:(nonnull SCWindow *)window completionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (nonnull SCShareableContentInfo *)infoForFilter:(nonnull SCContentFilter *)filter API_AVAILABLE(macos(14.0), macCatalyst(18.2));
@property (readonly) NSArray<SCWindow *> * _Nonnull windows;
@property (readonly) NSArray<SCDisplay *> * _Nonnull displays;
@property (readonly) NSArray<SCRunningApplication *> * _Nonnull applications;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
