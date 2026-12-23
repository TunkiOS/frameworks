#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UTDefines.h>
#import <UniformTypeIdentifiers/UTTagClass.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What kind of data something is.
__attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) NS_SWIFT_SENDABLE API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0))
@interface UTType : NSObject <NSCopying, NSSecureCoding>
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable)) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// The name that tells it from all other types, such as public.png.
@property (readonly) NSString * _Nonnull identifier;
/// The usual extension of its files, or nil.
@property (readonly, nullable) NSString *preferredFilenameExtension;
/// Its usual MIME type, or nil.
@property (readonly, nullable) NSString *preferredMIMEType;
/// What to call it in front of the user, or nil.
@property (readonly, nullable) NSString *localizedDescription;
/// Its version, or nil.
@property (readonly, nullable) NSNumber *version;
/// A page that describes it, or nil.
@property (readonly, nullable) NSURL *referenceURL;
/// Whether it was made up for a tag that no known type has.
@property (readonly, getter=isDynamic) BOOL dynamic;
/// Whether an app or the system has declared it.
@property (readonly, getter=isDeclared) BOOL declared;
/// Whether it belongs to everybody, so its name starts with "public.".
@property (readonly, getter=isPublicType) BOOL publicType;
@end

/// Finding a type by its name, extension or MIME type.
@interface UTType(Identifiers)
/// The type with a name, or nil if nobody declares it.
+ (nullable instancetype)typeWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// The type with a name, which can be one that nobody declares.
+ (nullable instancetype)typeWithIdentifier:(nonnull NSString *)identifier allowUndeclared:(BOOL)allowUndeclared API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0), macCatalyst(14.0));
/// The type of data with an extension.
+ (nullable instancetype)typeWithFilenameExtension:(nonnull NSString *)filenameExtension API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// The type with an extension that is also a kind of another type.
+ (nullable instancetype)typeWithFilenameExtension:(nonnull NSString *)filenameExtension conformingToType:(nonnull UTType *)supertype API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// The type of data with a MIME type.
+ (nullable instancetype)typeWithMIMEType:(nonnull NSString *)mimeType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// The type with a MIME type that is also a kind of another type.
+ (nullable instancetype)typeWithMIMEType:(nonnull NSString *)mimeType conformingToType:(nonnull UTType *)supertype API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

/// Which types are kinds of others.
@interface UTType(Conformance)
/// Whether it is the other type, or a kind of it.
- (BOOL)conformsToType:(nonnull UTType *)type API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// Whether the other type is a kind of it. A type isn't above itself.
- (BOOL)isSupertypeOfType:(nonnull UTType *)type API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// Whether it is a kind of the other type. A type isn't below itself.
- (BOOL)isSubtypeOfType:(nonnull UTType *)type API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// All types that it is a kind of, near and far.
@property (readonly) NSSet<UTType *> * _Nonnull supertypes;
@end

/// Finding a type by a tag of any class.
@interface UTType(Tags)
/// The best type for a tag, or nil.
+ (nullable instancetype)typeWithTag:(nonnull NSString *)tag tagClass:(nonnull NSString *)tagClass conformingToType:(nullable UTType *)supertype API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

/// All types of a tag, and all tags of a type.
@interface UTType(UTTagSpecification)
/// All types for a tag, best first.
+ (nonnull NSArray<UTType *> *)typesWithTag:(nonnull NSString *)tag tagClass:(nonnull NSString *)tagClass conformingToType:(nullable UTType *)supertype API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// Its tags, by their class.
@property (readonly) NSDictionary<NSString *,NSArray<NSString *> *> * _Nonnull tags;
@end

/// Types that the program itself declares.
@interface UTType(LocalConstants)
/// A type that the program owns and exports.
+ (nonnull UTType *)exportedTypeWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// A type that the program owns and exports, of a certain kind.
+ (nonnull UTType *)exportedTypeWithIdentifier:(nonnull NSString *)identifier conformingToType:(nonnull UTType *)parentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// A type of somebody else that the program knows about.
+ (nonnull UTType *)importedTypeWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// A type of somebody else that the program knows about, of a certain kind.
+ (nonnull UTType *)importedTypeWithIdentifier:(nonnull NSString *)identifier conformingToType:(nonnull UTType *)parentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

#ifdef __cplusplus
}
#endif
