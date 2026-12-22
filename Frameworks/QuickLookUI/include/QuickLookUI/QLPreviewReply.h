#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A file that a preview in HTML refers to.
API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLPreviewReplyAttachment : NSObject
/// What is in it.
@property (readonly) NSData * _Nonnull data;
/// The type of the data.
@property (readonly) UTType * _Nonnull contentType;
/// Makes an attachment.
- (nonnull instancetype)initWithData:(nonnull NSData *)data contentType:(nonnull UTType *)contentType;
@end

/// What a preview extension answers.
API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLPreviewReply : NSObject
/// The encoding of text.
@property NSStringEncoding stringEncoding;
/// Files that HTML refers to, by their content identifiers.
@property (copy) NSDictionary<NSString *,QLPreviewReplyAttachment *> * _Nonnull attachments;
/// A title for the preview.
@property (copy) NSString * _Nonnull title;
/// Answers with a drawing of a size, as pixels or as vectors.
- (nonnull instancetype)initWithContextSize:(CGSize)contextSize isBitmap:(BOOL)isBitmap drawingBlock:(nonnull BOOL (^)(CGContextRef _Nonnull, QLPreviewReply * _Nonnull __strong, NSError * _Nullable * _Nullable))drawingBlock;
/// Answers with a file of a type that can be shown.
- (nonnull instancetype)initWithFileURL:(nonnull NSURL *)fileURL;
/// Answers with data of a type, which is made when it is needed.
- (nonnull instancetype)initWithDataOfContentType:(nonnull UTType *)contentType contentSize:(CGSize)contentSize dataCreationBlock:(nonnull NSData * _Nullable (^)(QLPreviewReply * _Nonnull __strong, NSError * _Nullable * _Nullable))dataCreationBlock;
@end

#ifdef __cplusplus
}
#endif

#import <PDFKit/PDFKit.h>

/// Answers with documents.
@interface QLPreviewReply(UI)
/// Answers with a PDF document, which is made when it is needed.
- (nonnull instancetype)initForPDFWithPageSize:(CGSize)defaultPageSize documentCreationBlock:(nonnull PDFDocument * _Nullable (^)(QLPreviewReply * _Nonnull __strong, NSError * _Nullable * _Nullable))documentCreationBlock;
@end
