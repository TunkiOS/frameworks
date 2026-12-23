#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CoreImageDefines.h>
#include <CoreImage/CIFilterConstructor.h>

@class NSURL;
@class NSDictionary<__covariant KeyType, __covariant ObjectType>;
@class CIFilter;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
/// The key of an input, in what `exportedKeys` tells about it.
__attribute__((visibility("default"))) extern NSString *const kCIFilterGeneratorExportedKey API_AVAILABLE(macos(10.5));
/// The object that has the input.
__attribute__((visibility("default"))) extern NSString *const kCIFilterGeneratorExportedKeyTargetObject API_AVAILABLE(macos(10.5));
/// The name of the input outside.
__attribute__((visibility("default"))) extern NSString *const kCIFilterGeneratorExportedKeyName API_AVAILABLE(macos(10.5));

/// Joins filters into a new one.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface CIFilterGenerator : NSObject <NSSecureCoding, NSCopying, CIFilterConstructor> {
@private
    struct CIFilterGeneratorStruct *_filterGeneratorStruct;
}
/// A new, empty generator.
+ (nonnull CIFilterGenerator *)filterGenerator;
/// A new generator from a file that one wrote, or nil.
+ (nullable CIFilterGenerator *)filterGeneratorWithContentsOfURL:(nonnull NSURL *)aURL;
/// Reads a file that a generator wrote, or returns nil.
- (nullable id)initWithContentsOfURL:(nonnull NSURL *)aURL;
/// Passes a value of one object to an input of another.
- (void)connectObject:(nonnull id)sourceObject withKey:(nullable NSString *)sourceKey toObject:(nonnull id)targetObject withKey:(nonnull NSString *)targetKey;
/// Ends such a connection.
- (void)disconnectObject:(nonnull id)sourceObject withKey:(nonnull NSString *)sourceKey toObject:(nonnull id)targetObject withKey:(nonnull NSString *)targetKey;
/// Offers a value of an object outside, under a name.
- (void)exportKey:(nonnull NSString *)key fromObject:(nonnull id)targetObject withName:(nullable NSString *)exportedKeyName;
/// Stops offering it.
- (void)removeExportedKey:(nonnull NSString *)exportedKeyName;
/// What is offered outside, by name.
@property (readonly, nonatomic) NSDictionary * _Nonnull exportedKeys;
/// Says more about something offered.
- (void)setAttributes:(nonnull NSDictionary *)attributes forExportedKey:(nonnull NSString *)key;
/// What the filter tells about itself.
@property (retain, nonatomic) NSDictionary * _Nonnull classAttributes;
/// A new filter, with copies of the ones that were joined.
- (nonnull CIFilter *)filter;
/// Makes the filter known by a name.
- (void)registerFilterName:(nonnull NSString *)name;
/// Writes the generator to a file.
- (BOOL)writeToURL:(nonnull NSURL *)aURL atomically:(BOOL)flag;
@end

#endif

#ifdef __cplusplus
}
#endif
