#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTFrameProcessorConfiguration.h>
#include <VideoToolbox/VTFrameProcessorParameters.h>
#include <VideoToolbox/VTFrameProcessorFrame.h>
#include <VideoToolbox/VTFrameProcessorErrors.h>
#include <VideoToolbox/VTFrameProcessor_MotionBlur.h>
#include <VideoToolbox/VTFrameProcessor_FrameRateConversion.h>
#include <VideoToolbox/VTFrameProcessor_OpticalFlow.h>
#include <VideoToolbox/VTFrameProcessor_TemporalNoiseFilter.h>
#include <Metal/Metal.h>

#ifdef __OBJC__
#if !TARGET_OS_SIMULATOR
#endif
NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// Runs a video effect, such as frame rate conversion or motion blur, on frames.
API_AVAILABLE(macos(15.4), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface VTFrameProcessor : NSObject

/// Makes a processor with no session.
- (instancetype)init;
/// Starts a session for the effect the configuration describes.
- (BOOL)startSessionWithConfiguration:(id<VTFrameProcessorConfiguration>)configuration error:(NSError *_Nullable *_Nullable)error NS_SWIFT_NAME(startSession(configuration:));
/// Processes one set of parameters, and returns when the result is ready.
- (BOOL)processWithParameters:(id<VTFrameProcessorParameters>)parameters error:(NSError *_Nullable *_Nullable)error NS_SWIFT_UNAVAILABLE("use the async version processWithParameters:completionHandler instead");
/// Processes one set of parameters, and calls the handler with them and any error when done.
- (void)processWithParameters:(id<VTFrameProcessorParameters>)parameters completionHandler:(void (^)(id<VTFrameProcessorParameters>, NSError *_Nullable))completionHandler NS_SWIFT_NAME(process(parameters:completionHandler:));
/// Processes one set of parameters, and calls the handler as each frame is ready.
/// It gets the parameters, the frame's time, whether it is the last frame, and any error.
- (void)processWithParameters:(id<VTFrameProcessorParameters>)parameters frameOutputHandler:(void (^)(id<VTFrameProcessorParameters>, CMTime, BOOL, NSError *_Nullable))frameOutputHandler NS_REFINED_FOR_SWIFT;
/// Adds the processing to a Metal command buffer, to run with its other work.
- (void)processWithCommandBuffer:(id <MTLCommandBuffer>)commandBuffer parameters:(id<VTFrameProcessorParameters>)parameters;
/// Ends the session, once its work is done.
- (void)endSession;
@end
NS_HEADER_AUDIT_END(nullability, sendability)
#endif
