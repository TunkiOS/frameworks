#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>
#import <WebKit/WKWebExtensionDataType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSErrorDomain WKWebExtensionDataRecordErrorDomain __attribute__((swift_name("WKWebExtensionDataRecord.errorDomain")));
enum WKWebExtensionDataRecordError : NSInteger;
typedef enum WKWebExtensionDataRecordError WKWebExtensionDataRecordError;

enum __attribute__((ns_error_domain(WKWebExtensionDataRecordErrorDomain))) __attribute__((swift_name("WKWebExtensionDataRecord.Error"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionDataRecordError : NSInteger {
    WKWebExtensionDataRecordErrorUnknown = 1,
    WKWebExtensionDataRecordErrorLocalStorageFailed,
    WKWebExtensionDataRecordErrorSessionStorageFailed,
    WKWebExtensionDataRecordErrorSynchronizedStorageFailed
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("WKWebExtension.DataRecord")))
@interface WKWebExtensionDataRecord : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSString * _Nonnull displayName;
@property (readonly, copy, nonatomic) NSString * _Nonnull uniqueIdentifier;
@property (readonly, copy, nonatomic) NSSet<WKWebExtensionDataType> * _Nonnull containedDataTypes;
@property (readonly, copy, nonatomic) NSArray<NSError *> * _Nonnull errors;
@property (readonly, nonatomic) NSUInteger totalSizeInBytes;
- (NSUInteger)sizeInBytesOfTypes:(nonnull NSSet<WKWebExtensionDataType> *)dataTypes __attribute__((swift_name("sizeInBytes(ofTypes:)")));
@end

#ifdef __cplusplus
}
#endif
