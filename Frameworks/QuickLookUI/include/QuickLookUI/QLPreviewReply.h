#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLPreviewReplyAttachment : NSObject
@property (readonly) NSData * _Nonnull data;
@property (readonly) UTType * _Nonnull contentType;
- (nonnull instancetype)initWithData:(nonnull NSData *)data contentType:(nonnull UTType *)contentType;
@end

API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLPreviewReply : NSObject
@property NSStringEncoding stringEncoding;
@property (copy) NSDictionary<NSString *,QLPreviewReplyAttachment *> * _Nonnull attachments;
@property (copy) NSString * _Nonnull title;
- (nonnull instancetype)initWithContextSize:(CGSize)contextSize isBitmap:(BOOL)isBitmap drawingBlock:(nonnull BOOL (^)(CGContextRef _Nonnull, QLPreviewReply * _Nonnull __strong, NSError * _Nullable * _Nullable))drawingBlock;
- (nonnull instancetype)initWithFileURL:(nonnull NSURL *)fileURL;
- (nonnull instancetype)initWithDataOfContentType:(nonnull UTType *)contentType contentSize:(CGSize)contentSize dataCreationBlock:(nonnull NSData * _Nullable (^)(QLPreviewReply * _Nonnull __strong, NSError * _Nullable * _Nullable))dataCreationBlock;
@end

#ifdef __cplusplus
}
#endif

#import <PDFKit/PDFKit.h>

@interface QLPreviewReply(UI)
- (nonnull instancetype)initForPDFWithPageSize:(CGSize)defaultPageSize documentCreationBlock:(nonnull PDFDocument * _Nullable (^)(QLPreviewReply * _Nonnull __strong, NSError * _Nullable * _Nullable))documentCreationBlock;
@end
