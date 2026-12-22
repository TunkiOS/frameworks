#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTROTAImageDigestType : NSUInteger;
typedef enum MTROTAImageDigestType MTROTAImageDigestType;

enum __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1)) MTROTAImageDigestType : NSUInteger {
    MTROTAImageDigestTypeSha256 = 1,
    MTROTAImageDigestTypeSha256_128,
    MTROTAImageDigestTypeSha256_120,
    MTROTAImageDigestTypeSha256_96,
    MTROTAImageDigestTypeSha256_64,
    MTROTAImageDigestTypeSha256_32,
    MTROTAImageDigestTypeSha384,
    MTROTAImageDigestTypeSha512,
    MTROTAImageDigestTypeSha3_224,
    MTROTAImageDigestTypeSha3_256,
    MTROTAImageDigestTypeSha3_384,
    MTROTAImageDigestTypeSha3_512
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROTAHeader : NSObject
- (nonnull instancetype)initWithData:(nonnull NSData *)data __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
@property (copy, nonatomic) NSNumber * _Nonnull vendorID;
@property (copy, nonatomic) NSNumber * _Nonnull productID;
@property (copy, nonatomic) NSNumber * _Nonnull payloadSize;
@property (copy, nonatomic) NSNumber * _Nonnull softwareVersion;
@property (copy, nonatomic) NSString * _Nonnull softwareVersionString;
@property (copy, nonatomic, nullable) NSString *releaseNotesURL;
@property (copy, nonatomic) NSData * _Nonnull imageDigest;
@property (assign, nonatomic) MTROTAImageDigestType imageDigestType;
@property (copy, nonatomic, nullable) NSNumber *minApplicableVersion;
@property (copy, nonatomic, nullable) NSNumber *maxApplicableVersion;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTROTAHeaderParser : NSObject
+ (nullable MTROTAHeader *)headerFromData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
