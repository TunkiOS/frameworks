/* A value of an Apple event, or the event. See NSAppleEventDescriptor in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_APPLEEVENTDESCRIPTOR_H
#define _SYSROOT_NS_APPLEEVENTDESCRIPTOR_H

#include <Foundation/NSDate.h>
#include <Foundation/NSObject.h>
#include <MacTypes.h>
#include <sys/types.h>

@class NSData, NSError, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

/* The four-character codes and numbers of the Apple Event Manager. Its own
 * headers say the same; they are above this framework, and only they
 * say what is in an AEDesc. */
typedef ResType DescType;
typedef FourCharCode AEKeyword;
typedef FourCharCode AEEventClass;
typedef FourCharCode AEEventID;
typedef SInt16 AEReturnID;
typedef SInt32 AETransactionID;
typedef struct AEDesc AEDesc;

/* How an event is sent: what becomes of the answer, whether the other app
 * may ask the person, and the rest. */
typedef NS_OPTIONS(NSUInteger, NSAppleEventSendOptions) {
    NSAppleEventSendNoReply = 1,
    NSAppleEventSendQueueReply = 2,
    NSAppleEventSendWaitForReply = 3,
    NSAppleEventSendNeverInteract = 0x10,
    NSAppleEventSendCanInteract = 0x20,
    NSAppleEventSendAlwaysInteract = 0x30,
    NSAppleEventSendCanSwitchLayer = 0x40,
    NSAppleEventSendDontRecord = 0x1000,
    NSAppleEventSendDontExecute = 0x2000,
    NSAppleEventSendDontAnnotate = 0x10000,
    NSAppleEventSendDefaultOptions = NSAppleEventSendWaitForReply | NSAppleEventSendCanInteract
} NS_SWIFT_NAME(NSAppleEventDescriptor.SendOptions);

FOUNDATION_EXPORT
@interface NSAppleEventDescriptor : NSObject <NSCopying, NSSecureCoding>

/* One value. */
+ (NSAppleEventDescriptor *)nullDescriptor;
+ (NSAppleEventDescriptor *)descriptorWithBoolean:(Boolean)value;
+ (NSAppleEventDescriptor *)descriptorWithEnumCode:(OSType)value;
+ (NSAppleEventDescriptor *)descriptorWithInt32:(SInt32)value;
+ (NSAppleEventDescriptor *)descriptorWithDouble:(double)value;
+ (NSAppleEventDescriptor *)descriptorWithTypeCode:(OSType)value;
+ (NSAppleEventDescriptor *)descriptorWithString:(NSString *)value;
+ (NSAppleEventDescriptor *)descriptorWithDate:(NSDate *)value;
+ (NSAppleEventDescriptor *)descriptorWithFileURL:(NSURL *)value;
+ (nullable NSAppleEventDescriptor *)descriptorWithDescriptorType:(DescType)type
                                                             bytes:(nullable const void *)bytes
                                                            length:(NSUInteger)length;
+ (nullable NSAppleEventDescriptor *)descriptorWithDescriptorType:(DescType)type data:(nullable NSData *)data;
- (nullable instancetype)initWithDescriptorType:(DescType)type bytes:(nullable const void *)bytes length:(NSUInteger)length;
- (nullable instancetype)initWithDescriptorType:(DescType)type data:(nullable NSData *)data;

/* One of the Apple Event Manager's, which the object then owns, and back. */
- (instancetype)initWithAEDescNoCopy:(const AEDesc *)descriptor NS_DESIGNATED_INITIALIZER;
@property (nullable, readonly) const AEDesc *aeDesc NS_RETURNS_INNER_POINTER;

/* An app to send to. */
+ (NSAppleEventDescriptor *)currentProcessDescriptor;
+ (NSAppleEventDescriptor *)descriptorWithProcessIdentifier:(pid_t)process;
+ (NSAppleEventDescriptor *)descriptorWithBundleIdentifier:(NSString *)identifier;
+ (NSAppleEventDescriptor *)descriptorWithApplicationURL:(NSURL *)url;

/* The value, turned into the kind asked for if it can be. */
@property (readonly) DescType descriptorType;
@property (readonly, copy) NSData *data;
@property (readonly) Boolean booleanValue;
@property (readonly) OSType enumCodeValue;
@property (readonly) SInt32 int32Value;
@property (readonly) double doubleValue;
@property (readonly) OSType typeCodeValue;
@property (nullable, readonly, copy) NSString *stringValue;
@property (nullable, readonly, copy) NSDate *dateValue;
@property (nullable, readonly, copy) NSURL *fileURLValue;
- (nullable NSAppleEventDescriptor *)coerceToDescriptorType:(DescType)type;

/* A list, numbered from 1, */
+ (NSAppleEventDescriptor *)listDescriptor;
- (instancetype)initListDescriptor;
@property (readonly) NSInteger numberOfItems;
- (nullable NSAppleEventDescriptor *)descriptorAtIndex:(NSInteger)index;
- (void)insertDescriptor:(NSAppleEventDescriptor *)descriptor atIndex:(NSInteger)index;
- (void)removeDescriptorAtIndex:(NSInteger)index;

/* or a record, by keyword. */
+ (NSAppleEventDescriptor *)recordDescriptor;
- (instancetype)initRecordDescriptor;
@property (readonly) BOOL isRecordDescriptor;
- (nullable NSAppleEventDescriptor *)descriptorForKeyword:(AEKeyword)keyword;
- (void)setDescriptor:(NSAppleEventDescriptor *)descriptor forKeyword:(AEKeyword)keyword;
- (void)removeDescriptorWithKeyword:(AEKeyword)keyword;
- (AEKeyword)keywordForDescriptorAtIndex:(NSInteger)index;

/* An event has parameters, which are its content, and attributes, which are
 * about it. */
@property (readonly) AEEventClass eventClass;
@property (readonly) AEEventID eventID;
@property (readonly) AEReturnID returnID;
@property (readonly) AETransactionID transactionID;
- (nullable NSAppleEventDescriptor *)paramDescriptorForKeyword:(AEKeyword)keyword;
- (void)setParamDescriptor:(NSAppleEventDescriptor *)descriptor forKeyword:(AEKeyword)keyword;
- (void)removeParamDescriptorWithKeyword:(AEKeyword)keyword;
- (nullable NSAppleEventDescriptor *)attributeDescriptorForKeyword:(AEKeyword)keyword;
- (void)setAttributeDescriptor:(NSAppleEventDescriptor *)descriptor forKeyword:(AEKeyword)keyword;
- (nullable NSAppleEventDescriptor *)sendEventWithOptions:(NSAppleEventSendOptions)options
                                                  timeout:(NSTimeInterval)seconds
                                                    error:(NSError **)error;

@end

NS_ASSUME_NONNULL_END

#endif
