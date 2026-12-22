#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAction.h>

@class PDFActionNamedPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PDFActionNamedName : NSInteger;
typedef enum PDFActionNamedName PDFActionNamedName API_AVAILABLE(macos(10.5));

/// What a named action does.
enum PDFActionNamedName : NSInteger {
    /// Nothing.
    kPDFActionNamedNone = 0,
    /// Goes to the next page.
    kPDFActionNamedNextPage = 1,
    /// Goes to the previous page.
    kPDFActionNamedPreviousPage = 2,
    /// Goes to the first page.
    kPDFActionNamedFirstPage = 3,
    /// Goes to the last page.
    kPDFActionNamedLastPage = 4,
    /// Goes back to where the user was.
    kPDFActionNamedGoBack = 5,
    /// Goes forward again.
    kPDFActionNamedGoForward = 6,
    /// Asks for a page to go to.
    kPDFActionNamedGoToPage = 7,
    /// Asks for text to find.
    kPDFActionNamedFind = 8,
    /// Prints the document.
    kPDFActionNamedPrint = 9,
    /// Shows the page larger.
    kPDFActionNamedZoomIn = 10,
    /// Shows the page smaller.
    kPDFActionNamedZoomOut = 11
};

/// Does one of a few things that the viewer knows.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface PDFActionNamed : PDFAction <NSCopying> {
@private
    PDFActionNamedPrivateVars *_private2;
}
/// Makes an action that does one of them.
- (nonnull instancetype)initWithName:(PDFActionNamedName)name __attribute__((objc_designated_initializer));
/// What it does.
@property (nonatomic) PDFActionNamedName name;
@end

#ifdef __cplusplus
}
#endif
