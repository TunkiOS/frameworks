#pragma once
#import <Foundation/Foundation.h>
#import <XCTest/XCTAttachmentLifetime.h>

NS_ASSUME_NONNULL_BEGIN

/// Data kept with a test's result: a file, an image, text or an archived object.
@interface XCTAttachment : NSObject <NSSecureCoding>

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/// Makes an attachment of `payload`, whose kind `identifier` names.
- (instancetype)initWithUniformTypeIdentifier:(nullable NSString *)identifier
                                         name:(nullable NSString *)name
                                      payload:(nullable NSData *)payload
                                     userInfo:(nullable NSDictionary *)userInfo NS_DESIGNATED_INITIALIZER;
/// An attachment of `payload`, whose kind `identifier` names.
+ (instancetype)attachmentWithUniformTypeIdentifier:(nullable NSString *)identifier
                                               name:(nullable NSString *)name
                                            payload:(nullable NSData *)payload
                                           userInfo:(nullable NSDictionary *)userInfo;

/// The identifier of the kind of data attached.
@property (readonly, copy) NSString *uniformTypeIdentifier;
/// The name shown for the attachment.
@property (copy, nullable) NSString *name;
/// Values of the caller's own, kept with the attachment.
@property (copy, nullable) NSDictionary *userInfo;
/// Whether the attachment outlives a test that passes.
@property XCTAttachmentLifetime lifetime;

@end

#if TARGET_OS_OSX
@class NSImage;
#else
@class UIImage;
#endif

/// How much an attached image is compressed.
typedef NS_ENUM(NSInteger, XCTImageQuality) {
    /// As it is, without loss.
    XCTImageQualityOriginal,
    /// Smaller, with some loss.
    XCTImageQualityMedium,
    /// Smallest, with the most loss.
    XCTImageQualityLow
};

@interface XCTAttachment (ConvenienceInitializers)

/// An attachment of plain bytes.
+ (instancetype)attachmentWithData:(NSData *)payload;
/// An attachment of bytes of the kind `identifier` names.
+ (instancetype)attachmentWithData:(NSData *)payload uniformTypeIdentifier:(NSString *)identifier;
/// An attachment of text.
+ (instancetype)attachmentWithString:(NSString *)string;
/// An attachment of an object, archived.
+ (instancetype)attachmentWithArchivableObject:(id<NSSecureCoding>)object;
/// An attachment of an object, archived, of the kind `identifier` names.
+ (instancetype)attachmentWithArchivableObject:(id<NSSecureCoding>)object uniformTypeIdentifier:(NSString *)identifier;
/// An attachment of a property list.
+ (instancetype)attachmentWithPlistObject:(id)object;
/// An attachment of a file's contents.
+ (instancetype)attachmentWithContentsOfFileAtURL:(NSURL *)url;
/// An attachment of a file's contents, of the kind `identifier` names.
+ (instancetype)attachmentWithContentsOfFileAtURL:(NSURL *)url uniformTypeIdentifier:(NSString *)identifier;
/// An attachment of a directory, compressed into one file.
+ (instancetype)attachmentWithCompressedContentsOfDirectoryAtURL:(NSURL *)url;
#if TARGET_OS_OSX
/// An attachment of an image.
+ (instancetype)attachmentWithImage:(NSImage *)image;
/// An attachment of an image, compressed as `quality` says.
+ (instancetype)attachmentWithImage:(NSImage *)image quality:(XCTImageQuality)quality;
#else
/// An attachment of an image.
+ (instancetype)attachmentWithImage:(UIImage *)image;
/// An attachment of an image, compressed as `quality` says.
+ (instancetype)attachmentWithImage:(UIImage *)image quality:(XCTImageQuality)quality;
#endif

@end

NS_ASSUME_NONNULL_END
