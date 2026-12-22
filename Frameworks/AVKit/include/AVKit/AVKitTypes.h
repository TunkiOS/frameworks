#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVVideoFrameAnalysisType : NSUInteger;
typedef enum AVVideoFrameAnalysisType AVVideoFrameAnalysisType;

enum API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos) AVVideoFrameAnalysisType : NSUInteger {
    AVVideoFrameAnalysisTypeNone = 0,
    AVVideoFrameAnalysisTypeDefault = 1 << 0,
    AVVideoFrameAnalysisTypeText = 1 << 1,
    AVVideoFrameAnalysisTypeSubject = 1 << 2,
    AVVideoFrameAnalysisTypeVisualSearch = 1 << 3,
    AVVideoFrameAnalysisTypeMachineReadableCode API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(macos, tvos, watchos, macCatalyst) = 1 << 4
};
enum __attribute__((enum_extensibility(open))) AVDisplayDynamicRange : NSInteger;
typedef enum AVDisplayDynamicRange AVDisplayDynamicRange;

enum API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos) AVDisplayDynamicRange : NSInteger {
    AVDisplayDynamicRangeAutomatic = 0,
    AVDisplayDynamicRangeStandard = 1,
    AVDisplayDynamicRangeConstrainedHigh = 2,
    AVDisplayDynamicRangeHigh = 3
};

#ifdef __cplusplus
}
#endif
