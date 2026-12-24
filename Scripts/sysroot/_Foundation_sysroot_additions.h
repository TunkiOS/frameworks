/*
 * What the sysroot adds to PureDarwin's Foundation headers for Swift: the
 * declarations of the macOS SDK's Foundation that the Foundation overlay
 * (Overlays/Foundation and swift-foundation's sources) uses and these
 * headers lack, in the SDK's declaration forms; the protocols the SDK's
 * classes adopt that Swift relies on and these leave out; and, as
 * properties, what these headers declare only as accessor methods; and the SDK's macros
 * they lack, for headers written for it. Scripts/foundation-apinotes.py
 * then gives them the SDK's Swift names, and makes the accessor methods
 * the properties replace Swift-private. Darwin-sysroot.sh installs it in
 * Foundation.framework's headers, as a header of the Foundation module, and
 * Scripts/foundation-headers.py has Foundation.h include it.
 */
#ifndef _FOUNDATION_SYSROOT_ADDITIONS_H_
#define _FOUNDATION_SYSROOT_ADDITIONS_H_

#import <Foundation/Foundation.h>

/*
 * The macros of the SDK's Foundation that headers written for it use and
 * PureDarwin's lack, each as the compiler attribute it stands for.
 */
#ifndef NS_UNAVAILABLE
#define NS_UNAVAILABLE __attribute__((unavailable))
#endif
#ifndef NS_NOESCAPE
#define NS_NOESCAPE __attribute__((noescape))
#endif
#ifndef NS_REQUIRES_PROPERTY_DEFINITIONS
#define NS_REQUIRES_PROPERTY_DEFINITIONS __attribute__((objc_requires_property_definitions))
#endif
#ifndef NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
#define NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION __attribute__((objc_protocol_requires_explicit_implementation))
#endif
/* Atomic on macOS, which is all this sysroot is for. */
#ifndef NS_NONATOMIC_IOSONLY
#define NS_NONATOMIC_IOSONLY atomic
#endif
/* A class of the framework, visible outside it; the versions are not checked. */
#ifndef NS_CLASS_AVAILABLE
#define NS_CLASS_AVAILABLE(_mac, _ios) __attribute__((visibility("default")))
#endif
#ifndef NS_CLASS_AVAILABLE_MAC
#define NS_CLASS_AVAILABLE_MAC(_mac) __attribute__((visibility("default")))
#endif
#ifndef NS_EXTENSION_UNAVAILABLE
#define NS_EXTENSION_UNAVAILABLE(_message) __attribute__((availability(macos_app_extension, unavailable, message = _message)))
#endif
/* An error code's enumeration, of the form used with two arguments: its domain and its name. */
#ifndef NS_ERROR_ENUM
#define NS_ERROR_ENUM(_domain, _name) \
    enum _name : NSInteger _name; \
    enum __attribute__((ns_error_domain(_domain))) _name : NSInteger
#endif
/* What Swift is told of a declaration. */
#ifndef NS_SWIFT_BRIDGED_TYPEDEF
#define NS_SWIFT_BRIDGED_TYPEDEF __attribute__((swift_bridged_typedef))
#endif
#ifndef NS_SWIFT_NOTHROW
#define NS_SWIFT_NOTHROW __attribute__((swift_error(none)))
#endif
#ifndef NS_SWIFT_ASYNC_NAME
#define NS_SWIFT_ASYNC_NAME(_name) __attribute__((swift_async_name(#_name)))
#endif
#ifndef NS_SWIFT_DISABLE_ASYNC
#define NS_SWIFT_DISABLE_ASYNC __attribute__((swift_async(none)))
#endif
#ifndef NS_SWIFT_ASYNC_THROWS_ON_FALSE
#define NS_SWIFT_ASYNC_THROWS_ON_FALSE(_parameter) __attribute__((swift_async_error(zero_argument, _parameter)))
#endif
#ifndef NS_SWIFT_SENDABLE
#define NS_SWIFT_SENDABLE __attribute__((swift_attr("@Sendable")))
#endif
#ifndef NS_SWIFT_NONSENDABLE
#define NS_SWIFT_NONSENDABLE __attribute__((swift_attr("@_nonSendable")))
#endif
#ifndef NS_SWIFT_NONISOLATED
#define NS_SWIFT_NONISOLATED __attribute__((swift_attr("nonisolated")))
#endif
#ifndef NS_SWIFT_UI_ACTOR
#define NS_SWIFT_UI_ACTOR __attribute__((swift_attr("@MainActor")))
#endif
/*
 * A header's audited region. Its arguments say what is audited: here every
 * region assumes nonnull pointers, which each use names; what it says of
 * sendability is left to the declarations' own attributes.
 */
#ifndef NS_HEADER_AUDIT_BEGIN
#define NS_HEADER_AUDIT_BEGIN(...) _Pragma("clang assume_nonnull begin")
#define NS_HEADER_AUDIT_END(...) _Pragma("clang assume_nonnull end")
#endif

NS_ASSUME_NONNULL_BEGIN

@class NSAttributedStringMarkdownParsingOptions, NSAttributedStringMarkdownSourcePosition, NSPresentationIntent;

typedef NS_ENUM(NSInteger, NSAttributedStringMarkdownInterpretedSyntax) {
    NSAttributedStringMarkdownInterpretedSyntaxFull = 0,
    NSAttributedStringMarkdownInterpretedSyntaxInlineOnly = 1,
    NSAttributedStringMarkdownInterpretedSyntaxInlineOnlyPreservingWhitespace = 2,
};

typedef NS_ENUM(NSInteger, NSAttributedStringMarkdownParsingFailurePolicy) {
    NSAttributedStringMarkdownParsingFailureReturnError = 0,
    NSAttributedStringMarkdownParsingFailureReturnPartiallyParsedIfPossible = 1,
};

typedef NS_OPTIONS(NSUInteger, NSInlinePresentationIntent) {
    NSInlinePresentationIntentEmphasized = 1,
    NSInlinePresentationIntentStronglyEmphasized = 2,
    NSInlinePresentationIntentCode = 4,
    NSInlinePresentationIntentStrikethrough = 32,
    NSInlinePresentationIntentSoftBreak = 64,
    NSInlinePresentationIntentLineBreak = 128,
    NSInlinePresentationIntentInlineHTML = 256,
    NSInlinePresentationIntentBlockHTML = 512,
};

typedef NS_ENUM(NSInteger, NSPresentationIntentKind) {
    NSPresentationIntentKindParagraph = 0,
    NSPresentationIntentKindHeader = 1,
    NSPresentationIntentKindOrderedList = 2,
    NSPresentationIntentKindUnorderedList = 3,
    NSPresentationIntentKindListItem = 4,
    NSPresentationIntentKindCodeBlock = 5,
    NSPresentationIntentKindBlockQuote = 6,
    NSPresentationIntentKindThematicBreak = 7,
    NSPresentationIntentKindTable = 8,
    NSPresentationIntentKindTableHeaderRow = 9,
    NSPresentationIntentKindTableRow = 10,
    NSPresentationIntentKindTableCell = 11,
};

typedef NS_ENUM(NSInteger, NSPresentationIntentTableColumnAlignment) {
    NSPresentationIntentTableColumnAlignmentLeft = 0,
    NSPresentationIntentTableColumnAlignmentCenter = 1,
    NSPresentationIntentTableColumnAlignmentRight = 2,
};

typedef NS_ENUM(NSUInteger, NSKeyValueSetMutationKind) {
    NSKeyValueUnionSetMutation = 1,
    NSKeyValueMinusSetMutation = 2,
    NSKeyValueIntersectSetMutation = 3,
    NSKeyValueSetSetMutation = 4,
};

typedef NS_ENUM(NSUInteger, NSURLRequestAttribution) {
    NSURLRequestAttributionDeveloper = 0,
    NSURLRequestAttributionUser = 1,
};

typedef NSString *NSStringTransform;

typedef NS_OPTIONS(NSUInteger, NSDataSearchOptions) {
    NSDataSearchBackwards = 1,
    NSDataSearchAnchored = 2,
};
FOUNDATION_EXPORT const NSErrorUserInfoKey _Nonnull NSHelpAnchorErrorKey;
FOUNDATION_EXPORT NSString *const _Nonnull NSKeyedArchiveRootObjectKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLAddedToDirectoryDateKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLCanonicalPathKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLContentTypeKey;
FOUNDATION_EXPORT NSString *const _Nonnull NSURLErrorBackgroundTaskCancelledReasonKey;
FOUNDATION_EXPORT const NSErrorUserInfoKey _Nonnull NSURLErrorNetworkUnavailableReasonKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLFileContentIdentifierKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLFileResourceIdentifierKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLHasHiddenExtensionKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLIsAliasFileKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLIsExcludedFromBackupKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLIsUserImmutableKey;
FOUNDATION_EXPORT NSString *const _Nonnull NSURLSessionDownloadTaskResumeData;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLTotalFileAllocatedSizeKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLVolumeAvailableCapacityForImportantUsageKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLVolumeAvailableCapacityKey;
FOUNDATION_EXPORT const NSURLResourceKey _Nonnull NSURLVolumeTotalCapacityKey;
enum : NSInteger {
    NSURLErrorAppTransportSecurityRequiresSecureConnection = -1022,
    NSURLErrorBackgroundSessionInUseByAnotherProcess = -996,
    NSURLErrorBackgroundSessionRequiresSharedContainer = -995,
    NSURLErrorBackgroundSessionWasDisconnected = -997,
    NSURLErrorBadServerResponse = -1011,
    NSURLErrorCallIsActive = -1019,
    NSURLErrorCannotCloseFile = -3002,
    NSURLErrorCannotCreateFile = -3000,
    NSURLErrorCannotDecodeContentData = -1016,
    NSURLErrorCannotDecodeRawData = -1015,
    NSURLErrorCannotLoadFromNetwork = -2000,
    NSURLErrorCannotMoveFile = -3005,
    NSURLErrorCannotOpenFile = -3001,
    NSURLErrorCannotParseResponse = -1017,
    NSURLErrorCannotRemoveFile = -3004,
    NSURLErrorCannotWriteToFile = -3003,
    NSURLErrorClientCertificateRejected = -1205,
    NSURLErrorClientCertificateRequired = -1206,
    NSURLErrorDNSLookupFailed = -1006,
    NSURLErrorDataLengthExceedsMaximum = -1103,
    NSURLErrorDataNotAllowed = -1020,
    NSURLErrorDownloadDecodingFailedMidStream = -3006,
    NSURLErrorDownloadDecodingFailedToComplete = -3007,
    NSURLErrorInternationalRoamingOff = -1018,
    NSURLErrorRedirectToNonExistentLocation = -1010,
    NSURLErrorRequestBodyStreamExhausted = -1021,
    NSURLErrorResourceUnavailable = -1008,
    NSURLErrorServerCertificateHasBadDate = -1201,
    NSURLErrorServerCertificateHasUnknownRoot = -1203,
    NSURLErrorServerCertificateNotYetValid = -1204,
    NSURLErrorUserAuthenticationRequired = -1013,
    NSURLErrorUserCancelledAuthentication = -1012,
};
static const NSStringCompareOptions NSDiacriticInsensitiveSearch NS_SWIFT_NAME(NSString.CompareOptions.diacriticInsensitive) = 128;
static const NSStringCompareOptions NSForcedOrderingSearch NS_SWIFT_NAME(NSString.CompareOptions.forcedOrdering) = 512;
static const NSStringCompareOptions NSRegularExpressionSearch NS_SWIFT_NAME(NSString.CompareOptions.regularExpression) = 1024;
static const NSStringCompareOptions NSWidthInsensitiveSearch NS_SWIFT_NAME(NSString.CompareOptions.widthInsensitive) = 256;
@interface NSArray (_FoundationSysroot)
@property (readonly) NSUInteger count;
@end

@interface NSAttributedString (_FoundationSysroot)
- (instancetype _Nullable)initWithContentsOfMarkdownFileAtURL:(NSURL * _Nonnull)url options:(NSAttributedStringMarkdownParsingOptions * _Nullable)options baseURL:(NSURL * _Nullable)base error:(NSError * _Nullable * _Nullable)error;
- (instancetype _Nullable)initWithMarkdown:(NSData * _Nonnull)markdown options:(NSAttributedStringMarkdownParsingOptions * _Nullable)options baseURL:(NSURL * _Nullable)base error:(NSError * _Nullable * _Nullable)error;
- (instancetype _Nullable)initWithMarkdownString:(NSString * _Nonnull)string options:(NSAttributedStringMarkdownParsingOptions * _Nullable)options baseURL:(NSURL * _Nullable)base error:(NSError * _Nullable * _Nullable)error;
@property (readonly) NSUInteger length;
@property (readonly, copy) NSString * _Nonnull string;
@end

@interface NSAttributedStringMarkdownParsingOptions : NSObject <NSCopying>
- (instancetype _Nonnull)init;
@property () BOOL allowsExtendedAttributes;
@property () BOOL appliesSourcePositionAttributes;
@property () NSAttributedStringMarkdownParsingFailurePolicy failurePolicy;
@property () NSAttributedStringMarkdownInterpretedSyntax interpretedSyntax;
@property (copy) NSString * _Nullable languageCode;
@end

@interface NSAttributedStringMarkdownSourcePosition : NSObject <NSCopying, NSSecureCoding>
- (instancetype _Nonnull)initWithStartLine:(NSInteger)line startColumn:(NSInteger)column endLine:(NSInteger)line2 endColumn:(NSInteger)column2;
@property (readonly) NSInteger endColumn;
@property (readonly) NSInteger endLine;
@property (readonly) NSInteger startColumn;
@property (readonly) NSInteger startLine;
@end

@interface NSBundle (_FoundationSysroot)
@property (readonly, strong, class) NSBundle * _Nonnull mainBundle;
@property (readonly, copy) NSString * _Nonnull bundlePath;
@property (readonly, copy) NSString * _Nullable executablePath;
@end

@interface NSCharacterSet (_FoundationSysroot) <NSCopying, NSMutableCopying>
+ (NSCharacterSet * _Nonnull)characterSetWithBitmapRepresentation:(NSData * _Nonnull)representation;
+ (NSCharacterSet * _Nullable)characterSetWithContentsOfFile:(NSString * _Nonnull)file;
@property (readonly, copy, class) NSCharacterSet * _Nonnull alphanumericCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull capitalizedLetterCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull controlCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull decimalDigitCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull decomposableCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull illegalCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull letterCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull lowercaseLetterCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull newlineCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull nonBaseCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull punctuationCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull symbolCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull uppercaseLetterCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull whitespaceAndNewlineCharacterSet;
@property (readonly, copy, class) NSCharacterSet * _Nonnull whitespaceCharacterSet;
- (BOOL)hasMemberInPlane:(uint8_t)plane;
- (BOOL)isSupersetOfSet:(NSCharacterSet * _Nonnull)set;
@property (readonly, copy) NSData * _Nonnull bitmapRepresentation;
@property (readonly, copy) NSCharacterSet * _Nonnull invertedSet;
@end

@interface NSCoder (_FoundationSysroot)
@property (readonly, copy) NSError * _Nullable error;
@end

@interface NSData (_FoundationSysroot)
@property (readonly) const void *bytes;
@property (readonly) NSUInteger length;
@end

@interface NSDate (_FoundationSysroot)
@property (readonly) NSTimeInterval timeIntervalSinceReferenceDate;
@end

@interface NSDictionary (_FoundationSysroot) <NSFastEnumeration>
@property (readonly) NSUInteger count;
@end

@interface NSError (_FoundationSysroot)
+ (void)setUserInfoValueProviderForDomain:(NSErrorDomain _Nonnull)domain provider:(id _Nullable (^ _Nullable)(NSError * _Nonnull, NSErrorUserInfoKey _Nonnull))provider;
- (instancetype _Nonnull)initWithDomain:(NSErrorDomain _Nonnull)domain code:(NSInteger)code userInfo:(NSDictionary<NSErrorUserInfoKey,id> * _Nullable)info;
@property (readonly) NSInteger code;
@property (readonly, copy) NSErrorDomain _Nonnull domain;
@property (readonly, copy) NSString * _Nonnull localizedDescription;
@property (readonly, copy) NSDictionary<NSErrorUserInfoKey,id> * _Nonnull userInfo;
@end

@interface NSFileHandle (_FoundationSysroot)
@property (readonly) unsigned long long offsetInFile;
@end

@interface NSIndexPath (_FoundationSysroot)
@property (readonly) NSUInteger length;
@end

@interface NSIndexSet (_FoundationSysroot)
- (void)enumerateRangesUsingBlock:(void (^ _Nonnull)(NSRange, BOOL * _Nonnull))usingblock;
@end

@interface NSKeyedUnarchiver (_FoundationSysroot)
- (id _Nullable)decodeObjectForKey:(NSString * _Nonnull)key;
@end

@interface NSLocale (_FoundationSysroot)
@property (readonly, copy) NSString * _Nonnull localeIdentifier;
@end

@interface NSMeasurementFormatter : NSFormatter <NSSecureCoding>
- (NSString * _Nonnull)stringFromMeasurement:(NSMeasurement * _Nonnull)measurement;
@end

@interface NSMutableURLRequest (_FoundationSysroot)
@property (retain) NSInputStream * _Nullable HTTPBodyStream;
@property () BOOL HTTPShouldUsePipelining;
@property () BOOL allowsConstrainedNetworkAccess;
@property () BOOL allowsExpensiveNetworkAccess;
@property () BOOL assumesHTTP3Capable;
@property () NSURLRequestAttribution attribution;
@property () BOOL requiresDNSSECValidation;
@end

@interface NSNotification (_FoundationSysroot)
@property (readonly, retain) id _Nullable object;
@property (readonly, copy) NSDictionary * _Nullable userInfo;
@end

@interface NSObject (_FoundationSysroot)
- (void)didChange:(NSKeyValueChange)change valuesAtIndexes:(NSIndexSet * _Nonnull)indexes forKey:(NSString * _Nonnull)key;
- (void)didChangeValueForKey:(NSString * _Nonnull)key withSetMutation:(NSKeyValueSetMutationKind)mutation usingObjects:(NSSet * _Nonnull)objects;
- (void)willChange:(NSKeyValueChange)change valuesAtIndexes:(NSIndexSet * _Nonnull)indexes forKey:(NSString * _Nonnull)key;
- (void)willChangeValueForKey:(NSString * _Nonnull)key withSetMutation:(NSKeyValueSetMutationKind)mutation usingObjects:(NSSet * _Nonnull)objects;
@end

@interface NSPresentationIntent : NSObject <NSCopying, NSSecureCoding>
+ (NSPresentationIntent * _Nonnull)blockQuoteIntentWithIdentity:(NSInteger)identity nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)codeBlockIntentWithIdentity:(NSInteger)identity languageHint:(NSString * _Nullable)hint nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)headerIntentWithIdentity:(NSInteger)identity level:(NSInteger)level nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)listItemIntentWithIdentity:(NSInteger)identity ordinal:(NSInteger)ordinal nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)orderedListIntentWithIdentity:(NSInteger)identity nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)paragraphIntentWithIdentity:(NSInteger)identity nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)tableCellIntentWithIdentity:(NSInteger)identity column:(NSInteger)column nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)tableHeaderRowIntentWithIdentity:(NSInteger)identity nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)tableIntentWithIdentity:(NSInteger)identity columnCount:(NSInteger)count alignments:(NSArray<NSNumber *> * _Nonnull)alignments nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)tableRowIntentWithIdentity:(NSInteger)identity row:(NSInteger)row nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)thematicBreakIntentWithIdentity:(NSInteger)identity nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
+ (NSPresentationIntent * _Nonnull)unorderedListIntentWithIdentity:(NSInteger)identity nestedInsideIntent:(NSPresentationIntent * _Nullable)intent;
@property (readonly) NSInteger column;
@property (readonly) NSArray<NSNumber *> * _Nullable columnAlignments;
@property (readonly) NSInteger columnCount;
@property (readonly) NSInteger headerLevel;
@property (readonly) NSInteger identity;
@property (readonly) NSPresentationIntentKind intentKind;
@property (readonly, copy) NSString * _Nullable languageHint;
@property (readonly) NSInteger ordinal;
@property (readonly, strong) NSPresentationIntent * _Nullable parentIntent;
@property (readonly) NSInteger row;
@end

@interface NSScanner (_FoundationSysroot)
- (BOOL)scanHexDouble:(double * _Nullable)result;
- (BOOL)scanHexFloat:(float * _Nullable)result;
- (BOOL)scanHexLongLong:(unsigned long long * _Nullable)result;
- (BOOL)scanUnsignedLongLong:(unsigned long long * _Nullable)result;
@property (readonly, getter=isAtEnd) BOOL atEnd;
@property () NSUInteger scanLocation;
@property (readonly, copy) NSString * _Nonnull string;
@end

@interface NSSet (_FoundationSysroot)
@property (readonly) NSUInteger count;
@end

@interface NSSortDescriptor (_FoundationSysroot)
- (instancetype _Nonnull)initWithKey:(NSString * _Nullable)key ascending:(BOOL)ascending comparator:(NSComparator _Nonnull)comparator;
@end

@interface NSString (_FoundationSysroot)
+ (NSString * _Nonnull)localizedNameOfStringEncoding:(NSStringEncoding)encoding;
@property (readonly, class) const NSStringEncoding * _Nonnull availableStringEncodings;
@property (readonly, class) NSStringEncoding defaultCStringEncoding;
- (BOOL)canBeConvertedToEncoding:(NSStringEncoding)encoding;
- (NSString * _Nonnull)commonPrefixWithString:(NSString * _Nonnull)string options:(NSStringCompareOptions)options;
- (NSComparisonResult)compare:(NSString * _Nonnull)compare options:(NSStringCompareOptions)options range:(NSRange)range locale:(id _Nullable)locale;
- (void)enumerateSubstringsInRange:(NSRange)range options:(NSStringEnumerationOptions)options usingBlock:(void (^ _Nonnull)(NSString * _Nullable, NSRange, NSRange, BOOL * _Nonnull))usingblock;
- (BOOL)localizedCaseInsensitiveContainsString:(NSString * _Nonnull)string;
- (BOOL)localizedStandardContainsString:(NSString * _Nonnull)string;
- (NSRange)localizedStandardRangeOfString:(NSString * _Nonnull)string;
- (id _Nonnull)propertyList;
- (NSRange)rangeOfCharacterFromSet:(NSCharacterSet * _Nonnull)set options:(NSStringCompareOptions)options range:(NSRange)range;
- (NSRange)rangeOfComposedCharacterSequencesForRange:(NSRange)range;
- (NSRange)rangeOfString:(NSString * _Nonnull)string options:(NSStringCompareOptions)options range:(NSRange)range locale:(NSLocale * _Nullable)locale;
- (NSString * _Nullable)stringByApplyingTransform:(NSStringTransform _Nonnull)transform reverse:(BOOL)reverse;
- (NSString * _Nonnull)stringByFoldingWithOptions:(NSStringCompareOptions)options locale:(NSLocale * _Nullable)locale;
@property (readonly, copy) NSString * _Nonnull decomposedStringWithCanonicalMapping;
@property (readonly, copy) NSString * _Nonnull decomposedStringWithCompatibilityMapping;
@property (readonly) NSStringEncoding fastestEncoding;
@property (readonly) NSUInteger hash;
@property (readonly, copy) NSString * _Nonnull precomposedStringWithCanonicalMapping;
@property (readonly, copy) NSString * _Nonnull precomposedStringWithCompatibilityMapping;
@property (readonly) NSStringEncoding smallestEncoding;
@property (readonly, copy) NSString * _Nonnull stringByDeletingLastPathComponent;
@property (readonly, copy) NSString * _Nonnull stringByStandardizingPath;
@end

@interface NSTimeZone (_FoundationSysroot)
@property (readonly) NSInteger secondsFromGMT;
@end

@interface NSTimer (_FoundationSysroot)
@property () NSTimeInterval tolerance;
@end

@interface NSURL (_FoundationSysroot)
@property (readonly, copy) NSString * _Nullable absoluteString;
@property (readonly, copy) NSURL * _Nullable baseURL;
@property (readonly, copy) NSString * _Nonnull relativeString;
@end

@interface NSURLComponents (_FoundationSysroot)
- (instancetype _Nonnull)init;
@end

@interface NSURLSession (_FoundationSysroot)
- (NSURLSessionDownloadTask * _Nonnull)downloadTaskWithResumeData:(NSData * _Nonnull)data completionHandler:(void (^ _Nonnull)(NSURL * _Nullable, NSURLResponse * _Nullable, NSError * _Nullable))handler;
- (NSURLSessionUploadTask * _Nonnull)uploadTaskWithRequest:(NSURLRequest * _Nonnull)request fromFile:(NSURL * _Nonnull)file completionHandler:(void (^ _Nonnull)(NSData * _Nullable, NSURLResponse * _Nullable, NSError * _Nullable))handler;
@end

@interface NSURLSessionTask (_FoundationSysroot)
@property (retain) id<NSURLSessionTaskDelegate> _Nullable delegate;
@end

@interface NSUnitAngle (_FoundationSysroot)
@property (readonly, copy, class) NSUnitAngle * _Nonnull arcMinutes;
@property (readonly, copy, class) NSUnitAngle * _Nonnull arcSeconds;
@property (readonly, copy, class) NSUnitAngle * _Nonnull degrees;
@property (readonly, copy, class) NSUnitAngle * _Nonnull radians;
@property (readonly, copy, class) NSUnitAngle * _Nonnull revolutions;
@end

@interface NSUnitArea (_FoundationSysroot)
@property (readonly, copy, class) NSUnitArea * _Nonnull acres;
@property (readonly, copy, class) NSUnitArea * _Nonnull hectares;
@property (readonly, copy, class) NSUnitArea * _Nonnull squareCentimeters;
@property (readonly, copy, class) NSUnitArea * _Nonnull squareFeet;
@property (readonly, copy, class) NSUnitArea * _Nonnull squareInches;
@property (readonly, copy, class) NSUnitArea * _Nonnull squareKilometers;
@property (readonly, copy, class) NSUnitArea * _Nonnull squareMeters;
@property (readonly, copy, class) NSUnitArea * _Nonnull squareMiles;
@property (readonly, copy, class) NSUnitArea * _Nonnull squareYards;
@end

@interface NSUnitDuration (_FoundationSysroot)
@property (readonly, copy, class) NSUnitDuration * _Nonnull hours;
@property (readonly, copy, class) NSUnitDuration * _Nonnull microseconds;
@property (readonly, copy, class) NSUnitDuration * _Nonnull milliseconds;
@property (readonly, copy, class) NSUnitDuration * _Nonnull minutes;
@property (readonly, copy, class) NSUnitDuration * _Nonnull nanoseconds;
@property (readonly, copy, class) NSUnitDuration * _Nonnull seconds;
@end

@interface NSUnitEnergy (_FoundationSysroot)
@property (readonly, copy, class) NSUnitEnergy * _Nonnull calories;
@property (readonly, copy, class) NSUnitEnergy * _Nonnull joules;
@property (readonly, copy, class) NSUnitEnergy * _Nonnull kilocalories;
@property (readonly, copy, class) NSUnitEnergy * _Nonnull kilojoules;
@property (readonly, copy, class) NSUnitEnergy * _Nonnull kilowattHours;
@end

@interface NSUnitLength (_FoundationSysroot)
@property (readonly, copy, class) NSUnitLength * _Nonnull astronomicalUnits;
@property (readonly, copy, class) NSUnitLength * _Nonnull centimeters;
@property (readonly, copy, class) NSUnitLength * _Nonnull decimeters;
@property (readonly, copy, class) NSUnitLength * _Nonnull fathoms;
@property (readonly, copy, class) NSUnitLength * _Nonnull feet;
@property (readonly, copy, class) NSUnitLength * _Nonnull furlongs;
@property (readonly, copy, class) NSUnitLength * _Nonnull inches;
@property (readonly, copy, class) NSUnitLength * _Nonnull kilometers;
@property (readonly, copy, class) NSUnitLength * _Nonnull lightyears;
@property (readonly, copy, class) NSUnitLength * _Nonnull meters;
@property (readonly, copy, class) NSUnitLength * _Nonnull micrometers;
@property (readonly, copy, class) NSUnitLength * _Nonnull miles;
@property (readonly, copy, class) NSUnitLength * _Nonnull millimeters;
@property (readonly, copy, class) NSUnitLength * _Nonnull nanometers;
@property (readonly, copy, class) NSUnitLength * _Nonnull nauticalMiles;
@property (readonly, copy, class) NSUnitLength * _Nonnull parsecs;
@property (readonly, copy, class) NSUnitLength * _Nonnull picometers;
@property (readonly, copy, class) NSUnitLength * _Nonnull scandinavianMiles;
@property (readonly, copy, class) NSUnitLength * _Nonnull yards;
@end

@interface NSUnitMass (_FoundationSysroot)
@property (readonly, copy, class) NSUnitMass * _Nonnull carats;
@property (readonly, copy, class) NSUnitMass * _Nonnull grams;
@property (readonly, copy, class) NSUnitMass * _Nonnull kilograms;
@property (readonly, copy, class) NSUnitMass * _Nonnull metricTons;
@property (readonly, copy, class) NSUnitMass * _Nonnull micrograms;
@property (readonly, copy, class) NSUnitMass * _Nonnull milligrams;
@property (readonly, copy, class) NSUnitMass * _Nonnull ounces;
@property (readonly, copy, class) NSUnitMass * _Nonnull ouncesTroy;
@property (readonly, copy, class) NSUnitMass * _Nonnull poundsMass;
@property (readonly, copy, class) NSUnitMass * _Nonnull shortTons;
@property (readonly, copy, class) NSUnitMass * _Nonnull stones;
@end

@interface NSUnitPressure : NSDimension <NSSecureCoding>
@property (readonly, copy, class) NSUnitPressure * _Nonnull bars;
@property (readonly, copy, class) NSUnitPressure * _Nonnull hectopascals;
@property (readonly, copy, class) NSUnitPressure * _Nonnull inchesOfMercury;
@property (readonly, copy, class) NSUnitPressure * _Nonnull kilopascals;
@property (readonly, copy, class) NSUnitPressure * _Nonnull megapascals;
@property (readonly, copy, class) NSUnitPressure * _Nonnull millibars;
@property (readonly, copy, class) NSUnitPressure * _Nonnull millimetersOfMercury;
@property (readonly, copy, class) NSUnitPressure * _Nonnull poundsForcePerSquareInch;
@end

@interface NSUnitSpeed (_FoundationSysroot)
@property (readonly, copy, class) NSUnitSpeed * _Nonnull kilometersPerHour;
@property (readonly, copy, class) NSUnitSpeed * _Nonnull knots;
@property (readonly, copy, class) NSUnitSpeed * _Nonnull metersPerSecond;
@property (readonly, copy, class) NSUnitSpeed * _Nonnull milesPerHour;
@end

@interface NSUnitTemperature (_FoundationSysroot)
@property (readonly, copy, class) NSUnitTemperature * _Nonnull celsius;
@property (readonly, copy, class) NSUnitTemperature * _Nonnull fahrenheit;
@property (readonly, copy, class) NSUnitTemperature * _Nonnull kelvin;
@end

@interface NSUnitVolume (_FoundationSysroot)
@property (readonly, copy, class) NSUnitVolume * _Nonnull acreFeet;
@property (readonly, copy, class) NSUnitVolume * _Nonnull bushels;
@property (readonly, copy, class) NSUnitVolume * _Nonnull centiliters;
@property (readonly, copy, class) NSUnitVolume * _Nonnull cubicCentimeters;
@property (readonly, copy, class) NSUnitVolume * _Nonnull cubicFeet;
@property (readonly, copy, class) NSUnitVolume * _Nonnull cubicInches;
@property (readonly, copy, class) NSUnitVolume * _Nonnull cubicKilometers;
@property (readonly, copy, class) NSUnitVolume * _Nonnull cubicMeters;
@property (readonly, copy, class) NSUnitVolume * _Nonnull cubicMiles;
@property (readonly, copy, class) NSUnitVolume * _Nonnull cubicYards;
@property (readonly, copy, class) NSUnitVolume * _Nonnull cups;
@property (readonly, copy, class) NSUnitVolume * _Nonnull deciliters;
@property (readonly, copy, class) NSUnitVolume * _Nonnull fluidOunces;
@property (readonly, copy, class) NSUnitVolume * _Nonnull gallons;
@property (readonly, copy, class) NSUnitVolume * _Nonnull imperialGallons;
@property (readonly, copy, class) NSUnitVolume * _Nonnull liters;
@property (readonly, copy, class) NSUnitVolume * _Nonnull megaliters;
@property (readonly, copy, class) NSUnitVolume * _Nonnull metricCups;
@property (readonly, copy, class) NSUnitVolume * _Nonnull milliliters;
@property (readonly, copy, class) NSUnitVolume * _Nonnull pints;
@property (readonly, copy, class) NSUnitVolume * _Nonnull quarts;
@property (readonly, copy, class) NSUnitVolume * _Nonnull tablespoons;
@property (readonly, copy, class) NSUnitVolume * _Nonnull teaspoons;
@end

@interface NSValue (_FoundationSysroot)
- (void)getValue:(void * _Nonnull)value size:(NSUInteger)size;
@property (readonly) const char *objCType;
@end

/* What reports its progress adopts. */
@protocol NSProgressReporting <NSObject>
@property (readonly) NSProgress *progress;
@end

NS_ASSUME_NONNULL_END

#endif /* _FOUNDATION_SYSROOT_ADDITIONS_H_ */
