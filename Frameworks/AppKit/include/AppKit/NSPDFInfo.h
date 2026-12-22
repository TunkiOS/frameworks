#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// What a PDF export panel chose: the file, its tags and the paper.
API_UNAVAILABLE(macCatalyst)
@interface NSPDFInfo : NSObject <NSCopying, NSCoding>
/// The file to write, nil until one is chosen.
@property (copy, nullable) NSURL *URL;
/// Whether the file's extension is hidden; yes by default.
@property (getter=isFileExtensionHidden) BOOL fileExtensionHidden;
/// The Finder tags to give the file; none by default.
@property (copy) NSArray<NSString *> *tagNames;
/// Whether the page is upright or turned; upright by default.
@property NSPaperOrientation orientation;
/// The paper's size, upright; that of the shared print settings by default.
@property NSSize paperSize;
/// Further print settings for the export.
@property (readonly) NSMutableDictionary<NSPrintInfoAttributeKey, id> *attributes;
@end

NS_ASSUME_NONNULL_END
