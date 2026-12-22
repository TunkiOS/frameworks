#pragma once
#include <os/availability.h>
#import <CoreVideo/CVPixelBuffer.h>
#import <VideoToolbox/VTDecompressionSession.h>
#import <SensitiveContentAnalysis/SCSensitivityAnalysis.h>

@class AVCaptureDeviceInput;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCVideoStreamAnalyzerStreamDirection : NSInteger;
typedef enum SCVideoStreamAnalyzerStreamDirection SCVideoStreamAnalyzerStreamDirection;

enum __attribute__((swift_name("SCVideoStreamAnalyzer.StreamDirection"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos) SCVideoStreamAnalyzerStreamDirection : NSInteger {
    SCVideoStreamAnalyzerStreamDirectionOutgoing = 1,
    SCVideoStreamAnalyzerStreamDirectionIncoming = 2
};
typedef void (^SCVideoStreamAnalysisChangeHandler)(SCSensitivityAnalysis * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos) __attribute__((swift_attr("@MainActor"))) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos)
@interface SCVideoStreamAnalyzer : NSObject
@property (readonly, nullable) SCSensitivityAnalysis *analysis;
@property (readwrite, copy, nullable) SCVideoStreamAnalysisChangeHandler analysisChangedHandler __attribute__((swift_private));
- (nullable instancetype)initWithParticipantUUID:(nonnull NSString *)participantUUID streamDirection:(SCVideoStreamAnalyzerStreamDirection)streamDirection error:(NSError * _Nullable * _Nullable)error;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)new __attribute__((unavailable));
- (void)analyzePixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer;
@end

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, visionos)
@interface SCVideoStreamAnalyzer(SessionManagement)
- (BOOL)beginAnalysisOfDecompressionSession:(nonnull VTDecompressionSessionRef)decompressionSession error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("beginAnalysis(of:)")));
- (BOOL)beginAnalysisOfCaptureDeviceInput:(nonnull AVCaptureDeviceInput *)captureDeviceInput error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("beginAnalysis(of:)")));
- (void)endAnalysis;
- (void)continueStream;
@end

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, visionos)
@interface SCSensitivityAnalysis(VideoStreamAnalysis)
@property (readonly) BOOL shouldInterruptVideo;
@property (readonly) BOOL shouldIndicateSensitivity;
@property (readonly) BOOL shouldMuteAudio;
@end

#ifdef __cplusplus
}
#endif
