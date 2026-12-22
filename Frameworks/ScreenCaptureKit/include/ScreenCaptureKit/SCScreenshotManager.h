#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
#import <UniformTypeIdentifiers/UTType.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCScreenshotDisplayIntent : NSInteger;
typedef enum SCScreenshotDisplayIntent SCScreenshotDisplayIntent;

enum __attribute__((swift_name("SCScreenshotConfiguration.DisplayIntent"))) SCScreenshotDisplayIntent : NSInteger {
    SCScreenshotDisplayIntentCanonical,
    SCScreenshotDisplayIntentLocal
};
enum __attribute__((enum_extensibility(open))) SCScreenshotDynamicRange : NSInteger;
typedef enum SCScreenshotDynamicRange SCScreenshotDynamicRange;

enum __attribute__((swift_name("SCScreenshotConfiguration.DynamicRange"))) SCScreenshotDynamicRange : NSInteger {
    SCScreenshotDynamicRangeSDR __attribute__((swift_name("sdr"))),
    SCScreenshotDynamicRangeHDR __attribute__((swift_name("hdr"))),
    SCScreenshotDynamicRangeSDRAndHDR __attribute__((swift_name("bothSDRAndHDR")))
};

API_AVAILABLE(macos(26.0), macCatalyst(26.0)) API_UNAVAILABLE(ios, visionos, tvos)
@interface SCScreenshotConfiguration : NSObject
@property (assign, nonatomic) NSInteger width;
@property (assign, nonatomic) NSInteger height;
@property (assign, nonatomic) BOOL showsCursor;
@property (assign, nonatomic) CGRect sourceRect;
@property (assign, nonatomic) CGRect destinationRect;
@property (assign, nonatomic) BOOL ignoreShadows;
@property (assign, nonatomic) BOOL ignoreClipping;
@property (assign, nonatomic) BOOL includeChildWindows;
@property (assign, nonatomic) SCScreenshotDisplayIntent displayIntent;
@property (assign, nonatomic) SCScreenshotDynamicRange dynamicRange;
@property (assign, nonatomic) UTType * _Nonnull contentType;
@property (nonatomic, strong, nullable) NSURL *fileURL;
@property (readonly, class) NSArray<UTType *> * _Nonnull supportedContentTypes;
@end

API_AVAILABLE(macos(26.0), macCatalyst(26.0)) API_UNAVAILABLE(ios, visionos, tvos)
@interface SCScreenshotOutput : NSObject
@property (nonatomic, strong, nullable) __attribute__((NSObject)) CGImageRef sdrImage;
@property (nonatomic, strong, nullable) __attribute__((NSObject)) CGImageRef hdrImage;
@property (assign, nonatomic, nullable) NSURL *fileURL;
@end

API_AVAILABLE(macos(14.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos)
@interface SCScreenshotManager : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (void)captureSampleBufferWithFilter:(nonnull SCContentFilter *)contentFilter configuration:(nonnull SCStreamConfiguration *)config completionHandler:(nullable void (^)(CMSampleBufferRef _Nullable, NSError * _Nullable))completionHandler __attribute__((swift_name("captureSampleBuffer(contentFilter:configuration:completionHandler:)")));
+ (void)captureImageWithFilter:(nonnull SCContentFilter *)contentFilter configuration:(nonnull SCStreamConfiguration *)config completionHandler:(nullable void (^)(CGImageRef _Nullable, NSError * _Nullable))completionHandler __attribute__((swift_name("captureImage(contentFilter:configuration:completionHandler:)")));
+ (void)captureImageInRect:(CGRect)rect completionHandler:(nullable void (^)(CGImageRef _Nullable, NSError * _Nullable))completionHandler __attribute__((swift_name("captureImage(in:completionHandler:)"))) API_AVAILABLE(macos(15.2), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
+ (void)captureScreenshotWithFilter:(nonnull SCContentFilter *)contentFilter configuration:(nonnull SCScreenshotConfiguration *)config completionHandler:(nullable void (^)(SCScreenshotOutput * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("captureScreenshot(contentFilter:configuration:completionHandler:)"))) API_AVAILABLE(macos(26.0), macCatalyst(26.0)) API_UNAVAILABLE(ios, visionos, tvos);
+ (void)captureScreenshotWithRect:(CGRect)rect configuration:(nonnull SCScreenshotConfiguration *)config completionHandler:(nullable void (^)(SCScreenshotOutput * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("captureScreenshot(rect:configuration:completionHandler:)"))) API_AVAILABLE(macos(26.0), macCatalyst(26.0)) API_UNAVAILABLE(ios, visionos, tvos);
@end

#ifdef __cplusplus
}
#endif
