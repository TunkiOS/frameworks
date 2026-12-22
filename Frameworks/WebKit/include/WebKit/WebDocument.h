#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>
#import <AppKit/AppKit.h>

@class NSError;
@class WebDataSource;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@protocol WebDocumentView <NSObject>
- (void)setDataSource:(WebDataSource *)dataSource;
- (void)dataSourceUpdated:(WebDataSource *)dataSource;
- (void)setNeedsLayout:(BOOL)flag;
- (void)layout;
- (void)viewWillMoveToHostWindow:(NSWindow *)hostWindow;
- (void)viewDidMoveToHostWindow;
@end

API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@protocol WebDocumentSearching <NSObject>
- (BOOL)searchFor:(NSString *)string direction:(BOOL)forward caseSensitive:(BOOL)caseFlag wrap:(BOOL)wrapFlag;
@end

API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@protocol WebDocumentText <NSObject>
- (BOOL)supportsTextEncoding;
- (NSString *)string;
- (NSAttributedString *)attributedString;
- (NSString *)selectedString;
- (NSAttributedString *)selectedAttributedString;
- (void)selectAll;
- (void)deselectAll;
@end

API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@protocol WebDocumentRepresentation <NSObject>
- (void)setDataSource:(WebDataSource *)dataSource;
- (void)receivedData:(NSData *)data withDataSource:(WebDataSource *)dataSource;
- (void)receivedError:(NSError *)error withDataSource:(WebDataSource *)dataSource;
- (void)finishedLoadingWithDataSource:(WebDataSource *)dataSource;
- (BOOL)canProvideDocumentSource;
- (NSString *)documentSource;
- (NSString *)title;
@end

#ifdef __cplusplus
}
#endif
