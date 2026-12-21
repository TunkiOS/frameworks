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

/// The older questions about a printer, with no printer description tables to read.
@interface NSPrinter (NSDeprecated)
/// Always NSPrinterTableNotFound: no tables are read.
- (NSPrinterTableStatus)statusForTable:(NSString *)tableName;
/// Always NO: no tables are read.
- (BOOL)isKey:(nullable NSString *)key inTable:(NSString *)table;
/// The whole of a paper, by its name; empty for a paper not known.
- (NSRect)imageRectForPaper:(nullable NSString *)paperName;
/// Always NO.
- (BOOL)acceptsBinary;
/// Always NO.
- (BOOL)isColor;
/// Always NO.
- (BOOL)isFontAvailable:(nullable NSString *)faceName;
/// Always NO.
- (BOOL)isOutputStackInReverseOrder;
/// Always empty.
- (NSString *)domain;
/// Always empty.
- (NSString *)host;
/// Always empty.
- (NSString *)note;
@end

/// The older way to find a printer.
@interface NSPrinter (NSPrinterDomainFactory)
/// The printer of a name; the domain and the flag are not used.
+ (nullable NSPrinter *)printerWithName:(NSString *)name domain:(nullable NSString *)domain includeUnavailable:(BOOL)flag;
@end

NS_ASSUME_NONNULL_END
