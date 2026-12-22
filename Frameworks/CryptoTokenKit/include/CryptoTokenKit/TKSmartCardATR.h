#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CryptoTokenKit/TKTLVRecord.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) TKSmartCardProtocol : NSUInteger;
typedef enum TKSmartCardProtocol TKSmartCardProtocol;

enum API_AVAILABLE(macos(10.10), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0)) TKSmartCardProtocol : NSUInteger {
    TKSmartCardProtocolNone = 0,
    TKSmartCardProtocolT0 = (1L << 0),
    TKSmartCardProtocolT1 = (1L << 1),
    TKSmartCardProtocolT15 = (1L << 15),
    TKSmartCardProtocolAny = (1L << 16) - 1
};

API_AVAILABLE(macos(10.10), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCardATRInterfaceGroup : NSObject
@property (readonly, nonatomic, nullable) NSNumber *TA;
@property (readonly, nonatomic, nullable) NSNumber *TB;
@property (readonly, nonatomic, nullable) NSNumber *TC;
@property (readonly, nonatomic, nullable) NSNumber *protocol;
@end

API_AVAILABLE(macos(10.10), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCardATR : NSObject
- (nullable instancetype)initWithBytes:(nonnull NSData *)bytes;
- (nullable instancetype)initWithSource:(nonnull int (^)(void))source;
@property (readonly, nonatomic) NSData * _Nonnull bytes;
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull protocols;
- (nullable TKSmartCardATRInterfaceGroup *)interfaceGroupAtIndex:(NSInteger)index;
- (nullable TKSmartCardATRInterfaceGroup *)interfaceGroupForProtocol:(TKSmartCardProtocol)protocol;
@property (readonly, nonatomic) NSData * _Nonnull historicalBytes;
@property (readonly, nonatomic, nullable) NSArray<TKCompactTLVRecord *> *historicalRecords API_AVAILABLE(ios(10.0), macos(10.12), tvos(11.0), watchos(4.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
