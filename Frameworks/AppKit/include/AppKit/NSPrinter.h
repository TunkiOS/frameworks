#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A printer the system knows, by its name.
@interface NSPrinter : NSObject <NSCopying, NSCoding>

/// The names of the printers the system knows.
@property (class, readonly, copy) NSArray<NSString *> *printerNames;
/// The kinds of the printers the system knows.
@property (class, readonly, copy) NSArray<NSPrinterTypeName> *printerTypes;
/// The printer's name.
@property (readonly, copy) NSString *name;
/// The printer's kind.
@property (readonly, copy) NSPrinterTypeName type;
/// The PostScript level the printer speaks, 0 for none.
@property (readonly) NSInteger languageLevel;
/// The size of a paper in points, zero for a paper the printer does not know.
- (NSSize)pageSizeForPaper:(NSPrinterPaperName)paperName;
/// A description of the printer as a device.
@property (readonly, copy) NSDictionary<NSDeviceDescriptionKey, id> *deviceDescription;

@end

/// The ways to find a printer.
@interface NSPrinter (NSPrinterFactories)
/// The printer of a name, nil if there is none.
+ (nullable NSPrinter *)printerWithName:(NSString *)name;
/// The first printer of a kind, nil if there is none.
+ (nullable NSPrinter *)printerWithType:(NSPrinterTypeName)type;
@end

NS_ASSUME_NONNULL_END
