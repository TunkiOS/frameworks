#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UTDefines.h>
#import <UniformTypeIdentifiers/UTTagClass.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0))
@interface UTType : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable)) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@property (readonly) NSString * _Nonnull identifier;
@property (readonly, nullable) NSString *preferredFilenameExtension;
@property (readonly, nullable) NSString *preferredMIMEType;
@property (readonly, nullable) NSString *localizedDescription;
@property (readonly, nullable) NSNumber *version;
@property (readonly, nullable) NSURL *referenceURL;
@property (readonly, getter=isDynamic) BOOL dynamic;
@property (readonly, getter=isDeclared) BOOL declared;
@property (readonly, getter=isPublicType) BOOL publicType;
@end

@interface UTType(Identifiers)
+ (nullable instancetype)typeWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
+ (nullable instancetype)typeWithIdentifier:(nonnull NSString *)identifier allowUndeclared:(BOOL)allowUndeclared API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0), macCatalyst(14.0));
+ (nullable instancetype)typeWithFilenameExtension:(nonnull NSString *)filenameExtension API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
+ (nullable instancetype)typeWithFilenameExtension:(nonnull NSString *)filenameExtension conformingToType:(nonnull UTType *)supertype API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
+ (nullable instancetype)typeWithMIMEType:(nonnull NSString *)mimeType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
+ (nullable instancetype)typeWithMIMEType:(nonnull NSString *)mimeType conformingToType:(nonnull UTType *)supertype API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

@interface UTType(Conformance)
- (BOOL)conformsToType:(nonnull UTType *)type API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
- (BOOL)isSupertypeOfType:(nonnull UTType *)type API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
- (BOOL)isSubtypeOfType:(nonnull UTType *)type API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@property (readonly) NSSet<UTType *> * _Nonnull supertypes;
@end

@interface UTType(Tags)
+ (nullable instancetype)typeWithTag:(nonnull NSString *)tag tagClass:(nonnull NSString *)tagClass conformingToType:(nullable UTType *)supertype API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

@interface UTType(UTTagSpecification)
+ (nonnull NSArray<UTType *> *)typesWithTag:(nonnull NSString *)tag tagClass:(nonnull NSString *)tagClass conformingToType:(nullable UTType *)supertype API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@property (readonly) NSDictionary<NSString *,NSArray<NSString *> *> * _Nonnull tags;
@end

@interface UTType(LocalConstants)
+ (nonnull UTType *)exportedTypeWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
+ (nonnull UTType *)exportedTypeWithIdentifier:(nonnull NSString *)identifier conformingToType:(nonnull UTType *)parentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
+ (nonnull UTType *)importedTypeWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
+ (nonnull UTType *)importedTypeWithIdentifier:(nonnull NSString *)identifier conformingToType:(nonnull UTType *)parentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

#ifdef __cplusplus
}
#endif
