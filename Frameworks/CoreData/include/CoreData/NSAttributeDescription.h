#pragma once
#import <Foundation/NSArray.h>
#import <CoreData/NSPropertyDescription.h>

NS_ASSUME_NONNULL_BEGIN

@class NSEntityDescription;

/// The kind of value an attribute holds.
typedef NS_ENUM(NSUInteger, NSAttributeType) {
    /// No type set; only valid for transient attributes.
    NSUndefinedAttributeType NS_SWIFT_NAME(undefinedAttributeType) = 0,
    /// A 16-bit signed integer.
    NSInteger16AttributeType NS_SWIFT_NAME(integer16AttributeType) = 100,
    /// A 32-bit signed integer.
    NSInteger32AttributeType NS_SWIFT_NAME(integer32AttributeType) = 200,
    /// A 64-bit signed integer.
    NSInteger64AttributeType NS_SWIFT_NAME(integer64AttributeType) = 300,
    /// A decimal number.
    NSDecimalAttributeType NS_SWIFT_NAME(decimalAttributeType) = 400,
    /// A double-precision floating-point number.
    NSDoubleAttributeType NS_SWIFT_NAME(doubleAttributeType) = 500,
    /// A single-precision floating-point number.
    NSFloatAttributeType NS_SWIFT_NAME(floatAttributeType) = 600,
    /// A string.
    NSStringAttributeType NS_SWIFT_NAME(stringAttributeType) = 700,
    /// A Boolean.
    NSBooleanAttributeType NS_SWIFT_NAME(booleanAttributeType) = 800,
    /// A date.
    NSDateAttributeType NS_SWIFT_NAME(dateAttributeType) = 900,
    /// Raw bytes.
    NSBinaryDataAttributeType NS_SWIFT_NAME(binaryDataAttributeType) = 1000,
    /// A UUID.
    NSUUIDAttributeType NS_SWIFT_NAME(UUIDAttributeType) API_AVAILABLE(macosx(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1100,
    /// A URL.
    NSURIAttributeType NS_SWIFT_NAME(URIAttributeType) API_AVAILABLE(macosx(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 1200,
    /// An object stored through a value transformer.
    NSTransformableAttributeType NS_SWIFT_NAME(transformableAttributeType) API_AVAILABLE(macosx(10.5), ios(3.0)) = 1800,
    /// A managed object ID.
    NSObjectIDAttributeType NS_SWIFT_NAME(objectIDAttributeType) API_AVAILABLE(macosx(10.6), ios(3.0)) = 2000,
    /// A group of attributes stored together as one value.
    NSCompositeAttributeType NS_SWIFT_NAME(compositeAttributeType) API_AVAILABLE(macosx(14.0), ios(17.0), tvos(17.0), watchos(10.0)) = 2100
 };

/// Describes one attribute of an entity: its name, value type, default and storage options.
API_AVAILABLE(macosx(10.4),ios(3.0))
@interface NSAttributeDescription : NSPropertyDescription {
}

/// The kind of value the attribute holds.
@property () NSAttributeType attributeType;

/// The name of the class of the attribute's values.
@property (nullable, copy) NSString *attributeValueClassName;

/// The value a new object starts with for this attribute.
@property (nullable, retain) id defaultValue;

/// A hash identifying the attribute's version, used to match model versions.
@property (readonly, copy) NSData *versionHash API_AVAILABLE(macosx(10.5),ios(3.0));

/// The name of the value transformer used for a transformable attribute.
@property (nullable, copy) NSString *valueTransformerName API_AVAILABLE(macosx(10.5),ios(3.0));

/// Whether large binary values may be kept outside the store's main file.
@property () BOOL allowsExternalBinaryDataStorage API_AVAILABLE(macosx(10.7),ios(5.0));

/// Whether persistent history keeps the attribute's value when the object is deleted.
@property () BOOL preservesValueInHistoryOnDeletion API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));

/// Whether the attribute's value is encrypted when synced through CloudKit.
@property () BOOL allowsCloudEncryption API_AVAILABLE(macosx(12.0),ios(15.0),tvos(15.0),watchos(8.0));

@end

NS_ASSUME_NONNULL_END
