#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSPrinter;

NS_ASSUME_NONNULL_BEGIN

/// A job that goes to the printer.
extern const NSPrintJobDispositionValue NSPrintSpoolJob NS_SWIFT_NAME(spool);
/// A job that is shown as a preview.
extern const NSPrintJobDispositionValue NSPrintPreviewJob NS_SWIFT_NAME(preview);
/// A job that is saved as a file.
extern const NSPrintJobDispositionValue NSPrintSaveJob NS_SWIFT_NAME(save);
/// A job that is dropped.
extern const NSPrintJobDispositionValue NSPrintCancelJob NS_SWIFT_NAME(cancel);

/// The settings of a print job: paper, orientation, margins, pagination,
/// scaling and where the job goes, kept in a dictionary under the
/// attribute keys.
@interface NSPrintInfo : NSObject <NSCopying, NSCoding>

/// The settings used when none are given.
@property (class, strong) NSPrintInfo *sharedPrintInfo NS_SWIFT_NAME(shared);
/// Makes settings from a dictionary of attributes over the defaults.
- (instancetype)initWithDictionary:(NSDictionary<NSPrintInfoAttributeKey, id> *)attributes NS_DESIGNATED_INITIALIZER;
/// Makes settings from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes the default settings.
- (instancetype)init;

/// The attributes, which the properties read and write.
- (NSMutableDictionary<NSPrintInfoAttributeKey, id> *)dictionary;

/// The name of the paper.
@property (nullable, copy) NSPrinterPaperName paperName;
/// The size of the paper in points, as it lies for the orientation.
@property NSSize paperSize;
/// Portrait or landscape; changing it turns the paper.
@property NSPaperOrientation orientation;
/// How much the printing is scaled.
@property CGFloat scalingFactor;
/// The left margin in points.
@property CGFloat leftMargin;
/// The right margin in points.
@property CGFloat rightMargin;
/// The top margin in points.
@property CGFloat topMargin;
/// The bottom margin in points.
@property CGFloat bottomMargin;
/// Whether the image is centered across the page.
@property (getter=isHorizontallyCentered) BOOL horizontallyCentered;
/// Whether the image is centered down the page.
@property (getter=isVerticallyCentered) BOOL verticallyCentered;
/// How the image is split across pages.
@property NSPrintingPaginationMode horizontalPagination;
/// How the image is split down pages.
@property NSPrintingPaginationMode verticalPagination;
/// What becomes of the job: spooled, previewed, saved or cancelled.
@property (copy) NSPrintJobDispositionValue jobDisposition;
/// Fills in the settings a print operation needs; nothing is missing here.
- (void)setUpPrintOperationDefaultValues;
/// The part of the paper that can be printed on, in points.
@property (readonly) NSRect imageablePageBounds;
/// The name of the paper shown to the user.
@property (nullable, readonly, copy) NSString *localizedPaperName;
/// Whether only the selection is printed.
@property (getter=isSelectionOnly) BOOL selectionOnly;

@end

/// The Printing Manager's objects of a print info.
@interface NSPrintInfo (NSPrintInfoPrintingManager)
/// The print session, made the first time it is asked for.
- (void *)PMPrintSession NS_RETURNS_INNER_POINTER;
/// The page format, made the first time and given the paper as it is now.
- (void *)PMPageFormat NS_RETURNS_INNER_POINTER;
/// The print settings, made the first time.
- (void *)PMPrintSettings NS_RETURNS_INNER_POINTER;
/// Nothing is read back from the page format.
- (void)updateFromPMPageFormat;
/// Nothing is read back from the print settings.
- (void)updateFromPMPrintSettings;
@end

@class NSPrinter, NSPDFInfo;
/// The printer of the settings, the Printing Manager settings as a
/// dictionary, PDF export settings and the older paper sizes.
@interface NSPrintInfo (NSPrintInfoServices)
/// The printer the settings are for: the one set, else the system's default printer.
@property (copy) NSPrinter *printer API_UNAVAILABLE(macCatalyst);
/// The printer the system prints to by default, nil when there is none.
@property (class, readonly, strong, nullable) NSPrinter *defaultPrinter API_UNAVAILABLE(macCatalyst);
/// The Printing Manager's settings of the job, under their keys with dots turned into underscores, brought up to date with the settings each time it is asked for.
@property (readonly, strong) NSMutableDictionary<NSPrintInfoSettingKey, id> *printSettings API_UNAVAILABLE(macCatalyst);
/// Takes the file, paper and orientation chosen for a PDF export, and sets the job to save to that file.
- (void)takeSettingsFromPDFInfo:(NSPDFInfo *)inPDFInfo API_UNAVAILABLE(macCatalyst);
/// Asked to change the system's default printer; the system does not let it, so nothing changes.
+ (void)setDefaultPrinter:(nullable NSPrinter *)printer API_UNAVAILABLE(macCatalyst);
/// The size of a paper by its older name (Letter, Legal, A4 and the like); zero for a name not known.
+ (NSSize)sizeForPaperName:(nullable NSPrinterPaperName)name API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
