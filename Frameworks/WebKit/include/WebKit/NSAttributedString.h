#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>
#import <AppKit/NSAttributedString.h>

@class NSAttributedString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSAttributedStringDocumentReadingOptionKey NSReadAccessURLDocumentOption __attribute__((swift_name("readAccessURL"))) API_AVAILABLE(macos(10.15), ios(13.0));
typedef void (^NSAttributedStringCompletionHandler)(NSAttributedString * _Nullable __strong, NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __strong, NSError * _Nullable) __attribute__((swift_name("NSAttributedString.CompletionHandler"))) API_AVAILABLE(macos(10.15), ios(13.0));

@interface NSAttributedString(NSAttributedStringWebKitAdditions)
+ (void)loadFromHTMLWithRequest:(nonnull NSURLRequest *)request options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options completionHandler:(nonnull NSAttributedStringCompletionHandler)completionHandler __attribute__((swift_name("loadFromHTML(request:options:completionHandler:)"))) __attribute__((swift_async_name("fromHTML(request:options:)"))) API_AVAILABLE(macos(10.15), ios(13.0));
+ (void)loadFromHTMLWithFileURL:(nonnull NSURL *)fileURL options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options completionHandler:(nonnull NSAttributedStringCompletionHandler)completionHandler __attribute__((swift_name("loadFromHTML(fileURL:options:completionHandler:)"))) __attribute__((swift_async_name("fromHTML(fileURL:options:)"))) API_AVAILABLE(macos(10.15), ios(13.0));
+ (void)loadFromHTMLWithString:(nonnull NSString *)string options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options completionHandler:(nonnull NSAttributedStringCompletionHandler)completionHandler __attribute__((swift_name("loadFromHTML(string:options:completionHandler:)"))) __attribute__((swift_async_name("fromHTML(_:options:)"))) API_AVAILABLE(macos(10.15), ios(13.0));
+ (void)loadFromHTMLWithData:(nonnull NSData *)data options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options completionHandler:(nonnull NSAttributedStringCompletionHandler)completionHandler __attribute__((swift_name("loadFromHTML(data:options:completionHandler:)"))) __attribute__((swift_async_name("fromHTML(_:options:)"))) API_AVAILABLE(macos(10.15), ios(13.0));
@end

#ifdef __cplusplus
}
#endif
