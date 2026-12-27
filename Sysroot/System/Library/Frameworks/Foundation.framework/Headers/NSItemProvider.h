/* Something dragged, pasted or shared, in every form it can be had in. See
 * NSItemProvider in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_ITEMPROVIDER_H
#define _SYSROOT_NS_ITEMPROVIDER_H

#include <Foundation/NSError.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>
#include <Foundation/NSURL.h>

@class NSArray<ObjectType>, NSData, NSDictionary, NSProgress;

NS_ASSUME_NONNULL_BEGIN

/* Who may see a form: anyone, apps of the same developer, apps that share a
 * group (macOS), or the app that made it. */
typedef NS_ENUM(NSInteger, NSItemProviderRepresentationVisibility) {
    NSItemProviderRepresentationVisibilityAll = 0,
    NSItemProviderRepresentationVisibilityTeam = 1,
    NSItemProviderRepresentationVisibilityGroup = 2,
    NSItemProviderRepresentationVisibilityOwnProcess = 3
};

typedef NS_OPTIONS(NSInteger, NSItemProviderFileOptions) {
    /* The file may be read where it is, without a copy. */
    NSItemProviderFileOptionOpenInPlace = 1
};

/* What can turn itself into data of one type or another, */
@protocol NSItemProviderWriting <NSObject>

@property (class, readonly, copy) NSArray<NSString *> *writableTypeIdentifiersForItemProvider;
- (nullable NSProgress *)loadDataWithTypeIdentifier:(NSString *)type
                   forItemProviderCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable data, NSError *_Nullable error))done;

@optional
/* An object's own list goes before its class's. */
@property (readonly, copy) NSArray<NSString *> *writableTypeIdentifiersForItemProvider;
+ (NSItemProviderRepresentationVisibility)itemProviderVisibilityForRepresentationWithTypeIdentifier:(NSString *)type;
- (NSItemProviderRepresentationVisibility)itemProviderVisibilityForRepresentationWithTypeIdentifier:(NSString *)type;

@end

/* and what can be made from it. */
@protocol NSItemProviderReading <NSObject>

@property (class, readonly, copy) NSArray<NSString *> *readableTypeIdentifiersForItemProvider;
+ (nullable instancetype)objectWithItemProviderData:(NSData *)data typeIdentifier:(NSString *)type error:(NSError **)error;

@end

/* Text and addresses are both. */
@interface NSString (NSItemProvider) <NSItemProviderReading, NSItemProviderWriting>
@end
@interface NSURL (NSItemProvider) <NSItemProviderReading, NSItemProviderWriting>
@end

/* What a coerced item is given to, and what gives one of the class asked
 * for. */
typedef void (NS_SWIFT_SENDABLE ^NSItemProviderCompletionHandler)(__kindof id<NSSecureCoding> _Nullable item, NSError *_Null_unspecified error)
    NS_SWIFT_NAME(NSItemProvider.CompletionHandler);
typedef void (NS_SWIFT_SENDABLE ^NSItemProviderLoadHandler)(NSItemProviderCompletionHandler _Null_unspecified done,
                                                            Class _Null_unspecified expected,
                                                            NSDictionary *_Null_unspecified options)
    NS_SWIFT_NAME(NSItemProvider.LoadHandler);

FOUNDATION_EXPORT
@interface NSItemProvider : NSObject <NSCopying>

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/* Offering: data, a file, or an object that writes itself. The best form
 * comes first; each is made only when it is asked for. */
- (instancetype)initWithObject:(id<NSItemProviderWriting>)object;
- (void)registerDataRepresentationForTypeIdentifier:(NSString *)type
                                         visibility:(NSItemProviderRepresentationVisibility)visibility
                                        loadHandler:(NSProgress *_Nullable (NS_SWIFT_SENDABLE ^)(void (NS_SWIFT_SENDABLE ^done)(NSData *_Nullable data, NSError *_Nullable error)))load;
- (void)registerFileRepresentationForTypeIdentifier:(NSString *)type
                                        fileOptions:(NSItemProviderFileOptions)options
                                         visibility:(NSItemProviderRepresentationVisibility)visibility
                                        loadHandler:(NSProgress *_Nullable (NS_SWIFT_SENDABLE ^)(void (NS_SWIFT_SENDABLE ^done)(NSURL *_Nullable file, BOOL coordinated, NSError *_Nullable error)))load;
- (void)registerObject:(id<NSItemProviderWriting>)object visibility:(NSItemProviderRepresentationVisibility)visibility;
- (void)registerObjectOfClass:(Class<NSItemProviderWriting>)type
                   visibility:(NSItemProviderRepresentationVisibility)visibility
                  loadHandler:(NSProgress *_Nullable (NS_SWIFT_SENDABLE ^)(void (NS_SWIFT_SENDABLE ^done)(__kindof id<NSItemProviderWriting> _Nullable object, NSError *_Nullable error)))load;

/* What is on offer. */
@property (readonly, copy) NSArray<NSString *> *registeredTypeIdentifiers;
- (NSArray<NSString *> *)registeredTypeIdentifiersWithFileOptions:(NSItemProviderFileOptions)options;
- (BOOL)hasItemConformingToTypeIdentifier:(NSString *)type NS_SWIFT_NAME(hasItemConformingToTypeIdentifier(_:));
- (BOOL)hasRepresentationConformingToTypeIdentifier:(NSString *)type fileOptions:(NSItemProviderFileOptions)options;
- (BOOL)canLoadObjectOfClass:(Class<NSItemProviderReading>)type;

/* Taking it. A copied file is deleted when the handler returns. */
- (NSProgress *)loadDataRepresentationForTypeIdentifier:(NSString *)type
                                      completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable data, NSError *_Nullable error))done;
- (NSProgress *)loadFileRepresentationForTypeIdentifier:(NSString *)type
                                      completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURL *_Nullable file, NSError *_Nullable error))done;
- (NSProgress *)loadInPlaceFileRepresentationForTypeIdentifier:(NSString *)type
                                             completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURL *_Nullable file, BOOL inPlace, NSError *_Nullable error))done;
- (NSProgress *)loadObjectOfClass:(Class<NSItemProviderReading>)type
                completionHandler:(void (NS_SWIFT_SENDABLE ^)(__kindof id<NSItemProviderReading> _Nullable object, NSError *_Nullable error))done;

/* A name for the file, if it becomes one. */
@property (nullable, copy) NSString *suggestedName;

/* The older way, with items that are coerced to what the handler takes. */
- (instancetype)initWithItem:(nullable id<NSSecureCoding>)item typeIdentifier:(nullable NSString *)type NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithContentsOfURL:(null_unspecified NSURL *)file;
- (void)registerItemForTypeIdentifier:(NSString *)type loadHandler:(NSItemProviderLoadHandler)load;
- (void)loadItemForTypeIdentifier:(NSString *)type
                          options:(nullable NSDictionary *)options
                completionHandler:(nullable NSItemProviderCompletionHandler)done;

@end

/* A small picture of the item, and the size asked for in the options. */
@interface NSItemProvider (NSPreviewSupport)
@property (nullable, copy) NSItemProviderLoadHandler previewImageHandler;
- (void)loadPreviewImageWithOptions:(null_unspecified NSDictionary *)options
                  completionHandler:(null_unspecified NSItemProviderCompletionHandler)done;
@end
FOUNDATION_EXPORT NSString *const NSItemProviderPreferredImageSizeKey;

/* What a web page's script gave an extension, and what it gets back. */
FOUNDATION_EXPORT NSString *_Null_unspecified const NSExtensionJavaScriptPreprocessingResultsKey;
FOUNDATION_EXPORT NSString *_Null_unspecified const NSExtensionJavaScriptFinalizeArgumentKey;

FOUNDATION_EXPORT NSString *const NSItemProviderErrorDomain __attribute__((__swift_name__("NSItemProvider.errorDomain")));
typedef NS_ENUM(NSInteger, NSItemProviderErrorCode) {
    NSItemProviderUnknownError = -1,
    NSItemProviderItemUnavailableError = -1000,
    NSItemProviderUnexpectedValueClassError = -1100,
    NSItemProviderUnavailableCoercionError = -1200
} NS_SWIFT_NAME(NSItemProvider.ErrorCode);

NS_ASSUME_NONNULL_END

#endif
