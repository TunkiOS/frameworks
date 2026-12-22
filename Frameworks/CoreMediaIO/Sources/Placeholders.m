// Placeholder bodies for what CoreMediaIO declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreMediaIO/CoreMediaIO.h>
#import <CoreMediaIO/CMIOExtension.h>
#import <CoreMediaIO/CMIOExtensionDevice.h>
#import <CoreMediaIO/CMIOExtensionProperties.h>
#import <CoreMediaIO/CMIOExtensionProvider.h>
#import <CoreMediaIO/CMIOExtensionStream.h>
#import <CoreMediaIO/CMIOHardware.h>
#import <CoreMediaIO/CMIOHardwareControl.h>
#import <CoreMediaIO/CMIOHardwareDevice.h>
#import <CoreMediaIO/CMIOHardwareObject.h>
#import <CoreMediaIO/CMIOHardwarePlugIn.h>
#import <CoreMediaIO/CMIOHardwareStream.h>
#import <CoreMediaIO/CMIOHardwareSystem.h>
#import <CoreMediaIO/CMIOSampleBuffer.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreMediaIO: %s is not implemented\n", name);
    abort();
}

OSStatus CMIODeviceProcessAVCCommand(CMIODeviceID deviceID, CMIODeviceAVCCommand *ioAVCCommand) { Stop(__func__); }
OSStatus CMIODeviceProcessRS422Command(CMIODeviceID deviceID, CMIODeviceRS422Command *ioRS422Command) { Stop(__func__); }
OSStatus CMIODeviceStartStream(CMIODeviceID deviceID, CMIOStreamID streamID) { Stop(__func__); }
OSStatus CMIODeviceStopStream(CMIODeviceID deviceID, CMIOStreamID streamID) { Stop(__func__); }
OSStatus CMIOObjectAddPropertyListener(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, CMIOObjectPropertyListenerProc listener, void *clientData) { Stop(__func__); }
OSStatus CMIOObjectAddPropertyListenerBlock(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, dispatch_queue_t dispatchQueue, CMIOObjectPropertyListenerBlock listener) { Stop(__func__); }
OSStatus CMIOObjectCreate(CMIOHardwarePlugInRef owningPlugIn, CMIOObjectID owningObjectID, CMIOClassID classID, CMIOObjectID *objectID) { Stop(__func__); }
OSStatus CMIOObjectGetPropertyData(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, UInt32 qualifierDataSize, const void *qualifierData, UInt32 dataSize, UInt32 *dataUsed, void *data) { Stop(__func__); }
OSStatus CMIOObjectGetPropertyDataSize(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, UInt32 qualifierDataSize, const void *qualifierData, UInt32 *dataSize) { Stop(__func__); }
Boolean CMIOObjectHasProperty(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address) { Stop(__func__); }
OSStatus CMIOObjectIsPropertySettable(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, Boolean *isSettable) { Stop(__func__); }
OSStatus CMIOObjectPropertiesChanged(CMIOHardwarePlugInRef owningPlugIn, CMIOObjectID objectID, UInt32 numberAddresses, const CMIOObjectPropertyAddress addresses[]) { Stop(__func__); }
OSStatus CMIOObjectRemovePropertyListener(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, CMIOObjectPropertyListenerProc listener, void *clientData) { Stop(__func__); }
OSStatus CMIOObjectRemovePropertyListenerBlock(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, dispatch_queue_t dispatchQueue, CMIOObjectPropertyListenerBlock listener) { Stop(__func__); }
OSStatus CMIOObjectSetPropertyData(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, UInt32 qualifierDataSize, const void *qualifierData, UInt32 dataSize, const void *data) { Stop(__func__); }
void CMIOObjectShow(CMIOObjectID objectID) { Stop(__func__); }
OSStatus CMIOObjectsPublishedAndDied(CMIOHardwarePlugInRef owningPlugIn, CMIOObjectID owningObjectID, UInt32 numberPublishedCMIOObjects, const CMIOObjectID publishedCMIOObjects[], UInt32 numberDeadCMIOObjects, const CMIOObjectID deadCMIOObjects[]) { Stop(__func__); }
OSStatus CMIOSampleBufferCopyNonRequiredAttachments(CMSampleBufferRef sourceSBuf, CMSampleBufferRef destSBuf, CMAttachmentMode attachmentMode) { Stop(__func__); }
OSStatus CMIOSampleBufferCopySampleAttachments(CMSampleBufferRef sourceSBuf, CMSampleBufferRef destSBuf) { Stop(__func__); }
OSStatus CMIOSampleBufferCreate(CFAllocatorRef allocator, CMBlockBufferRef dataBuffer, CMFormatDescriptionRef formatDescription, UInt32 numSamples, UInt32 numSampleTimingEntries, const CMSampleTimingInfo *sampleTimingArray, UInt32 numSampleSizeEntries, const size_t *sampleSizeArray, UInt64 sequenceNumber, UInt32 discontinuityFlags, CMSampleBufferRef *sBufOut) { Stop(__func__); }
OSStatus CMIOSampleBufferCreateForImageBuffer(CFAllocatorRef allocator, CVImageBufferRef imageBuffer, CMVideoFormatDescriptionRef formatDescription, const CMSampleTimingInfo *sampleTiming, UInt64 sequenceNumber, UInt32 discontinuityFlags, CMSampleBufferRef *sBufOut) { Stop(__func__); }
OSStatus CMIOSampleBufferCreateNoDataMarker(CFAllocatorRef allocator, UInt32 noDataEvent, CMFormatDescriptionRef formatDescription, UInt64 sequenceNumber, UInt32 discontinuityFlags, CMSampleBufferRef *sBufOut) { Stop(__func__); }
UInt32 CMIOSampleBufferGetDiscontinuityFlags(CMSampleBufferRef sbuf) { Stop(__func__); }
UInt64 CMIOSampleBufferGetSequenceNumber(CMSampleBufferRef sbuf) { Stop(__func__); }
void CMIOSampleBufferSetDiscontinuityFlags(CFAllocatorRef allocator, CMSampleBufferRef sbuf, UInt32 discontinuityFlags) { Stop(__func__); }
void CMIOSampleBufferSetSequenceNumber(CFAllocatorRef allocator, CMSampleBufferRef sbuf, UInt64 sequenceNumber) { Stop(__func__); }
CMTime CMIOStreamClockConvertHostTimeToDeviceTime(UInt64 hostTime, CFTypeRef clock) { Stop(__func__); }
OSStatus CMIOStreamClockCreate(CFAllocatorRef allocator, CFStringRef clockName, const void *sourceIdentifier, CMTime getTimeCallMinimumInterval, UInt32 numberOfEventsForRateSmoothing, UInt32 numberOfAveragesForRateSmoothing, CFTypeRef *clock) { Stop(__func__); }
OSStatus CMIOStreamClockInvalidate(CFTypeRef clock) { Stop(__func__); }
OSStatus CMIOStreamClockPostTimingEvent(CMTime eventTime, UInt64 hostTime, Boolean resynchronize, CFTypeRef clock) { Stop(__func__); }
OSStatus CMIOStreamCopyBufferQueue(CMIOStreamID streamID, CMIODeviceStreamQueueAlteredProc queueAlteredProc, void *queueAlteredRefCon, CMSimpleQueueRef *queue) { Stop(__func__); }
OSStatus CMIOStreamDeckCueTo(CMIOStreamID streamID, UInt64 frameNumber, Boolean playOnCue) { Stop(__func__); }
OSStatus CMIOStreamDeckJog(CMIOStreamID streamID, SInt32 speed) { Stop(__func__); }
OSStatus CMIOStreamDeckPlay(CMIOStreamID streamID) { Stop(__func__); }
OSStatus CMIOStreamDeckStop(CMIOStreamID streamID) { Stop(__func__); }

@implementation CMIOExtensionClient
- (NSUUID *)clientID { Stop(__func__); }
- (NSString *)signingID { Stop(__func__); }
- (pid_t)pid { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CMIOExtensionDevice
+ (nonnull instancetype)deviceWithLocalizedName:(nonnull NSString *)localizedName deviceID:(nonnull NSUUID *)deviceID legacyDeviceID:(nullable NSString *)legacyDeviceID source:(nonnull id<CMIOExtensionDeviceSource>)source { Stop(__func__); }
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName deviceID:(nonnull NSUUID *)deviceID legacyDeviceID:(nullable NSString *)legacyDeviceID source:(nonnull id<CMIOExtensionDeviceSource>)source { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSUUID *)deviceID { Stop(__func__); }
- (NSString *)legacyDeviceID { Stop(__func__); }
- (id<CMIOExtensionDeviceSource>)source { Stop(__func__); }
- (NSArray<CMIOExtensionStream *> *)streams { Stop(__func__); }
- (BOOL)addStream:(nonnull CMIOExtensionStream *)stream error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)removeStream:(nonnull CMIOExtensionStream *)stream error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)notifyPropertiesChanged:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertyStates { Stop(__func__); }
@end

@implementation CMIOExtensionDeviceProperties
+ (nonnull instancetype)devicePropertiesWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary { Stop(__func__); }
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary { Stop(__func__); }
- (NSString *)model { Stop(__func__); }
- (void)setModel:(NSString *)value { Stop(__func__); }
- (NSNumber *)suspended { Stop(__func__); }
- (void)setSuspended:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)transportType { Stop(__func__); }
- (void)setTransportType:(NSNumber *)value { Stop(__func__); }
- (NSString *)linkedCoreAudioDeviceUID { Stop(__func__); }
- (void)setLinkedCoreAudioDeviceUID:(NSString *)value { Stop(__func__); }
- (void)setPropertyState:(nullable CMIOExtensionPropertyState *)propertyState forProperty:(nonnull CMIOExtensionProperty)property { Stop(__func__); }
- (NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary { Stop(__func__); }
- (void)setPropertiesDictionary:(NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)value { Stop(__func__); }
@end

@implementation CMIOExtensionPropertyAttributes
+ (nonnull instancetype)propertyAttributesWithMinValue:(nullable id)minValue maxValue:(nullable id)maxValue validValues:(nullable NSArray<id> *)validValues readOnly:(BOOL)readOnly { Stop(__func__); }
- (nonnull instancetype)initWithMinValue:(nullable id)minValue maxValue:(nullable id)maxValue validValues:(nullable NSArray<id> *)validValues readOnly:(BOOL)readOnly { Stop(__func__); }
+ (CMIOExtensionPropertyAttributes *)readOnlyPropertyAttribute { Stop(__func__); }
- (id)minValue { Stop(__func__); }
- (id)maxValue { Stop(__func__); }
- (NSArray<id> *)validValues { Stop(__func__); }
- (BOOL)isReadOnly { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CMIOExtensionPropertyState
+ (nonnull instancetype)propertyStateWithValue:(nullable id)value { Stop(__func__); }
+ (nonnull instancetype)propertyStateWithValue:(nullable id)value attributes:(nullable CMIOExtensionPropertyAttributes<id> *)attributes { Stop(__func__); }
- (nonnull instancetype)initWithValue:(nullable id)value { Stop(__func__); }
- (nonnull instancetype)initWithValue:(nullable id)value attributes:(nullable CMIOExtensionPropertyAttributes<id> *)attributes { Stop(__func__); }
- (id)value { Stop(__func__); }
- (CMIOExtensionPropertyAttributes<id> *)attributes { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CMIOExtensionProvider
+ (void)startServiceWithProvider:(nonnull CMIOExtensionProvider *)provider { Stop(__func__); }
+ (void)stopServiceWithProvider:(nonnull CMIOExtensionProvider *)provider { Stop(__func__); }
+ (nonnull instancetype)providerWithSource:(nonnull id<CMIOExtensionProviderSource>)source clientQueue:(nullable dispatch_queue_t)clientQueue { Stop(__func__); }
- (nonnull instancetype)initWithSource:(nonnull id<CMIOExtensionProviderSource>)source clientQueue:(nullable dispatch_queue_t)clientQueue { Stop(__func__); }
- (id<CMIOExtensionProviderSource>)source { Stop(__func__); }
- (dispatch_queue_t)clientQueue { Stop(__func__); }
- (NSArray<CMIOExtensionClient *> *)connectedClients { Stop(__func__); }
- (NSArray<CMIOExtensionDevice *> *)devices { Stop(__func__); }
- (BOOL)addDevice:(nonnull CMIOExtensionDevice *)device error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)removeDevice:(nonnull CMIOExtensionDevice *)device error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)notifyPropertiesChanged:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertyStates { Stop(__func__); }
+ (void)ignoreSIGTERM { Stop(__func__); }
@end

@implementation CMIOExtensionProviderProperties
+ (nonnull instancetype)providerPropertiesWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary { Stop(__func__); }
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)manufacturer { Stop(__func__); }
- (void)setManufacturer:(NSString *)value { Stop(__func__); }
- (void)setPropertyState:(nullable CMIOExtensionPropertyState *)propertyState forProperty:(nonnull CMIOExtensionProperty)property { Stop(__func__); }
- (NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary { Stop(__func__); }
- (void)setPropertiesDictionary:(NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)value { Stop(__func__); }
@end

@implementation CMIOExtensionScheduledOutput
+ (nonnull instancetype)scheduledOutputWithSequenceNumber:(uint64_t)sequenceNumber hostTimeInNanoseconds:(uint64_t)hostTimeInNanoseconds { Stop(__func__); }
- (nonnull instancetype)initWithSequenceNumber:(uint64_t)sequenceNumber hostTimeInNanoseconds:(uint64_t)hostTimeInNanoseconds { Stop(__func__); }
- (uint64_t)sequenceNumber { Stop(__func__); }
- (uint64_t)hostTimeInNanoseconds { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CMIOExtensionStream
+ (nonnull instancetype)streamWithLocalizedName:(nonnull NSString *)localizedName streamID:(nonnull NSUUID *)streamID direction:(CMIOExtensionStreamDirection)direction clockType:(CMIOExtensionStreamClockType)clockType source:(nonnull id<CMIOExtensionStreamSource>)source { Stop(__func__); }
+ (nonnull instancetype)streamWithLocalizedName:(nonnull NSString *)localizedName streamID:(nonnull NSUUID *)streamID direction:(CMIOExtensionStreamDirection)direction customClockConfiguration:(nonnull CMIOExtensionStreamCustomClockConfiguration *)customClockConfiguration source:(nonnull id<CMIOExtensionStreamSource>)source { Stop(__func__); }
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName streamID:(nonnull NSUUID *)streamID direction:(CMIOExtensionStreamDirection)direction clockType:(CMIOExtensionStreamClockType)clockType source:(nonnull id<CMIOExtensionStreamSource>)source { Stop(__func__); }
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName streamID:(nonnull NSUUID *)streamID direction:(CMIOExtensionStreamDirection)direction customClockConfiguration:(nonnull CMIOExtensionStreamCustomClockConfiguration *)customClockConfiguration source:(nonnull id<CMIOExtensionStreamSource>)source { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSUUID *)streamID { Stop(__func__); }
- (CMIOExtensionStreamDirection)direction { Stop(__func__); }
- (CMIOExtensionStreamClockType)clockType { Stop(__func__); }
- (CMIOExtensionStreamCustomClockConfiguration *)customClockConfiguration { Stop(__func__); }
- (id<CMIOExtensionStreamSource>)source { Stop(__func__); }
- (NSArray<CMIOExtensionClient *> *)streamingClients { Stop(__func__); }
- (void)notifyPropertiesChanged:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertyStates { Stop(__func__); }
- (void)sendSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer discontinuity:(CMIOExtensionStreamDiscontinuityFlags)discontinuity hostTimeInNanoseconds:(uint64_t)hostTimeInNanoseconds { Stop(__func__); }
- (void)consumeSampleBufferFromClient:(nonnull CMIOExtensionClient *)client completionHandler:(nonnull void (^)(CMSampleBufferRef _Nullable, uint64_t, CMIOExtensionStreamDiscontinuityFlags, BOOL, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)notifyScheduledOutputChanged:(nonnull CMIOExtensionScheduledOutput *)scheduledOutput { Stop(__func__); }
@end

@implementation CMIOExtensionStreamCustomClockConfiguration
+ (nonnull instancetype)customClockConfigurationWithClockName:(nonnull NSString *)clockName sourceIdentifier:(nonnull NSUUID *)sourceIdentifier getTimeCallMinimumInterval:(CMTime)getTimeCallMinimumInterval numberOfEventsForRateSmoothing:(uint32_t)numberOfEventsForRateSmoothing numberOfAveragesForRateSmoothing:(uint32_t)numberOfAveragesForRateSmoothing { Stop(__func__); }
- (nonnull instancetype)initWithClockName:(nonnull NSString *)clockName sourceIdentifier:(nonnull NSUUID *)sourceIdentifier getTimeCallMinimumInterval:(CMTime)getTimeCallMinimumInterval numberOfEventsForRateSmoothing:(uint32_t)numberOfEventsForRateSmoothing numberOfAveragesForRateSmoothing:(uint32_t)numberOfAveragesForRateSmoothing { Stop(__func__); }
- (NSString *)clockName { Stop(__func__); }
- (NSUUID *)sourceIdentifier { Stop(__func__); }
- (CMTime)getTimeCallMinimumInterval { Stop(__func__); }
- (uint32_t)numberOfEventsForRateSmoothing { Stop(__func__); }
- (uint32_t)numberOfAveragesForRateSmoothing { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CMIOExtensionStreamFormat
+ (nonnull instancetype)streamFormatWithFormatDescription:(nonnull CMFormatDescriptionRef)formatDescription maxFrameDuration:(CMTime)maxFrameDuration minFrameDuration:(CMTime)minFrameDuration validFrameDurations:(nullable NSArray<NSDictionary *> *)validFrameDurations { Stop(__func__); }
- (nonnull instancetype)initWithFormatDescription:(nonnull CMFormatDescriptionRef)formatDescription maxFrameDuration:(CMTime)maxFrameDuration minFrameDuration:(CMTime)minFrameDuration validFrameDurations:(nullable NSArray<NSDictionary *> *)validFrameDurations { Stop(__func__); }
- (CMFormatDescriptionRef)formatDescription { Stop(__func__); }
- (CMTime)minFrameDuration { Stop(__func__); }
- (CMTime)maxFrameDuration { Stop(__func__); }
- (NSArray<NSDictionary *> *)validFrameDurations { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CMIOExtensionStreamProperties
+ (nonnull instancetype)streamPropertiesWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary { Stop(__func__); }
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary { Stop(__func__); }
- (NSNumber *)activeFormatIndex { Stop(__func__); }
- (void)setActiveFormatIndex:(NSNumber *)value { Stop(__func__); }
- (NSDictionary *)frameDuration { Stop(__func__); }
- (void)setFrameDuration:(NSDictionary *)value { Stop(__func__); }
- (NSDictionary *)maxFrameDuration { Stop(__func__); }
- (void)setMaxFrameDuration:(NSDictionary *)value { Stop(__func__); }
- (NSNumber *)sinkBufferQueueSize { Stop(__func__); }
- (void)setSinkBufferQueueSize:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)sinkBuffersRequiredForStartup { Stop(__func__); }
- (void)setSinkBuffersRequiredForStartup:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)sinkBufferUnderrunCount { Stop(__func__); }
- (void)setSinkBufferUnderrunCount:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)sinkEndOfData { Stop(__func__); }
- (void)setSinkEndOfData:(NSNumber *)value { Stop(__func__); }
- (void)setPropertyState:(nullable CMIOExtensionPropertyState *)propertyState forProperty:(nonnull CMIOExtensionProperty)property { Stop(__func__); }
- (NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary { Stop(__func__); }
- (void)setPropertiesDictionary:(NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)value { Stop(__func__); }
@end
