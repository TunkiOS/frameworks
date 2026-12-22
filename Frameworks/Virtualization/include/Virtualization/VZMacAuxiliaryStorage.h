#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#import <Virtualization/VZDefines.h>

@class VZMacHardwareModel;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) VZMacAuxiliaryStorageInitializationOptions : NSUInteger;
typedef enum VZMacAuxiliaryStorageInitializationOptions VZMacAuxiliaryStorageInitializationOptions;

enum __attribute__((swift_name("VZMacAuxiliaryStorage.InitializationOptions"))) API_AVAILABLE(macos(12.0)) VZMacAuxiliaryStorageInitializationOptions : NSUInteger {
    VZMacAuxiliaryStorageInitializationOptionAllowOverwrite = 1ULL << 0
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZMacAuxiliaryStorage : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL API_AVAILABLE(macos(13.0));
- (nullable instancetype)initCreatingStorageAtURL:(nonnull NSURL *)URL hardwareModel:(nonnull VZMacHardwareModel *)hardwareModel options:(VZMacAuxiliaryStorageInitializationOptions)options error:(NSError * _Nullable * _Nullable)error;
@property (readonly, copy) NSURL * _Nonnull URL;
@end

@interface VZMacAuxiliaryStorage(VZDeprecated)
- (nonnull instancetype)initWithContentsOfURL:(nonnull NSURL *)URL API_DEPRECATED("No longer supported.", macos(12.0, 100000));
@end

#endif

#ifdef __cplusplus
}
#endif
