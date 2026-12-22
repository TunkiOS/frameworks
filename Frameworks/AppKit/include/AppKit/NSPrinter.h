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

/// The older questions about a printer, answered from its PostScript
/// printer description, the one table there is, named "PPD".
@interface NSPrinter (NSDeprecated)
/// Whether the table can be read: NSPrinterTableOK for "PPD" when the printer has a description, else NSPrinterTableNotFound.
- (NSPrinterTableStatus)statusForTable:(NSString *)tableName;
/// Whether the table has an entry of the key.
- (BOOL)isKey:(nullable NSString *)key inTable:(NSString *)table;
/// Whether the key's value is True or a number other than zero.
- (BOOL)booleanForKey:(nullable NSString *)key inTable:(NSString *)table API_UNAVAILABLE(macCatalyst);
/// The number the key's value starts with, 0 when there is none.
- (float)floatForKey:(nullable NSString *)key inTable:(NSString *)table API_UNAVAILABLE(macCatalyst);
/// The whole number the key's value starts with, 0 when there is none.
- (int)intForKey:(nullable NSString *)key inTable:(NSString *)table API_UNAVAILABLE(macCatalyst);
/// The rectangle of the four numbers of the key's value: origin, then size; zero when it has not four.
- (NSRect)rectForKey:(nullable NSString *)key inTable:(NSString *)table API_UNAVAILABLE(macCatalyst);
/// The size of the two numbers of the key's value; zero when it has not two.
- (NSSize)sizeForKey:(nullable NSString *)key inTable:(NSString *)table API_UNAVAILABLE(macCatalyst);
/// The value of the key's plain entry, nil when there is none.
- (nullable NSString *)stringForKey:(nullable NSString *)key inTable:(NSString *)table API_UNAVAILABLE(macCatalyst);
/// The option keywords of the key's entries, or its plain value when it has no options; nil when the key is not there.
- (nullable NSArray *)stringListForKey:(nullable NSString *)key inTable:(NSString *)table API_UNAVAILABLE(macCatalyst);
/// The whole of a paper, by its name; empty for a paper not known.
- (NSRect)imageRectForPaper:(nullable NSString *)paperName;
/// Always NO.
- (BOOL)acceptsBinary;
/// Whether the description says the printer prints in color.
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
