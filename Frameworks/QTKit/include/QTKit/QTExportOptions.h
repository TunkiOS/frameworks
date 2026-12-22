#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@class QTMovie;

NS_ASSUME_NONNULL_BEGIN

/// A small, slow picture for phones on a cellular network: H.264 within 400 by 300, ten a second.
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4VCellular;
/// Standard definition: H.264 within 640 by 480.
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4V480pSD;
/// For iPods: H.264 of the baseline profile within 640 by 480.
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4ViPod;
/// For Apple TV: H.264 within 960 by 540.
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4VAppleTV;
/// For phones on Wi-Fi: H.264 of the baseline profile within 480 by 360.
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4VWiFi;
/// High definition: H.264 within 1280 by 720.
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4V720pHD;
/// A QuickTime movie: H.264 within 640 by 480.
QTKIT_EXTERN NSString * const QTExportOptionsQuickTimeMovie480p;
/// A QuickTime movie: H.264 within 1280 by 720.
QTKIT_EXTERN NSString * const QTExportOptionsQuickTimeMovie720p;
/// A QuickTime movie: H.264 within 1920 by 1080.
QTKIT_EXTERN NSString * const QTExportOptionsQuickTimeMovie1080p;
/// Only the sound, as AAC.
QTKIT_EXTERN NSString * const QTExportOptionsAppleM4A;

/// One of the ways to export a movie: a type of file, and the size, codecs and rates of what is
/// in it. No picture is made larger than it is.
@interface QTExportOptions : NSObject <NSCopying>
/// The names of all the ways there are.
+ (NSArray *)allExportOptionsIdentifiers;
/// The names of those that export something of a movie: all that have a picture for one with a
/// picture or sound, and all of them for one with sound.
+ (NSArray *)exportOptionsIdentifiersCompatibleWithMovie:(QTMovie *)movie;
/// A name to show people, or nil for a way there is not.
+ (nullable NSString *)localizedNameForExportOptionsIdentifier:(NSString *)identifier;
/// The options with a name, or nil if there are none.
+ (nullable id)exportOptionsWithIdentifier:(NSString *)identifier;
/// The largest size, and the codecs and rates, for people to read.
- (nullable NSString *)localizedExportOptionsSummary;
/// The uniform type identifiers a file may have, the best first.
- (NSArray *)recommendedFileTypesForExportedFile;
@end

NS_ASSUME_NONNULL_END
