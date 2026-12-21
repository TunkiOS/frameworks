#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

// The Swift side makes the objects; these are its entries.
@interface NSPrintOperation (AppKitFactoryEntry)
+ (NSPrintOperation *)_appKitOperationWithView:(NSView *)view printInfo:(nullable NSPrintInfo *)printInfo data:(nullable NSMutableData *)data path:(nullable NSString *)path rect:(NSRect)rect;
@end

@interface NSPrinter (AppKitFactoryEntry)
+ (nullable NSPrinter *)_appKitPrinterWithName:(NSString *)name;
+ (nullable NSPrinter *)_appKitPrinterWithType:(NSString *)type;
@end

@implementation NSPrintOperation (NSPrintOperationFactories)

+ (NSPrintOperation *)printOperationWithView:(NSView *)view printInfo:(NSPrintInfo *)printInfo {
    return [self _appKitOperationWithView:view printInfo:printInfo data:nil path:nil rect:NSZeroRect];
}

+ (NSPrintOperation *)PDFOperationWithView:(NSView *)view insideRect:(NSRect)rect toData:(NSMutableData *)data printInfo:(NSPrintInfo *)printInfo {
    return [self _appKitOperationWithView:view printInfo:printInfo data:data path:nil rect:rect];
}

+ (NSPrintOperation *)PDFOperationWithView:(NSView *)view insideRect:(NSRect)rect toPath:(NSString *)path printInfo:(NSPrintInfo *)printInfo {
    return [self _appKitOperationWithView:view printInfo:printInfo data:nil path:path rect:rect];
}

+ (NSPrintOperation *)printOperationWithView:(NSView *)view {
    return [self _appKitOperationWithView:view printInfo:nil data:nil path:nil rect:NSZeroRect];
}

+ (NSPrintOperation *)PDFOperationWithView:(NSView *)view insideRect:(NSRect)rect toData:(NSMutableData *)data {
    return [self _appKitOperationWithView:view printInfo:nil data:data path:nil rect:rect];
}

@end

@implementation NSPageLayout (NSPageLayoutFactory)

+ (NSPageLayout *)pageLayout {
    return [[self alloc] init];
}

@end

@implementation NSPrintPanel (NSPrintPanelFactory)

+ (NSPrintPanel *)printPanel {
    return [[self alloc] init];
}

@end

@implementation NSPrinter (NSPrinterFactories)

+ (nullable NSPrinter *)printerWithName:(NSString *)name {
    return [self _appKitPrinterWithName:name];
}

+ (nullable NSPrinter *)printerWithType:(NSPrinterTypeName)type {
    return [self _appKitPrinterWithType:type];
}

@end

@implementation NSPrinter (NSPrinterDomainFactory)

+ (nullable NSPrinter *)printerWithName:(NSString *)name domain:(nullable NSString *)domain includeUnavailable:(BOOL)flag {
    return [self _appKitPrinterWithName:name];
}

@end
NS_ASSUME_NONNULL_END
#endif
