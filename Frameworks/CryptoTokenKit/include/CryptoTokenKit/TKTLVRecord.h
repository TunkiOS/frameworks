#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef UInt64 TKTLVTag API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTLVRecord : NSObject
@property (readonly, nonatomic) TKTLVTag tag;
@property (readonly, nonatomic) NSData * _Nonnull value;
@property (readonly, nonatomic) NSData * _Nonnull data;
+ (nullable instancetype)recordFromData:(nonnull NSData *)data;
+ (nullable NSArray<TKTLVRecord *> *)sequenceOfRecordsFromData:(nonnull NSData *)data;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKBERTLVRecord : TKTLVRecord
+ (nonnull NSData *)dataForTag:(TKTLVTag)tag;
- (nonnull instancetype)initWithTag:(TKTLVTag)tag value:(nonnull NSData *)value;
- (nonnull instancetype)initWithTag:(TKTLVTag)tag records:(nonnull NSArray<TKTLVRecord *> *)records;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKSimpleTLVRecord : TKTLVRecord
- (nonnull instancetype)initWithTag:(UInt8)tag value:(nonnull NSData *)value;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKCompactTLVRecord : TKTLVRecord
- (nonnull instancetype)initWithTag:(UInt8)tag value:(nonnull NSData *)value;
@end

#ifdef __cplusplus
}
#endif
