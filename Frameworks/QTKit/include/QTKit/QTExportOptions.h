#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@class QTMovie;

NS_ASSUME_NONNULL_BEGIN

QTKIT_EXTERN NSString * const QTExportOptionsAppleM4VCellular;
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4V480pSD;
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4ViPod;
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4VAppleTV;
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4VWiFi;
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4V720pHD;
QTKIT_EXTERN NSString * const QTExportOptionsQuickTimeMovie480p;
QTKIT_EXTERN NSString * const QTExportOptionsQuickTimeMovie720p;
QTKIT_EXTERN NSString * const QTExportOptionsQuickTimeMovie1080p;
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4A;

@interface QTExportOptions : NSObject <NSCopying>
+ (NSArray *)allExportOptionsIdentifiers;
+ (NSArray *)exportOptionsIdentifiersCompatibleWithMovie:(QTMovie *)movie;
+ (nullable NSString *)localizedNameForExportOptionsIdentifier:(NSString *)identifier;
+ (nullable id)exportOptionsWithIdentifier:(NSString *)identifier;
- (nullable NSString *)localizedExportOptionsSummary;
- (NSArray *)recommendedFileTypesForExportedFile;
@end

NS_ASSUME_NONNULL_END
