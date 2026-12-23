#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFDestination;
@class PDFOutline;
@class PDFPage;
@class PDFSelection;
@protocol PDFDocumentDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PDFSelectionGranularity : NSUInteger;
/// What a selection is made of.
typedef enum PDFSelectionGranularity PDFSelectionGranularity;
enum PDFSelectionGranularity : NSUInteger;
enum __attribute__((enum_extensibility(open))) PDFPrintScalingMode : NSInteger;
typedef enum PDFPrintScalingMode PDFPrintScalingMode API_AVAILABLE(macos(10.4));

/// How large to print.
enum PDFPrintScalingMode : NSInteger {
    /// As large as the page is.
    kPDFPrintPageScaleNone = 0,
    /// As large as the paper.
    kPDFPrintPageScaleToFit = 1,
    /// As large as the page is, but no larger than the paper.
    kPDFPrintPageScaleDownToFit = 2
};
enum __attribute__((enum_extensibility(open))) PDFDocumentPermissions : NSInteger;
typedef enum PDFDocumentPermissions PDFDocumentPermissions API_AVAILABLE(macos(10.4));

/// What the password that was given is for.
enum PDFDocumentPermissions : NSInteger {
    /// None was given.
    kPDFDocumentPermissionsNone = 0,
    /// To read the document.
    kPDFDocumentPermissionsUser = 1,
    /// To do everything.
    kPDFDocumentPermissionsOwner = 2
};
/// The right password was given.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidUnlockNotification API_AVAILABLE(macos(10.4));
/// A search has started.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidBeginFindNotification API_AVAILABLE(macos(10.4));
/// A search has ended.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidEndFindNotification API_AVAILABLE(macos(10.4));
/// A search has come to a page.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidBeginPageFindNotification API_AVAILABLE(macos(10.4));
/// A search is done with a page.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidEndPageFindNotification API_AVAILABLE(macos(10.4));
/// A search has found something.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidFindMatchNotification API_AVAILABLE(macos(10.4));
/// The document is being written.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidBeginWriteNotification API_AVAILABLE(macos(10.4));
/// The document was written.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidEndWriteNotification API_AVAILABLE(macos(10.4));
/// A page is being written.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidBeginPageWriteNotification API_AVAILABLE(macos(10.4));
/// A page was written.
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidEndPageWriteNotification API_AVAILABLE(macos(10.4));
/// What a search has found.
__attribute__((visibility("default"))) extern NSString *const PDFDocumentFoundSelectionKey API_AVAILABLE(macos(11.1));
/// The number of the page, from 0.
__attribute__((visibility("default"))) extern NSString *const PDFDocumentPageIndexKey API_AVAILABLE(macos(11.1));
/// The name of something to know about a document.
typedef NSString *PDFDocumentAttribute __attribute__((swift_wrapper(enum)));
/// The title.
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentTitleAttribute API_AVAILABLE(macos(10.4));
/// Who wrote it.
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentAuthorAttribute API_AVAILABLE(macos(10.4));
/// What it is about.
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentSubjectAttribute API_AVAILABLE(macos(10.4));
/// The program that it was written with.
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentCreatorAttribute API_AVAILABLE(macos(10.4));
/// The program that made the PDF file.
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentProducerAttribute API_AVAILABLE(macos(10.4));
/// When it was made.
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentCreationDateAttribute API_AVAILABLE(macos(10.4));
/// When it was last changed.
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentModificationDateAttribute API_AVAILABLE(macos(10.4));
/// Words to find it by.
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentKeywordsAttribute API_AVAILABLE(macos(10.4));
/// The name of something that decides how a document is written.
typedef NSString *PDFDocumentWriteOption __attribute__((swift_wrapper(enum)));
/// The password that allows everything.
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentOwnerPasswordOption API_AVAILABLE(macos(10.4));
/// The password to read it.
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentUserPasswordOption API_AVAILABLE(macos(10.4));
/// What may be done without the owner's password.
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentAccessPermissionsOption API_AVAILABLE(macos(12.0));
/// Whether annotations become part of their pages.
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentBurnInAnnotationsOption API_AVAILABLE(macos(13.0));
/// Whether text that was recognized in images is written too.
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentSaveTextFromOCROption API_AVAILABLE(macos(13.0));
/// Whether images are written as JPEG.
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentSaveImagesAsJPEGOption API_AVAILABLE(macos(13.4));
/// Whether images get no larger than a screen needs.
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentOptimizeImagesForScreenOption API_AVAILABLE(macos(13.4));
enum __attribute__((enum_extensibility(open))) PDFAccessPermissions : NSUInteger;
typedef enum PDFAccessPermissions PDFAccessPermissions;

/// What may be done with a document.
enum PDFAccessPermissions : NSUInteger {
    /// Printing it badly.
    PDFAllowsLowQualityPrinting = (1 << 0),
    /// Printing it well.
    PDFAllowsHighQualityPrinting = (1 << 1),
    /// Changing it.
    PDFAllowsDocumentChanges = (1 << 2),
    /// Adding, removing and turning pages.
    PDFAllowsDocumentAssembly = (1 << 3),
    /// Copying from it.
    PDFAllowsContentCopying = (1 << 4),
    /// Reading it aloud.
    PDFAllowsContentAccessibility = (1 << 5),
    /// Adding notes.
    PDFAllowsCommenting = (1 << 6),
    /// Filling in fields.
    PDFAllowsFormFieldEntry = (1 << 7)
};

/// A PDF document.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFDocument : NSObject <NSCopying>
/// Makes a document with no pages.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Reads a document from a file, or returns nil.
- (nullable instancetype)initWithURL:(nonnull NSURL *)url __attribute__((objc_designated_initializer));
/// Reads a document from data, or returns nil.
- (nullable instancetype)initWithData:(nonnull NSData *)data __attribute__((objc_designated_initializer));
/// The file that it was read from.
@property (readonly, nonatomic, nullable) NSURL *documentURL;
/// The document for Core Graphics.
@property (readonly, nonatomic, nullable) CGPDFDocumentRef documentRef;
/// What there is to know about it, such as its title.
@property (copy, nonatomic, nullable) NSDictionary *documentAttributes;
/// The first number of the PDF version.
@property (readonly, nonatomic) NSInteger majorVersion;
/// The second number of the PDF version.
@property (readonly, nonatomic) NSInteger minorVersion;
/// Whether it is encrypted.
@property (readonly, nonatomic) BOOL isEncrypted;
/// Whether it needs a password to be read.
@property (readonly, nonatomic) BOOL isLocked;
/// Tries a password, and returns whether the document can be read now.
- (BOOL)unlockWithPassword:(nonnull NSString *)password;
/// Whether it may be printed.
@property (readonly, nonatomic) BOOL allowsPrinting API_AVAILABLE(macos(10.4));
/// Whether its text may be copied.
@property (readonly, nonatomic) BOOL allowsCopying API_AVAILABLE(macos(10.4));
/// Whether it may be changed.
@property (readonly, nonatomic) BOOL allowsDocumentChanges API_AVAILABLE(macos(10.13));
/// Whether pages may be added, removed and turned.
@property (readonly, nonatomic) BOOL allowsDocumentAssembly API_AVAILABLE(macos(10.13));
/// Whether it may be read aloud.
@property (readonly, nonatomic) BOOL allowsContentAccessibility API_AVAILABLE(macos(10.13));
/// Whether notes may be added.
@property (readonly, nonatomic) BOOL allowsCommenting API_AVAILABLE(macos(10.13));
/// Whether fields may be filled in.
@property (readonly, nonatomic) BOOL allowsFormFieldEntry API_AVAILABLE(macos(10.13));
/// All that may be done with it.
@property (readonly, nonatomic) PDFAccessPermissions accessPermissions;
/// What the password that was given is for.
@property (readonly, nonatomic) PDFDocumentPermissions permissionsStatus API_AVAILABLE(macos(10.6));
/// The text of all pages.
@property (readonly, nonatomic, nullable) NSString *string;
/// Follows searches, and chooses classes for pages and annotations.
@property (nonatomic, weak, nullable) id<PDFDocumentDelegate> delegate;
/// The document as data.
- (nullable NSData *)dataRepresentation;
/// The document as data, written with options.
- (nullable NSData *)dataRepresentationWithOptions:(nonnull NSDictionary *)options API_AVAILABLE(macos(10.6));
/// Writes a file, and returns whether that worked.
- (BOOL)writeToFile:(nonnull NSString *)path;
/// Writes a file with options.
- (BOOL)writeToFile:(nonnull NSString *)path withOptions:(nullable NSDictionary<PDFDocumentWriteOption,id> *)options;
/// Writes a file, and returns whether that worked.
- (BOOL)writeToURL:(nonnull NSURL *)url;
/// Writes a file with options.
- (BOOL)writeToURL:(nonnull NSURL *)url withOptions:(nullable NSDictionary<PDFDocumentWriteOption,id> *)options;
/// The top of the table of contents, which itself isn't shown.
@property (nonatomic, strong, nullable) PDFOutline *outlineRoot API_AVAILABLE(macos(10.6));
/// The entry of the table of contents that a selection comes under.
- (nullable PDFOutline *)outlineItemForSelection:(nonnull PDFSelection *)selection;
/// How many pages there are.
@property (readonly, nonatomic) NSUInteger pageCount;
/// A page, from 0.
- (nullable PDFPage *)pageAtIndex:(NSUInteger)index;
/// The number of a page, or `NSNotFound`.
- (NSUInteger)indexForPage:(nonnull PDFPage *)page;
/// Adds a page.
- (void)insertPage:(nonnull PDFPage *)page atIndex:(NSUInteger)index;
/// Removes a page.
- (void)removePageAtIndex:(NSUInteger)index;
/// Makes two pages change places.
- (void)exchangePageAtIndex:(NSUInteger)indexA withPageAtIndex:(NSUInteger)indexB;
/// The class to make pages of.
@property (readonly, nonatomic) Class _Nonnull pageClass;
/// Finds some text, and returns when it is done.
- (nonnull NSArray<PDFSelection *> *)findString:(nonnull NSString *)string withOptions:(NSStringCompareOptions)options;
/// Starts to find some text. Notifications say what is found.
- (void)beginFindString:(nonnull NSString *)string withOptions:(NSStringCompareOptions)options;
/// Starts to find several texts.
- (void)beginFindStrings:(nonnull NSArray<NSString *> *)strings withOptions:(NSStringCompareOptions)options API_AVAILABLE(macos(10.5));
/// The next place with some text after a selection, or nil.
- (nullable PDFSelection *)findString:(nonnull NSString *)string fromSelection:(nullable PDFSelection *)selection withOptions:(NSStringCompareOptions)options;
/// Whether a search is going on.
@property (readonly, nonatomic) BOOL isFinding;
/// Ends a search.
- (void)cancelFindString;
/// An operation that prints the document.
- (nullable NSPrintOperation *)printOperationForPrintInfo:(nullable NSPrintInfo *)printInfo scalingMode:(PDFPrintScalingMode)scaleMode autoRotate:(BOOL)doRotate API_AVAILABLE(macos(10.7));
/// All of the text.
@property (readonly, nonatomic, nullable) PDFSelection *selectionForEntireDocument;
/// The text between two points.
- (nullable PDFSelection *)selectionFromPage:(nonnull PDFPage *)startPage atPoint:(NSPoint)startPoint toPage:(nonnull PDFPage *)endPage atPoint:(NSPoint)endPoint;
/// The characters, words or lines between two points.
- (nullable PDFSelection *)selectionFromPage:(nonnull PDFPage *)startPage atPoint:(NSPoint)startPoint toPage:(nonnull PDFPage *)endPage atPoint:(NSPoint)endPoint withGranularity:(PDFSelectionGranularity)granularity API_AVAILABLE(macos(15.0));
/// The text between two characters.
- (nullable PDFSelection *)selectionFromPage:(nonnull PDFPage *)startPage atCharacterIndex:(NSUInteger)startCharacter toPage:(nonnull PDFPage *)endPage atCharacterIndex:(NSUInteger)endCharacter;
@end

/// Follows a document's searches, and chooses classes.
@protocol PDFDocumentDelegate <NSObject>
@optional
/// The right password was given.
- (void)documentDidUnlock:(nonnull NSNotification *)notification;
/// A search has started.
- (void)documentDidBeginDocumentFind:(nonnull NSNotification *)notification;
/// A search has ended.
- (void)documentDidEndDocumentFind:(nonnull NSNotification *)notification;
/// A search has come to a page.
- (void)documentDidBeginPageFind:(nonnull NSNotification *)notification;
/// A search is done with a page.
- (void)documentDidEndPageFind:(nonnull NSNotification *)notification;
/// A search has found something.
- (void)documentDidFindMatch:(nonnull NSNotification *)notification;
/// A search has found this.
- (void)didMatchString:(nonnull PDFSelection *)instance;
/// The class to make pages of.
- (nonnull Class)classForPage API_AVAILABLE(macos(10.6));
/// The class to make annotations of a kind of.
- (nonnull Class)classForAnnotationType:(nonnull NSString *)annotationType API_AVAILABLE(macos(10.13));
/// The class to use instead of one of the framework's.
- (nonnull Class)classForAnnotationClass:(nonnull Class)annotationClass API_DEPRECATED("No longer supported.", macos(10.6, 10.12));
@end

#ifdef __cplusplus
}
#endif
