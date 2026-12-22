#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>

typedef int64_t CNDetectionID __attribute__((swift_wrapper(struct)));
typedef int64_t CNDetectionGroupID __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CNDetectionType : NSInteger;
typedef enum CNDetectionType CNDetectionType;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) CNDetectionType : NSInteger {
    CNDetectionTypeUnknown = 0,
    CNDetectionTypeHumanFace = 1,
    CNDetectionTypeHumanHead = 2,
    CNDetectionTypeHumanTorso = 3,
    CNDetectionTypeCatBody = 4,
    CNDetectionTypeDogBody = 5,
    CNDetectionTypeCatHead = 9,
    CNDetectionTypeDogHead = 10,
    CNDetectionTypeSportsBall = 11,
    CNDetectionTypeAutoFocus = 100,
    CNDetectionTypeFixedFocus = 101,
    CNDetectionTypeCustom = 102
};

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNDetection : NSObject <NSCopying>
- (nonnull instancetype)initWithTime:(CMTime)time detectionType:(CNDetectionType)detectionType normalizedRect:(CGRect)normalizedRect focusDisparity:(float)focusDisparity;
@property (readonly) CMTime time;
@property (readonly) CNDetectionType detectionType;
@property (readonly) CGRect normalizedRect;
@property (readonly) float focusDisparity;
@property (readonly) CNDetectionID detectionID;
@property (readonly) CNDetectionGroupID detectionGroupID;
+ (BOOL)isValidDetectionID:(CNDetectionID)detectionID;
+ (BOOL)isValidDetectionGroupID:(CNDetectionGroupID)detectionGroupID;
+ (nonnull NSString *)accessibilityLabelForDetectionType:(CNDetectionType)detectionType;
+ (float)disparityInNormalizedRect:(CGRect)normalizedRect sourceDisparity:(nonnull CVPixelBufferRef)sourceDisparity detectionType:(CNDetectionType)detectionType priorDisparity:(float)priorDisparity;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
