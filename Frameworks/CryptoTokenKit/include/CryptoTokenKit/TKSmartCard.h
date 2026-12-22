#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CryptoTokenKit/TKSmartCardATR.h>
#import <CryptoTokenKit/TKSmartCardSlotNFCSession.h>

@class TKSmartCard;
@class TKSmartCardSlot;
@class TKSmartCardUserInteraction;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCardSlotManager : NSObject
@property (readonly, class, nullable) TKSmartCardSlotManager *defaultManager;
@property (readonly) NSArray<NSString *> * _Nonnull slotNames;
- (void)getSlotWithName:(nonnull NSString *)name reply:(nonnull void (^)(TKSmartCardSlot * _Nullable))reply __attribute__((swift_name("getSlot(withName:reply:)")));
- (nullable TKSmartCardSlot *)slotNamed:(nonnull NSString *)name API_AVAILABLE(macos(10.13), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0));
- (void)createNFCSlotWithMessage:(NSString * _Nullable)message completion:(nonnull void (^)(TKSmartCardSlotNFCSession * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("createNFCSlot(message:completion:)"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos, visionos);
- (BOOL)isNFCSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos);
@end

enum __attribute__((enum_extensibility(open))) TKSmartCardSlotState : NSInteger;
typedef enum TKSmartCardSlotState TKSmartCardSlotState;

enum API_AVAILABLE(macos(10.10), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0)) TKSmartCardSlotState : NSInteger {
    TKSmartCardSlotStateMissing = 0,
    TKSmartCardSlotStateEmpty = 1,
    TKSmartCardSlotStateProbing = 2,
    TKSmartCardSlotStateMuteCard = 3,
    TKSmartCardSlotStateValidCard = 4
};
enum __attribute__((enum_extensibility(open))) TKSmartCardPINCharset : NSInteger;
typedef enum TKSmartCardPINCharset TKSmartCardPINCharset;

enum API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0)) TKSmartCardPINCharset : NSInteger {
    TKSmartCardPINCharsetNumeric = 0,
    TKSmartCardPINCharsetAlphanumeric = 1,
    TKSmartCardPINCharsetUpperAlphanumeric = 2
};
enum __attribute__((enum_extensibility(open))) TKSmartCardPINEncoding : NSInteger;
typedef enum TKSmartCardPINEncoding TKSmartCardPINEncoding;

enum API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0)) TKSmartCardPINEncoding : NSInteger {
    TKSmartCardPINEncodingBinary = 0,
    TKSmartCardPINEncodingASCII = 1,
    TKSmartCardPINEncodingBCD = 2
};
enum __attribute__((enum_extensibility(open))) TKSmartCardPINJustification : NSInteger;
typedef enum TKSmartCardPINJustification TKSmartCardPINJustification;

enum API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0)) TKSmartCardPINJustification : NSInteger {
    TKSmartCardPINJustificationLeft = 0,
    TKSmartCardPINJustificationRight = 1
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) TKSmartCardPINCompletion : NSUInteger;
typedef enum TKSmartCardPINCompletion TKSmartCardPINCompletion;

enum API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0)) TKSmartCardPINCompletion : NSUInteger {
    TKSmartCardPINCompletionMaxLength = (1L << 0),
    TKSmartCardPINCompletionKey = (1L << 1),
    TKSmartCardPINCompletionTimeout = (1L << 2)
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) TKSmartCardPINConfirmation : NSUInteger;
typedef enum TKSmartCardPINConfirmation TKSmartCardPINConfirmation;

enum API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0)) TKSmartCardPINConfirmation : NSUInteger {
    TKSmartCardPINConfirmationNone = 0,
    TKSmartCardPINConfirmationNew = (1L << 0),
    TKSmartCardPINConfirmationCurrent = (1L << 1)
};

API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCardPINFormat : NSObject
@property TKSmartCardPINCharset charset;
@property TKSmartCardPINEncoding encoding;
@property NSInteger minPINLength;
@property NSInteger maxPINLength;
@property NSInteger PINBlockByteLength;
@property TKSmartCardPINJustification PINJustification;
@property NSInteger PINBitOffset;
@property NSInteger PINLengthBitOffset;
@property NSInteger PINLengthBitSize;
@end

API_AVAILABLE(ios(9.0), macos(10.11), tvos(11.0), watchos(4.0), visionos(1.0))
@protocol TKSmartCardUserInteractionDelegate
@optional
- (void)characterEnteredInUserInteraction:(nonnull TKSmartCardUserInteraction *)interaction;
- (void)correctionKeyPressedInUserInteraction:(nonnull TKSmartCardUserInteraction *)interaction;
- (void)validationKeyPressedInUserInteraction:(nonnull TKSmartCardUserInteraction *)interaction;
- (void)invalidCharacterEnteredInUserInteraction:(nonnull TKSmartCardUserInteraction *)interaction;
- (void)oldPINRequestedInUserInteraction:(nonnull TKSmartCardUserInteraction *)interaction;
- (void)newPINRequestedInUserInteraction:(nonnull TKSmartCardUserInteraction *)interaction;
- (void)newPINConfirmationRequestedInUserInteraction:(nonnull TKSmartCardUserInteraction *)interaction;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCardUserInteraction : NSObject
@property (weak, nullable) id<TKSmartCardUserInteractionDelegate> delegate;
@property NSTimeInterval initialTimeout;
@property NSTimeInterval interactionTimeout;
- (void)runWithReply:(nonnull void (^)(BOOL, NSError * _Nullable))reply __attribute__((swift_async_error(zero_argument, 0)));
- (BOOL)cancel;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCardUserInteractionForPINOperation : TKSmartCardUserInteraction
@property TKSmartCardPINCompletion PINCompletion;
@property (nullable) NSArray<NSNumber *> *PINMessageIndices;
@property (null_resettable) NSLocale *locale;
@property UInt16 resultSW;
@property (nullable) NSData *resultData;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCardUserInteractionForSecurePINVerification : TKSmartCardUserInteractionForPINOperation
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCardUserInteractionForSecurePINChange : TKSmartCardUserInteractionForPINOperation
@property TKSmartCardPINConfirmation PINConfirmation;
@end

API_AVAILABLE(macos(10.10), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCardSlot : NSObject
@property (readonly) TKSmartCardSlotState state;
@property (readonly, nullable) TKSmartCardATR *ATR;
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) NSInteger maxInputLength;
@property (readonly, nonatomic) NSInteger maxOutputLength;
- (nullable TKSmartCard *)makeSmartCard;
@end

API_AVAILABLE(macos(10.10), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface TKSmartCard : NSObject
@property (readonly, nonatomic) TKSmartCardSlot * _Nonnull slot;
@property (readonly) BOOL valid;
@property TKSmartCardProtocol allowedProtocols;
@property (readonly) TKSmartCardProtocol currentProtocol;
@property BOOL sensitive;
@property (nullable) id context;
- (void)beginSessionWithReply:(nonnull void (^)(BOOL, NSError * _Nullable))reply __attribute__((swift_async_error(zero_argument, 0)));
- (void)transmitRequest:(nonnull NSData *)request reply:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))reply;
- (void)endSession;
- (nullable TKSmartCardUserInteractionForSecurePINVerification *)userInteractionForSecurePINVerificationWithPINFormat:(nonnull TKSmartCardPINFormat *)PINFormat APDU:(nonnull NSData *)APDU PINByteOffset:(NSInteger)PINByteOffset API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0));
- (nullable TKSmartCardUserInteractionForSecurePINChange *)userInteractionForSecurePINChangeWithPINFormat:(nonnull TKSmartCardPINFormat *)PINFormat APDU:(nonnull NSData *)APDU currentPINByteOffset:(NSInteger)currentPINByteOffset newPINByteOffset:(NSInteger)newPINByteOffset API_AVAILABLE(macos(10.11), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0));
@end

@interface TKSmartCard(APDULevelTransmit)
@property UInt8 cla API_AVAILABLE(ios(9.0), macos(10.10), tvos(11.0), watchos(4.0), visionos(1.0));
@property BOOL useExtendedLength API_AVAILABLE(ios(9.0), macos(10.10), tvos(11.0), watchos(4.0), visionos(1.0));
@property BOOL useCommandChaining API_AVAILABLE(ios(10.0), macos(10.12), tvos(11.0), watchos(4.0), visionos(1.0));
- (void)sendIns:(UInt8)ins p1:(UInt8)p1 p2:(UInt8)p2 data:(nullable NSData *)requestData le:(nullable NSNumber *)le reply:(nonnull void (^)(NSData * _Nullable __strong, UInt16, NSError * _Nullable))reply __attribute__((swift_private)) API_AVAILABLE(macos(10.10), ios(9.0), tvos(11.0), watchos(4.0), visionos(1.0));
- (BOOL)inSessionWithError:(NSError * _Nullable * _Nullable)error executeBlock:(nonnull BOOL (^)(NSError * _Nullable * _Nullable))block __attribute__((swift_private)) API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0), visionos(1.0));
- (nullable NSData *)sendIns:(UInt8)ins p1:(UInt8)p1 p2:(UInt8)p2 data:(nullable NSData *)requestData le:(nullable NSNumber *)le sw:(nonnull UInt16 *)sw error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private)) API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
