/* Property lists as data. See NSPropertyListSerialization in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_PROPERTYLIST_H
#define _SYSROOT_NS_PROPERTYLIST_H

#include <CoreFoundation/CFPropertyList.h>
#include <Foundation/NSObject.h>

@class NSData, NSError, NSString;

NS_ASSUME_NONNULL_BEGIN

/* Whether what is read may be changed: none of it, the arrays and
 * dictionaries, or the strings and data too. */
typedef NS_OPTIONS(NSUInteger, NSPropertyListMutabilityOptions) {
    NSPropertyListImmutable = kCFPropertyListImmutable,
    NSPropertyListMutableContainers = kCFPropertyListMutableContainers,
    NSPropertyListMutableContainersAndLeaves = kCFPropertyListMutableContainersAndLeaves
} NS_SWIFT_NAME(PropertyListSerialization.MutabilityOptions);
typedef NSPropertyListMutabilityOptions NSPropertyListReadOptions NS_SWIFT_NAME(PropertyListSerialization.ReadOptions);
typedef NSUInteger NSPropertyListWriteOptions NS_SWIFT_NAME(PropertyListSerialization.WriteOptions);

/* The formats: OpenStep's text, which can only be read, XML and binary. */
typedef NS_ENUM(NSUInteger, NSPropertyListFormat) {
    NSPropertyListOpenStepFormat NS_SWIFT_NAME(openStep) = kCFPropertyListOpenStepFormat,
    NSPropertyListXMLFormat_v1_0 NS_SWIFT_NAME(xml) = kCFPropertyListXMLFormat_v1_0,
    NSPropertyListBinaryFormat_v1_0 NS_SWIFT_NAME(binary) = kCFPropertyListBinaryFormat_v1_0
} NS_SWIFT_NAME(PropertyListSerialization.PropertyListFormat);

FOUNDATION_EXPORT NS_SWIFT_NAME(PropertyListSerialization)
@interface NSPropertyListSerialization : NSObject
+ (BOOL)propertyList:(id)propertyList isValidForFormat:(NSPropertyListFormat)format;
+ (nullable NSData *)dataWithPropertyList:(id)propertyList
                                   format:(NSPropertyListFormat)format
                                  options:(NSPropertyListWriteOptions)options
                                    error:(NSError **)error NS_SWIFT_NAME(data(fromPropertyList:format:options:));
+ (nullable id)propertyListWithData:(NSData *)data
                            options:(NSPropertyListReadOptions)options
                             format:(nullable NSPropertyListFormat *)format
                              error:(NSError **)error NS_SWIFT_NAME(propertyList(from:options:format:));
@end

NS_ASSUME_NONNULL_END

#endif
