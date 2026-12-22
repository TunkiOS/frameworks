// Placeholder bodies for what UniformTypeIdentifiers declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "UniformTypeIdentifiers: %s is not implemented\n", name);
    abort();
}


@implementation UTType
+ (nullable instancetype)typeWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
+ (nullable instancetype)typeWithIdentifier:(nonnull NSString *)identifier allowUndeclared:(BOOL)allowUndeclared { Stop(__func__); }
+ (nullable instancetype)typeWithFilenameExtension:(nonnull NSString *)filenameExtension { Stop(__func__); }
+ (nullable instancetype)typeWithFilenameExtension:(nonnull NSString *)filenameExtension conformingToType:(nonnull UTType *)supertype { Stop(__func__); }
+ (nullable instancetype)typeWithMIMEType:(nonnull NSString *)mimeType { Stop(__func__); }
+ (nullable instancetype)typeWithMIMEType:(nonnull NSString *)mimeType conformingToType:(nonnull UTType *)supertype { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)preferredFilenameExtension { Stop(__func__); }
- (NSString *)preferredMIMEType { Stop(__func__); }
- (NSString *)localizedDescription { Stop(__func__); }
- (NSNumber *)version { Stop(__func__); }
- (NSURL *)referenceURL { Stop(__func__); }
- (BOOL)isDynamic { Stop(__func__); }
- (BOOL)isDeclared { Stop(__func__); }
- (BOOL)isPublicType { Stop(__func__); }
- (BOOL)conformsToType:(nonnull UTType *)type { Stop(__func__); }
- (BOOL)isSupertypeOfType:(nonnull UTType *)type { Stop(__func__); }
- (BOOL)isSubtypeOfType:(nonnull UTType *)type { Stop(__func__); }
- (NSSet<UTType *> *)supertypes { Stop(__func__); }
+ (nullable instancetype)typeWithTag:(nonnull NSString *)tag tagClass:(nonnull NSString *)tagClass conformingToType:(nullable UTType *)supertype { Stop(__func__); }
+ (nonnull NSArray<UTType *> *)typesWithTag:(nonnull NSString *)tag tagClass:(nonnull NSString *)tagClass conformingToType:(nullable UTType *)supertype { Stop(__func__); }
- (NSDictionary<NSString *,NSArray<NSString *> *> *)tags { Stop(__func__); }
+ (nonnull UTType *)exportedTypeWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
+ (nonnull UTType *)exportedTypeWithIdentifier:(nonnull NSString *)identifier conformingToType:(nonnull UTType *)parentType { Stop(__func__); }
+ (nonnull UTType *)importedTypeWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
+ (nonnull UTType *)importedTypeWithIdentifier:(nonnull NSString *)identifier conformingToType:(nonnull UTType *)parentType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NSItemProvider (UniformTypeIdentifiersPlaceholders)
- (nonnull instancetype)initWithContentsOfURL:(nonnull NSURL *)fileURL contentType:(UTType * _Nullable)contentType openInPlace:(BOOL)openInPlace coordinated:(BOOL)coordinated visibility:(NSItemProviderRepresentationVisibility)visibility { Stop(__func__); }
- (void)registerDataRepresentationForContentType:(nonnull UTType *)contentType visibility:(NSItemProviderRepresentationVisibility)visibility loadHandler:(nonnull NSProgress * _Nullable (^)(void (^ _Nonnull)(NSData * _Nullable __strong, NSError * _Nullable)))loadHandler { Stop(__func__); }
- (void)registerFileRepresentationForContentType:(nonnull UTType *)contentType visibility:(NSItemProviderRepresentationVisibility)visibility openInPlace:(BOOL)openInPlace loadHandler:(nonnull NSProgress * _Nullable (^)(void (^ _Nonnull)(NSURL * _Nullable __strong, BOOL, NSError * _Nullable)))loadHandler { Stop(__func__); }
- (NSArray<UTType *> *)registeredContentTypes { Stop(__func__); }
- (NSArray<UTType *> *)registeredContentTypesForOpenInPlace { Stop(__func__); }
- (nonnull NSArray<UTType *> *)registeredContentTypesConformingToContentType:(nonnull UTType *)contentType { Stop(__func__); }
- (nonnull NSProgress *)loadDataRepresentationForContentType:(nonnull UTType *)contentType completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSProgress *)loadFileRepresentationForContentType:(nonnull UTType *)contentType openInPlace:(BOOL)openInPlace completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, BOOL, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation NSString (UniformTypeIdentifiersPlaceholders)
- (nonnull NSString *)stringByAppendingPathComponent:(nonnull NSString *)partialName conformingToType:(nonnull UTType *)contentType { Stop(__func__); }
- (nonnull NSString *)stringByAppendingPathExtensionForType:(nonnull UTType *)contentType { Stop(__func__); }
@end

@implementation NSURL (UniformTypeIdentifiersPlaceholders)
- (nonnull NSURL *)URLByAppendingPathComponent:(nonnull NSString *)partialName conformingToType:(nonnull UTType *)contentType { Stop(__func__); }
- (nonnull NSURL *)URLByAppendingPathExtensionForType:(nonnull UTType *)contentType { Stop(__func__); }
@end
