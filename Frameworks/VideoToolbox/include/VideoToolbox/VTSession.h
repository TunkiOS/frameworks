#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <VideoToolbox/VTErrors.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)

/// Any VideoToolbox session that has properties.
typedef CM_BRIDGED_TYPE(id) CFTypeRef VTSessionRef;

/// Copies a dictionary that describes each property the session has, by key. The caller releases it.
VT_EXPORT OSStatus VTSessionCopySupportedPropertyDictionary(
    CM_NONNULL VTSessionRef session,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CFDictionaryRef *CM_NONNULL supportedPropertyDictionaryOut)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_ENABLED
CM_ASSUME_NONNULL_BEGIN
/// In a property's description, a string: the kind of value it takes.
VT_EXPORT const CFStringRef kVTPropertyTypeKey
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The value is one from a list.
VT_EXPORT const CFStringRef kVTPropertyType_Enumeration
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The value is a boolean.
VT_EXPORT const CFStringRef kVTPropertyType_Boolean
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The value is a number.
VT_EXPORT const CFStringRef kVTPropertyType_Number
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// In a property's description, a string: whether it can be set.
VT_EXPORT const CFStringRef kVTPropertyReadWriteStatusKey
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The property can only be read.
VT_EXPORT const CFStringRef kVTPropertyReadWriteStatus_ReadOnly
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The property can be read and set.
VT_EXPORT const CFStringRef kVTPropertyReadWriteStatus_ReadWrite
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// In a property's description, a boolean: whether to save it with the session's settings.
VT_EXPORT const CFStringRef kVTPropertyShouldBeSerializedKey
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// In a property's description: the least value it takes.
VT_EXPORT const CFStringRef kVTPropertySupportedValueMinimumKey
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// In a property's description: the greatest value it takes.
VT_EXPORT const CFStringRef kVTPropertySupportedValueMaximumKey
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// In a property's description, an array: the values it takes.
VT_EXPORT const CFStringRef kVTPropertySupportedValueListKey
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// In a property's description, a string: an explanation for developers.
VT_EXPORT const CFStringRef kVTPropertyDocumentationKey
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CM_ASSUME_NONNULL_END

/// Sets a property, or returns it to its default for NULL.
VT_EXPORT OSStatus VTSessionSetProperty(
    CM_NONNULL VTSessionRef session,
    CM_NONNULL CFStringRef propertyKey,
    CM_NULLABLE CFTypeRef propertyValue)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_DISABLED

/// Copies a property's value into the object pointer at `propertyValueOut`. The caller releases it.
VT_EXPORT OSStatus VTSessionCopyProperty(
    CM_NONNULL VTSessionRef session,
    CM_NONNULL CFStringRef propertyKey,
    CM_NULLABLE CFAllocatorRef allocator,
    void *CM_NULLABLE propertyValueOut)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_ENABLED

/// Sets several properties, from a dictionary of values by key.
VT_EXPORT OSStatus VTSessionSetProperties(
    CM_NONNULL VTSessionRef session,
    CM_NONNULL CFDictionaryRef propertyDictionary)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_DISABLED

/// Copies the properties worth saving, to set on another session later. The caller releases them.
VT_EXPORT OSStatus VTSessionCopySerializableProperties(
    CM_NONNULL VTSessionRef session,
    CM_NULLABLE CFAllocatorRef allocator,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CFDictionaryRef *CM_NONNULL dictionaryOut)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
#pragma pack(pop)
CF_EXTERN_C_END
