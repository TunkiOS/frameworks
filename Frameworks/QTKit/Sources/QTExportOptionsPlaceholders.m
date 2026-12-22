// The members of QTExportOptions.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTExportOptions

+ (NSArray *)allExportOptionsIdentifiers { QTKitPlaceholder("+[QTExportOptions allExportOptionsIdentifiers]"); }
+ (NSArray *)exportOptionsIdentifiersCompatibleWithMovie:(QTMovie *)movie { QTKitPlaceholder("+[QTExportOptions exportOptionsIdentifiersCompatibleWithMovie:]"); }
+ (NSString *)localizedNameForExportOptionsIdentifier:(NSString *)identifier { QTKitPlaceholder("+[QTExportOptions localizedNameForExportOptionsIdentifier:]"); }
+ (id)exportOptionsWithIdentifier:(NSString *)identifier { QTKitPlaceholder("+[QTExportOptions exportOptionsWithIdentifier:]"); }
- (NSString *)localizedExportOptionsSummary { QTKitPlaceholder("-[QTExportOptions localizedExportOptionsSummary]"); }
- (NSArray *)recommendedFileTypesForExportedFile { QTKitPlaceholder("-[QTExportOptions recommendedFileTypesForExportedFile]"); }
- (id)copyWithZone:(NSZone *)zone { QTKitPlaceholder("-[QTExportOptions copyWithZone:]"); }

@end
