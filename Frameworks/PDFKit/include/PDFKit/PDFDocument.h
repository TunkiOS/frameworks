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
typedef enum PDFSelectionGranularity PDFSelectionGranularity;
enum PDFSelectionGranularity : NSUInteger;
enum __attribute__((enum_extensibility(open))) PDFPrintScalingMode : NSInteger;
typedef enum PDFPrintScalingMode PDFPrintScalingMode API_AVAILABLE(macos(10.4));

enum PDFPrintScalingMode : NSInteger {
    kPDFPrintPageScaleNone = 0,
    kPDFPrintPageScaleToFit = 1,
    kPDFPrintPageScaleDownToFit = 2
};
enum __attribute__((enum_extensibility(open))) PDFDocumentPermissions : NSInteger;
typedef enum PDFDocumentPermissions PDFDocumentPermissions API_AVAILABLE(macos(10.4));

enum PDFDocumentPermissions : NSInteger {
    kPDFDocumentPermissionsNone = 0,
    kPDFDocumentPermissionsUser = 1,
    kPDFDocumentPermissionsOwner = 2
};
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidUnlockNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidBeginFindNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidEndFindNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidBeginPageFindNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidEndPageFindNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidFindMatchNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidBeginWriteNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidEndWriteNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidBeginPageWriteNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const NSNotificationName PDFDocumentDidEndPageWriteNotification API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern NSString *const PDFDocumentFoundSelectionKey API_AVAILABLE(macos(11.1));
__attribute__((visibility("default"))) extern NSString *const PDFDocumentPageIndexKey API_AVAILABLE(macos(11.1));
typedef NSString *PDFDocumentAttribute __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentTitleAttribute API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentAuthorAttribute API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentSubjectAttribute API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentCreatorAttribute API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentProducerAttribute API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentCreationDateAttribute API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentModificationDateAttribute API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const PDFDocumentAttribute PDFDocumentKeywordsAttribute API_AVAILABLE(macos(10.4));
typedef NSString *PDFDocumentWriteOption __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentOwnerPasswordOption API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentUserPasswordOption API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentAccessPermissionsOption API_AVAILABLE(macos(12.0));
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentBurnInAnnotationsOption API_AVAILABLE(macos(13.0));
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentSaveTextFromOCROption API_AVAILABLE(macos(13.0));
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentSaveImagesAsJPEGOption API_AVAILABLE(macos(13.4));
__attribute__((visibility("default"))) extern const PDFDocumentWriteOption PDFDocumentOptimizeImagesForScreenOption API_AVAILABLE(macos(13.4));
enum __attribute__((enum_extensibility(open))) PDFAccessPermissions : NSUInteger;
typedef enum PDFAccessPermissions PDFAccessPermissions;

enum PDFAccessPermissions : NSUInteger {
    PDFAllowsLowQualityPrinting = (1 << 0),
    PDFAllowsHighQualityPrinting = (1 << 1),
    PDFAllowsDocumentChanges = (1 << 2),
    PDFAllowsDocumentAssembly = (1 << 3),
    PDFAllowsContentCopying = (1 << 4),
    PDFAllowsContentAccessibility = (1 << 5),
    PDFAllowsCommenting = (1 << 6),
    PDFAllowsFormFieldEntry = (1 << 7)
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFDocument : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithURL:(nonnull NSURL *)url __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithData:(nonnull NSData *)data __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, nullable) NSURL *documentURL;
@property (readonly, nonatomic, nullable) CGPDFDocumentRef documentRef;
@property (copy, nonatomic, nullable) NSDictionary *documentAttributes;
@property (readonly, nonatomic) NSInteger majorVersion;
@property (readonly, nonatomic) NSInteger minorVersion;
@property (readonly, nonatomic) BOOL isEncrypted;
@property (readonly, nonatomic) BOOL isLocked;
- (BOOL)unlockWithPassword:(nonnull NSString *)password;
@property (readonly, nonatomic) BOOL allowsPrinting API_AVAILABLE(macos(10.4));
@property (readonly, nonatomic) BOOL allowsCopying API_AVAILABLE(macos(10.4));
@property (readonly, nonatomic) BOOL allowsDocumentChanges API_AVAILABLE(macos(10.13));
@property (readonly, nonatomic) BOOL allowsDocumentAssembly API_AVAILABLE(macos(10.13));
@property (readonly, nonatomic) BOOL allowsContentAccessibility API_AVAILABLE(macos(10.13));
@property (readonly, nonatomic) BOOL allowsCommenting API_AVAILABLE(macos(10.13));
@property (readonly, nonatomic) BOOL allowsFormFieldEntry API_AVAILABLE(macos(10.13));
@property (readonly, nonatomic) PDFAccessPermissions accessPermissions;
@property (readonly, nonatomic) PDFDocumentPermissions permissionsStatus API_AVAILABLE(macos(10.6));
@property (readonly, nonatomic, nullable) NSString *string;
@property (nonatomic, weak, nullable) id<PDFDocumentDelegate> delegate;
- (nullable NSData *)dataRepresentation;
- (nullable NSData *)dataRepresentationWithOptions:(nonnull NSDictionary *)options API_AVAILABLE(macos(10.6));
- (BOOL)writeToFile:(nonnull NSString *)path;
- (BOOL)writeToFile:(nonnull NSString *)path withOptions:(nullable NSDictionary<PDFDocumentWriteOption,id> *)options;
- (BOOL)writeToURL:(nonnull NSURL *)url;
- (BOOL)writeToURL:(nonnull NSURL *)url withOptions:(nullable NSDictionary<PDFDocumentWriteOption,id> *)options;
@property (nonatomic, strong, nullable) PDFOutline *outlineRoot API_AVAILABLE(macos(10.6));
- (nullable PDFOutline *)outlineItemForSelection:(nonnull PDFSelection *)selection;
@property (readonly, nonatomic) NSUInteger pageCount;
- (nullable PDFPage *)pageAtIndex:(NSUInteger)index;
- (NSUInteger)indexForPage:(nonnull PDFPage *)page;
- (void)insertPage:(nonnull PDFPage *)page atIndex:(NSUInteger)index;
- (void)removePageAtIndex:(NSUInteger)index;
- (void)exchangePageAtIndex:(NSUInteger)indexA withPageAtIndex:(NSUInteger)indexB;
@property (readonly, nonatomic) Class _Nonnull pageClass;
- (nonnull NSArray<PDFSelection *> *)findString:(nonnull NSString *)string withOptions:(NSStringCompareOptions)options;
- (void)beginFindString:(nonnull NSString *)string withOptions:(NSStringCompareOptions)options;
- (void)beginFindStrings:(nonnull NSArray<NSString *> *)strings withOptions:(NSStringCompareOptions)options API_AVAILABLE(macos(10.5));
- (nullable PDFSelection *)findString:(nonnull NSString *)string fromSelection:(nullable PDFSelection *)selection withOptions:(NSStringCompareOptions)options;
@property (readonly, nonatomic) BOOL isFinding;
- (void)cancelFindString;
- (nullable NSPrintOperation *)printOperationForPrintInfo:(nullable NSPrintInfo *)printInfo scalingMode:(PDFPrintScalingMode)scaleMode autoRotate:(BOOL)doRotate API_AVAILABLE(macos(10.7));
@property (readonly, nonatomic, nullable) PDFSelection *selectionForEntireDocument;
- (nullable PDFSelection *)selectionFromPage:(nonnull PDFPage *)startPage atPoint:(NSPoint)startPoint toPage:(nonnull PDFPage *)endPage atPoint:(NSPoint)endPoint;
- (nullable PDFSelection *)selectionFromPage:(nonnull PDFPage *)startPage atPoint:(NSPoint)startPoint toPage:(nonnull PDFPage *)endPage atPoint:(NSPoint)endPoint withGranularity:(PDFSelectionGranularity)granularity API_AVAILABLE(macos(15.0));
- (nullable PDFSelection *)selectionFromPage:(nonnull PDFPage *)startPage atCharacterIndex:(NSUInteger)startCharacter toPage:(nonnull PDFPage *)endPage atCharacterIndex:(NSUInteger)endCharacter;
@end

@protocol PDFDocumentDelegate <NSObject>
@optional
- (void)documentDidUnlock:(nonnull NSNotification *)notification;
- (void)documentDidBeginDocumentFind:(nonnull NSNotification *)notification;
- (void)documentDidEndDocumentFind:(nonnull NSNotification *)notification;
- (void)documentDidBeginPageFind:(nonnull NSNotification *)notification;
- (void)documentDidEndPageFind:(nonnull NSNotification *)notification;
- (void)documentDidFindMatch:(nonnull NSNotification *)notification;
- (void)didMatchString:(nonnull PDFSelection *)instance;
- (nonnull Class)classForPage API_AVAILABLE(macos(10.6));
- (nonnull Class)classForAnnotationType:(nonnull NSString *)annotationType API_AVAILABLE(macos(10.13));
- (nonnull Class)classForAnnotationClass:(nonnull Class)annotationClass API_DEPRECATED("No longer supported.", macos(10.6, 10.12));
@end

#ifdef __cplusplus
}
#endif
