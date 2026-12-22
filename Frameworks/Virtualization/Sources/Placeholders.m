// Placeholder bodies for what Virtualization declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Virtualization/Virtualization.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");
__asm__(".linker_option \"-framework\", \"vmnet\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Virtualization: %s is not implemented\n", name);
    abort();
}


@implementation VZAudioDeviceConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZAudioInputStreamSource
@end

@implementation VZAudioOutputStreamSink
@end

@implementation VZBootLoader
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZBridgedNetworkDeviceAttachment
- (nonnull instancetype)initWithInterface:(nonnull VZBridgedNetworkInterface *)interface { Stop(__func__); }
- (VZBridgedNetworkInterface *)interface { Stop(__func__); }
@end

@implementation VZBridgedNetworkInterface
+ (NSArray<VZBridgedNetworkInterface *> *)networkInterfaces { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)localizedDisplayName { Stop(__func__); }
@end

@implementation VZConsoleDevice
@end

@implementation VZConsoleDeviceConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZConsolePortConfiguration
- (VZSerialPortAttachment *)attachment { Stop(__func__); }
- (void)setAttachment:(VZSerialPortAttachment *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZCustomVirtioDevice
- (id<VZCustomVirtioDeviceDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<VZCustomVirtioDeviceDelegate>)value { Stop(__func__); }
- (dispatch_queue_t)deviceQueue { Stop(__func__); }
- (VZNegotiatedVirtioFeatureSet *)negotiatedFeatures { Stop(__func__); }
- (NSArray<VZVirtioSharedMemoryRegion *> *)sharedMemoryRegions { Stop(__func__); }
- (nullable VZGuestMemoryMapping *)guestMemoryMappingAtPhysicalAddress:(uint64_t)physicalAddress length:(size_t)length { Stop(__func__); }
- (nullable VZVirtioQueue *)queueAtIndex:(uint16_t)index { Stop(__func__); }
- (void)requestDeviceReset { Stop(__func__); }
- (void)updateDeviceSpecificConfiguration:(nonnull VZVirtioDeviceSpecificConfiguration *)newConfiguration completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation VZCustomVirtioDeviceConfiguration
- (uint16_t)deviceID { Stop(__func__); }
- (void)setDeviceID:(uint16_t)value { Stop(__func__); }
- (uint8_t)PCIClassID { Stop(__func__); }
- (void)setPCIClassID:(uint8_t)value { Stop(__func__); }
- (uint8_t)PCISubclassID { Stop(__func__); }
- (void)setPCISubclassID:(uint8_t)value { Stop(__func__); }
- (uint16_t)virtioQueueCount { Stop(__func__); }
- (void)setVirtioQueueCount:(uint16_t)value { Stop(__func__); }
- (VZVirtioFeatureSet *)mandatoryFeatures { Stop(__func__); }
- (VZVirtioFeatureSet *)optionalFeatures { Stop(__func__); }
- (VZVirtioDeviceSpecificConfiguration *)deviceSpecificConfiguration { Stop(__func__); }
- (void)setDeviceSpecificConfiguration:(VZVirtioDeviceSpecificConfiguration *)value { Stop(__func__); }
- (VZCustomVirtioDeviceProvider *)provider { Stop(__func__); }
- (void)setProvider:(VZCustomVirtioDeviceProvider *)value { Stop(__func__); }
+ (NSUInteger)maximumAllowedSharedMemoryRegionCount { Stop(__func__); }
- (NSArray<VZVirtioSharedMemoryRegionConfiguration *> *)sharedMemoryRegions { Stop(__func__); }
- (void)setSharedMemoryRegions:(NSArray<VZVirtioSharedMemoryRegionConfiguration *> *)value { Stop(__func__); }
- (BOOL)supportsSaveRestore { Stop(__func__); }
- (void)setSupportsSaveRestore:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZCustomVirtioDeviceDelegateProvider
- (nonnull instancetype)initWithDeviceQueue:(nonnull dispatch_queue_t)deviceQueue delegate:(nonnull id<VZCustomVirtioDeviceConfigurationDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)deviceQueue { Stop(__func__); }
- (id<VZCustomVirtioDeviceConfigurationDelegate>)delegate { Stop(__func__); }
@end

@implementation VZCustomVirtioDeviceProvider
@end

@implementation VZDirectoryShare
@end

@implementation VZDirectorySharingDevice
@end

@implementation VZDirectorySharingDeviceConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZDiskBlockDeviceStorageDeviceAttachment
- (nullable instancetype)initWithFileHandle:(nonnull NSFileHandle *)fileHandle readOnly:(BOOL)readOnly synchronizationMode:(VZDiskSynchronizationMode)synchronizationMode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSFileHandle *)fileHandle { Stop(__func__); }
- (BOOL)isReadOnly { Stop(__func__); }
- (VZDiskSynchronizationMode)synchronizationMode { Stop(__func__); }
@end

@implementation VZDiskImageStorageDeviceAttachment
- (nullable instancetype)initWithURL:(nonnull NSURL *)url readOnly:(BOOL)readOnly error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithURL:(nonnull NSURL *)url readOnly:(BOOL)readOnly cachingMode:(VZDiskImageCachingMode)cachingMode synchronizationMode:(VZDiskImageSynchronizationMode)synchronizationMode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (BOOL)isReadOnly { Stop(__func__); }
- (VZDiskImageCachingMode)cachingMode { Stop(__func__); }
- (VZDiskImageSynchronizationMode)synchronizationMode { Stop(__func__); }
@end

@implementation VZEFIBootLoader
- (nonnull instancetype)init { Stop(__func__); }
- (VZEFIVariableStore *)variableStore { Stop(__func__); }
- (void)setVariableStore:(VZEFIVariableStore *)value { Stop(__func__); }
@end

@implementation VZEFISignature
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZEFISignatureDatabaseConfiguration
- (nonnull instancetype)initWithKeyExchangeKeys:(nonnull NSArray<VZEFISignatureList *> *)keyExchangeKeys dbSignatures:(nonnull NSArray<VZEFISignatureList *> *)dbSignatures dbxSignatures:(nonnull NSArray<VZEFISignatureList *> *)dbxSignatures { Stop(__func__); }
- (NSArray<VZEFISignatureList *> *)keyExchangeKeys { Stop(__func__); }
- (NSArray<VZEFISignatureList *> *)dbSignatures { Stop(__func__); }
- (NSArray<VZEFISignatureList *> *)dbxSignatures { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZEFISignatureList
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull instancetype)initWithSignatures:(nonnull NSArray<VZEFISignature *> *)signatures { Stop(__func__); }
- (NSArray<VZEFISignature *> *)signatures { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZEFISignatureSHA256Hash
- (nonnull instancetype)initWithData:(nonnull NSData *)data { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
@end

@implementation VZEFISignatureX509Certificate
- (nonnull instancetype)initWithCertificate:(nonnull SecCertificateRef)certificate { Stop(__func__); }
- (SecCertificateRef)certificate { Stop(__func__); }
@end

@implementation VZEFIVariableStore
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL { Stop(__func__); }
- (nullable instancetype)initCreatingVariableStoreAtURL:(nonnull NSURL *)URL options:(VZEFIVariableStoreInitializationOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (BOOL)enableSecureBootUsingDefaultPlatformKeyWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enableSecureBootWithPlatformKey:(nonnull SecCertificateRef)platformKey error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)disableSecureBootWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)resetSecureBootWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)getSecureBootEnabled:(nonnull BOOL *)enabled error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enrollDefaultSecureBootSignaturesWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enrollSecureBootSignatures:(nonnull VZEFISignatureDatabaseConfiguration *)signatures error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable VZEFISignatureDatabaseConfiguration *)getEnrolledSecureBootSignaturesWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VZEntropyDeviceConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZFileHandleNetworkDeviceAttachment
- (nonnull instancetype)initWithFileHandle:(nonnull NSFileHandle *)fileHandle { Stop(__func__); }
- (NSFileHandle *)fileHandle { Stop(__func__); }
- (NSInteger)maximumTransmissionUnit { Stop(__func__); }
- (void)setMaximumTransmissionUnit:(NSInteger)value { Stop(__func__); }
@end

@implementation VZFileHandleSerialPortAttachment
- (nonnull instancetype)initWithFileHandleForReading:(nullable NSFileHandle *)fileHandleForReading fileHandleForWriting:(nullable NSFileHandle *)fileHandleForWriting { Stop(__func__); }
- (NSFileHandle *)fileHandleForReading { Stop(__func__); }
- (NSFileHandle *)fileHandleForWriting { Stop(__func__); }
@end

@implementation VZFileSerialPortAttachment
- (nullable instancetype)initWithURL:(nonnull NSURL *)url append:(BOOL)shouldAppend error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (BOOL)append { Stop(__func__); }
@end

@implementation VZGenericMachineIdentifier
- (nonnull instancetype)init { Stop(__func__); }
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation { Stop(__func__); }
- (NSData *)dataRepresentation { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZGenericPlatformConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (VZGenericMachineIdentifier *)machineIdentifier { Stop(__func__); }
- (void)setMachineIdentifier:(VZGenericMachineIdentifier *)value { Stop(__func__); }
+ (BOOL)isNestedVirtualizationSupported { Stop(__func__); }
- (BOOL)isNestedVirtualizationEnabled { Stop(__func__); }
- (void)setNestedVirtualizationEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation VZGraphicsDevice
- (NSArray<VZGraphicsDisplay *> *)displays { Stop(__func__); }
@end

@implementation VZGraphicsDeviceConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZGraphicsDisplay
- (CGSize)sizeInPixels { Stop(__func__); }
- (BOOL)reconfigureWithSizeInPixels:(CGSize)sizeInPixels error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)reconfigureWithConfiguration:(nonnull VZGraphicsDisplayConfiguration *)configuration error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)addObserver:(nonnull id<VZGraphicsDisplayObserver>)observer { Stop(__func__); }
- (void)removeObserver:(nonnull id<VZGraphicsDisplayObserver>)observer { Stop(__func__); }
@end

@implementation VZGraphicsDisplayConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZGuestMemoryMapping
- (void *)mutableBytes { Stop(__func__); }
- (uint64_t)physicalAddress { Stop(__func__); }
- (NSUInteger)length { Stop(__func__); }
@end

@implementation VZGuestProvisioningOptions
- (BOOL)validateWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZHostAudioInputStreamSource
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZHostAudioOutputStreamSink
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZKeyboardConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZLinuxBootLoader
- (nonnull instancetype)initWithKernelURL:(nonnull NSURL *)kernelURL { Stop(__func__); }
- (NSURL *)kernelURL { Stop(__func__); }
- (void)setKernelURL:(NSURL *)value { Stop(__func__); }
- (NSString *)commandLine { Stop(__func__); }
- (void)setCommandLine:(NSString *)value { Stop(__func__); }
- (NSURL *)initialRamdiskURL { Stop(__func__); }
- (void)setInitialRamdiskURL:(NSURL *)value { Stop(__func__); }
@end

#ifndef __x86_64__
@implementation VZLinuxRosettaAbstractSocketCachingOptions
- (nullable instancetype)initWithName:(nonnull NSString *)name error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
+ (NSUInteger)maximumNameLength { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZLinuxRosettaCachingOptions
@end
#endif

#ifndef __x86_64__
@implementation VZLinuxRosettaDirectoryShare
- (nullable instancetype)initWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (void)installRosettaWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (VZLinuxRosettaCachingOptions *)options { Stop(__func__); }
- (void)setOptions:(VZLinuxRosettaCachingOptions *)value { Stop(__func__); }
+ (VZLinuxRosettaAvailability)availability { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZLinuxRosettaUnixSocketCachingOptions
- (nullable instancetype)initWithPath:(nonnull NSString *)path error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (NSString *)path { Stop(__func__); }
+ (NSUInteger)maximumPathLength { Stop(__func__); }
@end
#endif

@implementation VZMACAddress
- (nonnull instancetype)initWithEthernetAddress:(ether_addr_t)ethernetAddress { Stop(__func__); }
- (nullable instancetype)initWithString:(nonnull NSString *)string { Stop(__func__); }
+ (nonnull instancetype)randomLocallyAdministeredAddress { Stop(__func__); }
- (ether_addr_t)ethernetAddress { Stop(__func__); }
- (NSString *)string { Stop(__func__); }
- (BOOL)isBroadcastAddress { Stop(__func__); }
- (BOOL)isMulticastAddress { Stop(__func__); }
- (BOOL)isUnicastAddress { Stop(__func__); }
- (BOOL)isLocallyAdministeredAddress { Stop(__func__); }
- (BOOL)isUniversallyAdministeredAddress { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

#ifndef __x86_64__
@implementation VZMacAuxiliaryStorage
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL { Stop(__func__); }
- (nullable instancetype)initCreatingStorageAtURL:(nonnull NSURL *)URL hardwareModel:(nonnull VZMacHardwareModel *)hardwareModel options:(VZMacAuxiliaryStorageInitializationOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (nonnull instancetype)initWithContentsOfURL:(nonnull NSURL *)URL { Stop(__func__); }
@end
#endif

@implementation VZMacGraphicsDevice
@end

@implementation VZMacGraphicsDeviceConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (NSArray<VZMacGraphicsDisplayConfiguration *> *)displays { Stop(__func__); }
- (void)setDisplays:(NSArray<VZMacGraphicsDisplayConfiguration *> *)value { Stop(__func__); }
@end

@implementation VZMacGraphicsDisplay
- (NSInteger)pixelsPerInch { Stop(__func__); }
- (BOOL)isHDREnabled { Stop(__func__); }
@end

@implementation VZMacGraphicsDisplayConfiguration
- (nonnull instancetype)initWithWidthInPixels:(NSInteger)widthInPixels heightInPixels:(NSInteger)heightInPixels pixelsPerInch:(NSInteger)pixelsPerInch { Stop(__func__); }
- (nonnull instancetype)initForScreen:(nonnull NSScreen *)screen sizeInPoints:(NSSize)sizeInPoints { Stop(__func__); }
- (NSInteger)widthInPixels { Stop(__func__); }
- (void)setWidthInPixels:(NSInteger)value { Stop(__func__); }
- (NSInteger)heightInPixels { Stop(__func__); }
- (void)setHeightInPixels:(NSInteger)value { Stop(__func__); }
- (NSInteger)pixelsPerInch { Stop(__func__); }
- (void)setPixelsPerInch:(NSInteger)value { Stop(__func__); }
- (BOOL)enableHDR { Stop(__func__); }
- (void)setEnableHDR:(BOOL)value { Stop(__func__); }
@end

#ifndef __x86_64__
@implementation VZMacGuestProvisioningOptions
- (nonnull instancetype)init { Stop(__func__); }
- (NSString *)fullName { Stop(__func__); }
- (void)setFullName:(NSString *)value { Stop(__func__); }
- (NSString *)username { Stop(__func__); }
- (void)setUsername:(NSString *)value { Stop(__func__); }
- (NSString *)password { Stop(__func__); }
- (void)setPassword:(NSString *)value { Stop(__func__); }
- (BOOL)logsInAutomatically { Stop(__func__); }
- (void)setLogsInAutomatically:(BOOL)value { Stop(__func__); }
- (BOOL)enablesRemoteLogin { Stop(__func__); }
- (void)setEnablesRemoteLogin:(BOOL)value { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacHardwareModel
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation { Stop(__func__); }
- (NSData *)dataRepresentation { Stop(__func__); }
- (BOOL)isSupported { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacKeyboardConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacMachineIdentifier
- (nonnull instancetype)init { Stop(__func__); }
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation { Stop(__func__); }
- (NSData *)dataRepresentation { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacOSBootLoader
- (nonnull instancetype)init { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacOSConfigurationRequirements
- (VZMacHardwareModel *)hardwareModel { Stop(__func__); }
- (NSUInteger)minimumSupportedCPUCount { Stop(__func__); }
- (uint64_t)minimumSupportedMemorySize { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacOSInstaller
- (nonnull instancetype)initWithVirtualMachine:(nonnull VZVirtualMachine *)virtualMachine restoreImageURL:(nonnull NSURL *)restoreImageFileURL { Stop(__func__); }
- (void)installWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSProgress *)progress { Stop(__func__); }
- (VZVirtualMachine *)virtualMachine { Stop(__func__); }
- (NSURL *)restoreImageURL { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacOSRestoreImage
+ (void)loadFileURL:(nonnull NSURL *)fileURL completionHandler:(nonnull void (^)(VZMacOSRestoreImage * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)fetchLatestSupportedWithCompletionHandler:(nonnull void (^)(VZMacOSRestoreImage * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)isSupported { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSString *)buildVersion { Stop(__func__); }
- (NSOperatingSystemVersion)operatingSystemVersion { Stop(__func__); }
- (VZMacOSConfigurationRequirements *)mostFeaturefulSupportedConfiguration { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacOSVirtualMachineStartOptions
- (BOOL)startUpFromMacOSRecovery { Stop(__func__); }
- (void)setStartUpFromMacOSRecovery:(BOOL)value { Stop(__func__); }
- (VZMacGuestProvisioningOptions *)guestProvisioningOptions { Stop(__func__); }
- (BOOL)setGuestProvisioningOptions:(VZMacGuestProvisioningOptions * _Nullable)guestProvisioningOptions error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacPlatformConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (VZMacHardwareModel *)hardwareModel { Stop(__func__); }
- (void)setHardwareModel:(VZMacHardwareModel *)value { Stop(__func__); }
- (VZMacMachineIdentifier *)machineIdentifier { Stop(__func__); }
- (void)setMachineIdentifier:(VZMacMachineIdentifier *)value { Stop(__func__); }
- (VZMacAuxiliaryStorage *)auxiliaryStorage { Stop(__func__); }
- (void)setAuxiliaryStorage:(VZMacAuxiliaryStorage *)value { Stop(__func__); }
@end
#endif

#ifndef __x86_64__
@implementation VZMacTrackpadConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end
#endif

@implementation VZMemoryBalloonDevice
@end

@implementation VZMemoryBalloonDeviceConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZMultipleDirectoryShare
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithDirectories:(nonnull NSDictionary<NSString *,VZSharedDirectory *> *)directories { Stop(__func__); }
- (NSDictionary<NSString *,VZSharedDirectory *> *)directories { Stop(__func__); }
+ (BOOL)validateName:(nonnull NSString *)name error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable NSString *)canonicalizedNameFromName:(nonnull NSString *)name { Stop(__func__); }
@end

@implementation VZNATNetworkDeviceAttachment
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZNVMExpressControllerDeviceConfiguration
- (nonnull instancetype)initWithAttachment:(nonnull VZStorageDeviceAttachment *)attachment { Stop(__func__); }
@end

@implementation VZNegotiatedVirtioFeatureSet
- (uint32_t)subset0 { Stop(__func__); }
- (uint32_t)subset1 { Stop(__func__); }
@end

@implementation VZNetworkBlockDeviceStorageDeviceAttachment
- (nullable instancetype)initWithURL:(nonnull NSURL *)URL timeout:(NSTimeInterval)timeout forcedReadOnly:(BOOL)forcedReadOnly synchronizationMode:(VZDiskSynchronizationMode)synchronizationMode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithURL:(nonnull NSURL *)URL error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (BOOL)validateURL:(nonnull NSURL *)URL error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSTimeInterval)timeout { Stop(__func__); }
- (BOOL)isForcedReadOnly { Stop(__func__); }
- (VZDiskSynchronizationMode)synchronizationMode { Stop(__func__); }
- (id<VZNetworkBlockDeviceStorageDeviceAttachmentDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<VZNetworkBlockDeviceStorageDeviceAttachmentDelegate>)value { Stop(__func__); }
@end

@implementation VZNetworkDevice
- (VZNetworkDeviceAttachment *)attachment { Stop(__func__); }
- (void)setAttachment:(VZNetworkDeviceAttachment *)value { Stop(__func__); }
@end

@implementation VZNetworkDeviceAttachment
@end

@implementation VZNetworkDeviceConfiguration
- (VZMACAddress *)MACAddress { Stop(__func__); }
- (void)setMACAddress:(VZMACAddress *)value { Stop(__func__); }
- (VZNetworkDeviceAttachment *)attachment { Stop(__func__); }
- (void)setAttachment:(VZNetworkDeviceAttachment *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZPlatformConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZPointingDeviceConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZSerialPortAttachment
@end

@implementation VZSerialPortConfiguration
- (VZSerialPortAttachment *)attachment { Stop(__func__); }
- (void)setAttachment:(VZSerialPortAttachment *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZSharedDirectory
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url readOnly:(BOOL)readOnly { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (BOOL)isReadOnly { Stop(__func__); }
@end

@implementation VZSingleDirectoryShare
- (nonnull instancetype)initWithDirectory:(nonnull VZSharedDirectory *)directory { Stop(__func__); }
- (VZSharedDirectory *)directory { Stop(__func__); }
@end

@implementation VZSocketDevice
@end

@implementation VZSocketDeviceConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZSpiceAgentPortAttachment
- (nonnull instancetype)init { Stop(__func__); }
- (BOOL)sharesClipboard { Stop(__func__); }
- (void)setSharesClipboard:(BOOL)value { Stop(__func__); }
+ (NSString *)spiceAgentPortName { Stop(__func__); }
@end

@implementation VZStorageDevice
@end

@implementation VZStorageDeviceAttachment
@end

@implementation VZStorageDeviceConfiguration
- (VZStorageDeviceAttachment *)attachment { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZUSBController
- (void)attachDevice:(nonnull id<VZUSBDevice>)device completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)detachDevice:(nonnull id<VZUSBDevice>)device completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<id<VZUSBDevice>> *)usbDevices { Stop(__func__); }
- (id<VZUSBControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<VZUSBControllerDelegate>)value { Stop(__func__); }
@end

@implementation VZUSBControllerConfiguration
- (NSArray<id<VZUSBDeviceConfiguration>> *)usbDevices { Stop(__func__); }
- (void)setUsbDevices:(NSArray<id<VZUSBDeviceConfiguration>> *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZUSBKeyboardConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZUSBMassStorageDevice
- (nonnull instancetype)initWithConfiguration:(nonnull VZUSBMassStorageDeviceConfiguration *)configuration { Stop(__func__); }
- (VZUSBController *)usbController { Stop(__func__); }
- (NSUUID *)uuid { Stop(__func__); }
@end

@implementation VZUSBMassStorageDeviceConfiguration
- (nonnull instancetype)initWithAttachment:(nonnull VZStorageDeviceAttachment *)attachment { Stop(__func__); }
- (NSUUID *)uuid { Stop(__func__); }
- (void)setUuid:(NSUUID *)value { Stop(__func__); }
@end

@implementation VZUSBPassthroughDevice
- (nullable instancetype)initWithConfiguration:(nonnull VZUSBPassthroughDeviceConfiguration *)configuration error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (VZUSBController *)usbController { Stop(__func__); }
- (NSUUID *)uuid { Stop(__func__); }
@end

@implementation VZUSBPassthroughDeviceConfiguration
- (nonnull instancetype)initWithDevice:(nonnull AAUSBAccessory *)device { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSUUID *)uuid { Stop(__func__); }
- (void)setUuid:(NSUUID *)value { Stop(__func__); }
@end

@implementation VZUSBScreenCoordinatePointingDeviceConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZVirtioBlockDeviceConfiguration
- (nonnull instancetype)initWithAttachment:(nonnull VZStorageDeviceAttachment *)attachment { Stop(__func__); }
+ (BOOL)validateBlockDeviceIdentifier:(nonnull NSString *)blockDeviceIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSString *)blockDeviceIdentifier { Stop(__func__); }
- (void)setBlockDeviceIdentifier:(NSString *)value { Stop(__func__); }
@end

@implementation VZVirtioConsoleDevice
- (id<VZVirtioConsoleDeviceDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<VZVirtioConsoleDeviceDelegate>)value { Stop(__func__); }
- (VZVirtioConsolePortArray *)ports { Stop(__func__); }
@end

@implementation VZVirtioConsoleDeviceConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (VZVirtioConsolePortConfigurationArray *)ports { Stop(__func__); }
@end

@implementation VZVirtioConsoleDeviceSerialPortConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZVirtioConsolePort
- (NSString *)name { Stop(__func__); }
- (VZSerialPortAttachment *)attachment { Stop(__func__); }
- (void)setAttachment:(VZSerialPortAttachment *)value { Stop(__func__); }
@end

@implementation VZVirtioConsolePortArray
- (nullable VZVirtioConsolePort *)objectAtIndexedSubscript:(NSUInteger)portIndex { Stop(__func__); }
- (uint32_t)maximumPortCount { Stop(__func__); }
@end

@implementation VZVirtioConsolePortConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (BOOL)isConsole { Stop(__func__); }
- (void)setIsConsole:(BOOL)value { Stop(__func__); }
@end

@implementation VZVirtioConsolePortConfigurationArray
- (uint32_t)maximumPortCount { Stop(__func__); }
- (void)setMaximumPortCount:(uint32_t)value { Stop(__func__); }
- (nullable VZVirtioConsolePortConfiguration *)objectAtIndexedSubscript:(NSUInteger)portIndex { Stop(__func__); }
- (void)setObject:(nullable VZVirtioConsolePortConfiguration *)configuration atIndexedSubscript:(NSUInteger)portIndex { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZVirtioDeviceSpecificConfiguration
- (nonnull instancetype)initWithConfigurationData:(nonnull NSData *)configurationData { Stop(__func__); }
- (NSData *)configurationData { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZVirtioEntropyDeviceConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZVirtioFeatureSet
- (uint32_t)subset0 { Stop(__func__); }
- (void)setSubset0:(uint32_t)value { Stop(__func__); }
- (uint32_t)subset1 { Stop(__func__); }
- (void)setSubset1:(uint32_t)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZVirtioFileSystemDevice
- (NSString *)tag { Stop(__func__); }
- (VZDirectoryShare *)share { Stop(__func__); }
- (void)setShare:(VZDirectoryShare *)value { Stop(__func__); }
@end

@implementation VZVirtioFileSystemDeviceConfiguration
- (nonnull instancetype)initWithTag:(nonnull NSString *)tag { Stop(__func__); }
+ (BOOL)validateTag:(nonnull NSString *)tag error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSString *)tag { Stop(__func__); }
- (void)setTag:(NSString *)value { Stop(__func__); }
- (VZDirectoryShare *)share { Stop(__func__); }
- (void)setShare:(VZDirectoryShare *)value { Stop(__func__); }
+ (NSString *)macOSGuestAutomountTag { Stop(__func__); }
@end

@implementation VZVirtioGraphicsDevice
@end

@implementation VZVirtioGraphicsDeviceConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (NSArray<VZVirtioGraphicsScanoutConfiguration *> *)scanouts { Stop(__func__); }
- (void)setScanouts:(NSArray<VZVirtioGraphicsScanoutConfiguration *> *)value { Stop(__func__); }
@end

@implementation VZVirtioGraphicsScanout
@end

@implementation VZVirtioGraphicsScanoutConfiguration
- (nonnull instancetype)initWithWidthInPixels:(NSInteger)widthInPixels heightInPixels:(NSInteger)heightInPixels { Stop(__func__); }
- (NSInteger)widthInPixels { Stop(__func__); }
- (void)setWidthInPixels:(NSInteger)value { Stop(__func__); }
- (NSInteger)heightInPixels { Stop(__func__); }
- (void)setHeightInPixels:(NSInteger)value { Stop(__func__); }
@end

@implementation VZVirtioNetworkDeviceConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZVirtioQueue
- (nullable VZVirtioQueueElement *)nextElement { Stop(__func__); }
- (uint16_t)queueIndex { Stop(__func__); }
- (uint16_t)queueSize { Stop(__func__); }
@end

@implementation VZVirtioQueueElement
- (NSUInteger)readBuffersByteCount { Stop(__func__); }
- (NSUInteger)readBuffersAvailableByteCount { Stop(__func__); }
- (NSUInteger)writeBuffersByteCount { Stop(__func__); }
- (NSUInteger)writeBuffersAvailableByteCount { Stop(__func__); }
- (NSUInteger)writtenByteCount { Stop(__func__); }
- (nonnull NSArray<NSData *> *)readBuffers { Stop(__func__); }
- (nullable NSData *)peekIntoReadBuffersWithExactLength:(NSUInteger)exactLength error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSData *)readBytesWithExactLength:(NSUInteger)exactLength error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)readBytesIntoBuffer:(nonnull void *)buffer exactLength:(NSUInteger)exactLength error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)writeData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)writeBuffer:(nonnull void *)buffer exactLength:(NSUInteger)exactLength error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)returnToQueue { Stop(__func__); }
@end

@implementation VZVirtioSharedMemoryRegion
- (uint8_t)regionID { Stop(__func__); }
- (uint64_t)size { Stop(__func__); }
- (void)mapMemory:(nonnull void *)memory atOffset:(uint64_t)offset size:(uint64_t)size completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)unmapMemoryAtOffset:(uint64_t)offset size:(uint64_t)size completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation VZVirtioSharedMemoryRegionConfiguration
- (nonnull instancetype)initWithRegionID:(uint8_t)regionID size:(uint64_t)size { Stop(__func__); }
- (uint8_t)regionID { Stop(__func__); }
- (uint64_t)size { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZVirtioSocketConnection
- (uint32_t)destinationPort { Stop(__func__); }
- (uint32_t)sourcePort { Stop(__func__); }
- (int)fileDescriptor { Stop(__func__); }
- (void)close { Stop(__func__); }
@end

@implementation VZVirtioSocketDevice
- (void)setSocketListener:(nonnull VZVirtioSocketListener *)listener forPort:(uint32_t)port { Stop(__func__); }
- (void)removeSocketListenerForPort:(uint32_t)port { Stop(__func__); }
- (void)connectToPort:(uint32_t)port completionHandler:(nonnull void (^)(VZVirtioSocketConnection * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation VZVirtioSocketDeviceConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZVirtioSocketListener
- (id<VZVirtioSocketListenerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<VZVirtioSocketListenerDelegate>)value { Stop(__func__); }
@end

@implementation VZVirtioSoundDeviceConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (NSArray<VZVirtioSoundDeviceStreamConfiguration *> *)streams { Stop(__func__); }
- (void)setStreams:(NSArray<VZVirtioSoundDeviceStreamConfiguration *> *)value { Stop(__func__); }
@end

@implementation VZVirtioSoundDeviceInputStreamConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (VZAudioInputStreamSource *)source { Stop(__func__); }
- (void)setSource:(VZAudioInputStreamSource *)value { Stop(__func__); }
@end

@implementation VZVirtioSoundDeviceOutputStreamConfiguration
- (nonnull instancetype)init { Stop(__func__); }
- (VZAudioOutputStreamSink *)sink { Stop(__func__); }
- (void)setSink:(VZAudioOutputStreamSink *)value { Stop(__func__); }
@end

@implementation VZVirtioSoundDeviceStreamConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZVirtioTraditionalMemoryBalloonDevice
- (uint64_t)targetVirtualMachineMemorySize { Stop(__func__); }
- (void)setTargetVirtualMachineMemorySize:(uint64_t)value { Stop(__func__); }
@end

@implementation VZVirtioTraditionalMemoryBalloonDeviceConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation VZVirtualMachine
- (nonnull instancetype)initWithConfiguration:(nonnull VZVirtualMachineConfiguration *)configuration { Stop(__func__); }
- (nonnull instancetype)initWithConfiguration:(nonnull VZVirtualMachineConfiguration *)configuration queue:(nonnull dispatch_queue_t)queue { Stop(__func__); }
- (dispatch_queue_t)queue { Stop(__func__); }
+ (BOOL)isSupported { Stop(__func__); }
- (VZVirtualMachineState)state { Stop(__func__); }
- (id<VZVirtualMachineDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<VZVirtualMachineDelegate>)value { Stop(__func__); }
- (BOOL)canStart { Stop(__func__); }
- (BOOL)canStop { Stop(__func__); }
- (BOOL)canPause { Stop(__func__); }
- (BOOL)canResume { Stop(__func__); }
- (BOOL)canRequestStop { Stop(__func__); }
- (NSArray<VZConsoleDevice *> *)consoleDevices { Stop(__func__); }
- (NSArray<VZDirectorySharingDevice *> *)directorySharingDevices { Stop(__func__); }
- (NSArray<VZGraphicsDevice *> *)graphicsDevices { Stop(__func__); }
- (NSArray<VZMemoryBalloonDevice *> *)memoryBalloonDevices { Stop(__func__); }
- (NSArray<VZNetworkDevice *> *)networkDevices { Stop(__func__); }
- (NSArray<VZSocketDevice *> *)socketDevices { Stop(__func__); }
- (NSArray<VZUSBController *> *)usbControllers { Stop(__func__); }
- (void)startWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)startWithOptions:(nonnull VZVirtualMachineStartOptions *)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)stopWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)pauseWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)resumeWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
#ifndef __x86_64__
- (void)restoreMachineStateFromURL:(nonnull NSURL *)saveFileURL completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
#endif
#ifndef __x86_64__
- (void)saveMachineStateToURL:(nonnull NSURL *)saveFileURL completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
#endif
- (BOOL)requestStopWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VZVirtualMachineConfiguration
- (VZBootLoader *)bootLoader { Stop(__func__); }
- (void)setBootLoader:(VZBootLoader *)value { Stop(__func__); }
- (uint64_t)memorySize { Stop(__func__); }
- (void)setMemorySize:(uint64_t)value { Stop(__func__); }
- (NSUInteger)CPUCount { Stop(__func__); }
- (void)setCPUCount:(NSUInteger)value { Stop(__func__); }
- (VZPlatformConfiguration *)platform { Stop(__func__); }
- (void)setPlatform:(VZPlatformConfiguration *)value { Stop(__func__); }
- (NSArray<VZAudioDeviceConfiguration *> *)audioDevices { Stop(__func__); }
- (void)setAudioDevices:(NSArray<VZAudioDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZConsoleDeviceConfiguration *> *)consoleDevices { Stop(__func__); }
- (void)setConsoleDevices:(NSArray<VZConsoleDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZCustomVirtioDeviceConfiguration *> *)customVirtioDevices { Stop(__func__); }
- (void)setCustomVirtioDevices:(NSArray<VZCustomVirtioDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZDirectorySharingDeviceConfiguration *> *)directorySharingDevices { Stop(__func__); }
- (void)setDirectorySharingDevices:(NSArray<VZDirectorySharingDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZEntropyDeviceConfiguration *> *)entropyDevices { Stop(__func__); }
- (void)setEntropyDevices:(NSArray<VZEntropyDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZMemoryBalloonDeviceConfiguration *> *)memoryBalloonDevices { Stop(__func__); }
- (void)setMemoryBalloonDevices:(NSArray<VZMemoryBalloonDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZNetworkDeviceConfiguration *> *)networkDevices { Stop(__func__); }
- (void)setNetworkDevices:(NSArray<VZNetworkDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZSerialPortConfiguration *> *)serialPorts { Stop(__func__); }
- (void)setSerialPorts:(NSArray<VZSerialPortConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZSocketDeviceConfiguration *> *)socketDevices { Stop(__func__); }
- (void)setSocketDevices:(NSArray<VZSocketDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZStorageDeviceConfiguration *> *)storageDevices { Stop(__func__); }
- (void)setStorageDevices:(NSArray<VZStorageDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZKeyboardConfiguration *> *)keyboards { Stop(__func__); }
- (void)setKeyboards:(NSArray<VZKeyboardConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZPointingDeviceConfiguration *> *)pointingDevices { Stop(__func__); }
- (void)setPointingDevices:(NSArray<VZPointingDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZGraphicsDeviceConfiguration *> *)graphicsDevices { Stop(__func__); }
- (void)setGraphicsDevices:(NSArray<VZGraphicsDeviceConfiguration *> *)value { Stop(__func__); }
- (NSArray<VZUSBControllerConfiguration *> *)usbControllers { Stop(__func__); }
- (void)setUsbControllers:(NSArray<VZUSBControllerConfiguration *> *)value { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (BOOL)validateWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
#ifndef __x86_64__
- (BOOL)validateSaveRestoreSupportWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
#endif
+ (uint64_t)minimumAllowedMemorySize { Stop(__func__); }
+ (uint64_t)maximumAllowedMemorySize { Stop(__func__); }
+ (NSUInteger)minimumAllowedCPUCount { Stop(__func__); }
+ (NSUInteger)maximumAllowedCPUCount { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VZVirtualMachineStartOptions
@end

@implementation VZVirtualMachineView
- (VZVirtualMachine *)virtualMachine { Stop(__func__); }
- (void)setVirtualMachine:(VZVirtualMachine *)value { Stop(__func__); }
- (BOOL)capturesSystemKeys { Stop(__func__); }
- (void)setCapturesSystemKeys:(BOOL)value { Stop(__func__); }
- (BOOL)automaticallyReconfiguresDisplay { Stop(__func__); }
- (void)setAutomaticallyReconfiguresDisplay:(BOOL)value { Stop(__func__); }
@end

@implementation VZVmnetNetworkDeviceAttachment
- (nonnull instancetype)initWithNetwork:(nonnull vmnet_network_ref)network { Stop(__func__); }
- (vmnet_network_ref)network { Stop(__func__); }
@end

@implementation VZXHCIController
@end

@implementation VZXHCIControllerConfiguration
- (nonnull instancetype)init { Stop(__func__); }
@end
