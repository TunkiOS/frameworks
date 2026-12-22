#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMSampleBuffer.h>
#import <CoreMedia/CMFormatDescription.h>
#import <CoreFoundation/CoreFoundation.h>
#import <VideoToolbox/VideoToolbox.h>
#import <CoreVideo/CVPixelBuffer.h>

@protocol MERAWProcessor;
@class MERAWProcessorPixelBufferManager;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol MERAWProcessorExtension <NSObject>
- (nonnull instancetype)init;
- (id<MERAWProcessor> _Nullable)processorWithFormatDescription:(nonnull CMVideoFormatDescriptionRef)formatDescription extensionPixelBufferManager:(nonnull MERAWProcessorPixelBufferManager *)extensionPixelBufferManager error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("makeProcessor(formatDescription:pixelBufferManager:)")));
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MERAWProcessorPixelBufferManager : NSObject
@property (readwrite, copy, nonatomic) NSDictionary<NSString *,id> *pixelBufferAttributes __attribute__((swift_private));
- (CVPixelBufferRef _Nullable)createPixelBufferAndReturnError:(NSError * _Nullable * _Nullable)error __attribute__((cf_returns_retained)) __attribute__((swift_name("makePixelBuffer()")));
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MERAWProcessingParameter : NSObject
@property (readonly) NSString * _Nonnull name;
@property (readonly) NSString * _Nonnull key;
@property (readonly) NSString * _Nonnull longDescription;
@property (readwrite) BOOL enabled;
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) __attribute__((swift_name("MERAWProcessingParameter.ListElement")))
@interface MERAWProcessingListElementParameter : MERAWProcessingParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name description:(nonnull NSString *)description elementID:(NSInteger)elementID;
@property (readonly) NSInteger listElementID;
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) __attribute__((swift_name("MERAWProcessingParameter.Boolean")))
@interface MERAWProcessingBooleanParameter : MERAWProcessingParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(BOOL)initialValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(BOOL)initialValue neutralValue:(BOOL)neutralValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(BOOL)initialValue cameraValue:(BOOL)cameraValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(BOOL)initialValue neutralValue:(BOOL)neutralValue cameraValue:(BOOL)cameraValue __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly) BOOL initialValue;
@property (readwrite) BOOL currentValue;
- (BOOL)hasNeutralValue:(BOOL * _Nullable)outNeutralValue __attribute__((swift_private));
- (BOOL)hasCameraValue:(BOOL * _Nullable)outCameraValue __attribute__((swift_private));
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) __attribute__((swift_name("MERAWProcessingParameter.Integer")))
@interface MERAWProcessingIntegerParameter : MERAWProcessingParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(NSInteger)initialValue maximum:(NSInteger)maximum minimum:(NSInteger)minimum __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(NSInteger)initialValue maximum:(NSInteger)maximum minimum:(NSInteger)minimum neutralValue:(NSInteger)neutralValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(NSInteger)initialValue maximum:(NSInteger)maximum minimum:(NSInteger)minimum cameraValue:(NSInteger)cameraValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(NSInteger)initialValue maximum:(NSInteger)maximum minimum:(NSInteger)minimum neutralValue:(NSInteger)neutralValue cameraValue:(NSInteger)cameraValue __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly) NSInteger maximumValue;
@property (readonly) NSInteger minimumValue;
@property (readonly) NSInteger initialValue;
@property (readwrite) NSInteger currentValue;
- (BOOL)hasNeutralValue:(NSInteger * _Nullable)outNeutralValue __attribute__((swift_private));
- (BOOL)hasCameraValue:(NSInteger * _Nullable)outCameraValue __attribute__((swift_private));
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) __attribute__((swift_name("MERAWProcessingParameter.FloatingPoint")))
@interface MERAWProcessingFloatParameter : MERAWProcessingParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(float)initialValue maximum:(float)maximum minimum:(float)minimum __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(float)initialValue maximum:(float)maximum minimum:(float)minimum neutralValue:(float)neutralValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(float)initialValue maximum:(float)maximum minimum:(float)minimum cameraValue:(float)cameraValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(float)initialValue maximum:(float)maximum minimum:(float)minimum neutralValue:(float)neutralValue cameraValue:(float)cameraValue __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly) float maximumValue;
@property (readonly) float minimumValue;
@property (readonly) float initialValue;
@property (readwrite) float currentValue;
- (BOOL)hasNeutralValue:(float * _Nullable)outNeutralValue __attribute__((swift_private));
- (BOOL)hasCameraValue:(float * _Nullable)outCameraValue __attribute__((swift_private));
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) __attribute__((swift_name("MERAWProcessingParameter.List")))
@interface MERAWProcessingListParameter : MERAWProcessingParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description list:(nonnull NSArray<MERAWProcessingListElementParameter *> *)listElements initialValue:(NSInteger)initialValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description list:(nonnull NSArray<MERAWProcessingListElementParameter *> *)listElements initialValue:(NSInteger)initialValue neutralValue:(NSInteger)neutralValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description list:(nonnull NSArray<MERAWProcessingListElementParameter *> *)listElements initialValue:(NSInteger)initialValue cameraValue:(NSInteger)cameraValue __attribute__((swift_private));
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description list:(nonnull NSArray<MERAWProcessingListElementParameter *> *)listElements initialValue:(NSInteger)initialValue neutralValue:(NSInteger)neutralValue cameraValue:(NSInteger)cameraValue __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly) NSArray<MERAWProcessingListElementParameter *> * _Nonnull listElements;
@property (readonly) NSInteger initialValue;
@property (readwrite) NSInteger currentValue;
- (BOOL)hasNeutralValue:(NSInteger * _Nullable)outNeutralValue __attribute__((swift_private));
- (BOOL)hasCameraValue:(NSInteger * _Nullable)outCameraValue __attribute__((swift_private));
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) __attribute__((swift_name("MERAWProcessingParameter.SubGroup")))
@interface MERAWProcessingSubGroupParameter : MERAWProcessingParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name description:(nonnull NSString *)description parameters:(nonnull NSArray<MERAWProcessingParameter *> *)parameters;
@property (readonly) NSArray<MERAWProcessingParameter *> * _Nonnull subGroupParameters;
@end

extern const NSNotificationName MERAWProcessorValuesDidChangeNotification API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) __attribute__((swift_private));
extern const NSNotificationName MERAWProcessorReadyForMoreMediaDataDidChangeNotification API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) __attribute__((swift_private));

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol MERAWProcessor <NSObject>
@optional
@property (nonatomic) uint64_t metalDeviceRegistryID;
@property (readonly) NSDictionary<NSString *,id> * _Nonnull outputColorAttachments;
@property (readonly) NSData *metadataForSidecarFile API_AVAILABLE(macos(26.0));
@required
@property (readonly) NSArray<MERAWProcessingParameter *> * _Nonnull processingParameters;
@property (readonly, getter=isReadyForMoreMediaData, nonatomic) BOOL readyForMoreMediaData;
- (void)processFrameFromImageBuffer:(nonnull CVPixelBufferRef)inputFrame completionHandler:(nonnull void (^)(CVPixelBufferRef _Nullable, NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
