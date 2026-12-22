// The constants CoreFoundation exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <CoreFoundation/CoreFoundation.h>
#import <CoreFoundation/CFArray.h>
#import <CoreFoundation/CFAttributedString.h>
#import <CoreFoundation/CFAvailability.h>
#import <CoreFoundation/CFBag.h>
#import <CoreFoundation/CFBase.h>
#import <CoreFoundation/CFBinaryHeap.h>
#import <CoreFoundation/CFBitVector.h>
#import <CoreFoundation/CFBundle.h>
#import <CoreFoundation/CFByteOrder.h>
#import <CoreFoundation/CFCGTypes.h>
#import <CoreFoundation/CFCalendar.h>
#import <CoreFoundation/CFCharacterSet.h>
#import <CoreFoundation/CFData.h>
#import <CoreFoundation/CFDate.h>
#import <CoreFoundation/CFDateFormatter.h>
#import <CoreFoundation/CFDictionary.h>
#import <CoreFoundation/CFError.h>
#import <CoreFoundation/CFFileDescriptor.h>
#import <CoreFoundation/CFFileSecurity.h>
#import <CoreFoundation/CFLocale.h>
#import <CoreFoundation/CFMachPort.h>
#import <CoreFoundation/CFMessagePort.h>
#import <CoreFoundation/CFNotificationCenter.h>
#import <CoreFoundation/CFNumber.h>
#import <CoreFoundation/CFNumberFormatter.h>
#import <CoreFoundation/CFPlugIn.h>
#import <CoreFoundation/CFPlugInCOM.h>
#import <CoreFoundation/CFPreferences.h>
#import <CoreFoundation/CFPropertyList.h>
#import <CoreFoundation/CFRunLoop.h>
#import <CoreFoundation/CFSet.h>
#import <CoreFoundation/CFSocket.h>
#import <CoreFoundation/CFStream.h>
#import <CoreFoundation/CFString.h>
#import <CoreFoundation/CFStringEncodingExt.h>
#import <CoreFoundation/CFStringTokenizer.h>
#import <CoreFoundation/CFTimeZone.h>
#import <CoreFoundation/CFTree.h>
#import <CoreFoundation/CFURL.h>
#import <CoreFoundation/CFURLAccess.h>
#import <CoreFoundation/CFURLEnumerator.h>
#import <CoreFoundation/CFUUID.h>
#import <CoreFoundation/CFUserNotification.h>
#import <CoreFoundation/CFUtilities.h>
#import <CoreFoundation/CFXMLNode.h>
#import <CoreFoundation/CFXMLParser.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

// Every constant string points here for its class, which there is none of yet.
void *__CFConstantStringClassReference[24];
const CFTimeInterval kCFAbsoluteTimeIntervalSince1904 = 3061152000;
const CFTimeInterval kCFAbsoluteTimeIntervalSince1970 = 978307200;
const CFAllocatorRef kCFAllocatorDefault;
const CFAllocatorRef kCFAllocatorMalloc;
const CFAllocatorRef kCFAllocatorMallocZone;
const CFAllocatorRef kCFAllocatorNull;
const CFAllocatorRef kCFAllocatorSystemDefault;
const CFAllocatorRef kCFAllocatorUseContext;
const CFCalendarIdentifier kCFBanglaCalendar = CFSTR("bangla");
const CFBooleanRef kCFBooleanFalse;
const CFBooleanRef kCFBooleanTrue;
const CFCalendarIdentifier kCFBuddhistCalendar = CFSTR("buddhist");
const CFStringRef kCFBundleDevelopmentRegionKey = CFSTR("CFBundleDevelopmentRegion");
const CFStringRef kCFBundleExecutableKey = CFSTR("CFBundleExecutable");
const CFStringRef kCFBundleIdentifierKey = CFSTR("CFBundleIdentifier");
const CFStringRef kCFBundleInfoDictionaryVersionKey = CFSTR("CFBundleInfoDictionaryVersion");
const CFStringRef kCFBundleLocalizationsKey = CFSTR("CFBundleLocalizations");
const CFStringRef kCFBundleNameKey = CFSTR("CFBundleName");
const CFStringRef kCFBundleVersionKey = CFSTR("CFBundleVersion");
const CFCalendarIdentifier kCFChineseCalendar = CFSTR("chinese");
const CFBagCallBacks kCFCopyStringBagCallBacks;
const CFDictionaryKeyCallBacks kCFCopyStringDictionaryKeyCallBacks;
const CFSetCallBacks kCFCopyStringSetCallBacks;
const double kCFCoreFoundationVersionNumber = 5027;
const CFCalendarIdentifier kCFDangiCalendar = CFSTR("dangi");
const CFDateFormatterKey kCFDateFormatterAMSymbol = CFSTR("kCFDateFormatterAMSymbolKey");
const CFDateFormatterKey kCFDateFormatterCalendar = CFSTR("kCFDateFormatterCalendarKey");
const CFDateFormatterKey kCFDateFormatterCalendarName = CFSTR("kCFDateFormatterCalendarIdentifierKey");
const CFDateFormatterKey kCFDateFormatterDefaultDate = CFSTR("kCFDateFormatterDefaultDateKey");
const CFDateFormatterKey kCFDateFormatterDefaultFormat = CFSTR("kCFDateFormatterDefaultFormatKey");
const CFDateFormatterKey kCFDateFormatterDoesRelativeDateFormattingKey = CFSTR("kCFDateFormatterDoesRelativeDateFormattingKey");
const CFDateFormatterKey kCFDateFormatterEraSymbols = CFSTR("kCFDateFormatterEraSymbolsKey");
const CFDateFormatterKey kCFDateFormatterGregorianStartDate = CFSTR("kCFDateFormatterGregorianStartDateKey");
const CFDateFormatterKey kCFDateFormatterIsLenient = CFSTR("kCFDateFormatterIsLenientKey");
const CFDateFormatterKey kCFDateFormatterLongEraSymbols = CFSTR("kCFDateFormatterLongEraSymbolsKey");
const CFDateFormatterKey kCFDateFormatterMonthSymbols = CFSTR("kCFDateFormatterMonthSymbolsKey");
const CFDateFormatterKey kCFDateFormatterPMSymbol = CFSTR("kCFDateFormatterPMSymbolKey");
const CFDateFormatterKey kCFDateFormatterQuarterSymbols = CFSTR("kCFDateFormatterQuarterSymbolsKey");
const CFDateFormatterKey kCFDateFormatterShortMonthSymbols = CFSTR("kCFDateFormatterShortMonthSymbolsKey");
const CFDateFormatterKey kCFDateFormatterShortQuarterSymbols = CFSTR("kCFDateFormatterShortQuarterSymbolsKey");
const CFDateFormatterKey kCFDateFormatterShortStandaloneMonthSymbols = CFSTR("kCFDateFormatterShortStandaloneMonthSymbolsKey");
const CFDateFormatterKey kCFDateFormatterShortStandaloneQuarterSymbols = CFSTR("kCFDateFormatterShortStandaloneQuarterSymbolsKey");
const CFDateFormatterKey kCFDateFormatterShortStandaloneWeekdaySymbols = CFSTR("kCFDateFormatterShortStandaloneWeekdaySymbolsKey");
const CFDateFormatterKey kCFDateFormatterShortWeekdaySymbols = CFSTR("kCFDateFormatterShortWeekdaySymbolsKey");
const CFDateFormatterKey kCFDateFormatterStandaloneMonthSymbols = CFSTR("kCFDateFormatterStandaloneMonthSymbolsKey");
const CFDateFormatterKey kCFDateFormatterStandaloneQuarterSymbols = CFSTR("kCFDateFormatterStandaloneQuarterSymbolsKey");
const CFDateFormatterKey kCFDateFormatterStandaloneWeekdaySymbols = CFSTR("kCFDateFormatterStandaloneWeekdaySymbolsKey");
const CFDateFormatterKey kCFDateFormatterTimeZone = CFSTR("kCFDateFormatterTimeZoneKey");
const CFDateFormatterKey kCFDateFormatterTwoDigitStartDate = CFSTR("kCFDateFormatterTwoDigitStartDateKey");
const CFDateFormatterKey kCFDateFormatterVeryShortMonthSymbols = CFSTR("kCFDateFormatterVeryShortMonthSymbolsKey");
const CFDateFormatterKey kCFDateFormatterVeryShortStandaloneMonthSymbols = CFSTR("kCFDateFormatterVeryShortStandaloneMonthSymbolsKey");
const CFDateFormatterKey kCFDateFormatterVeryShortStandaloneWeekdaySymbols = CFSTR("kCFDateFormatterVeryShortStandaloneWeekdaySymbolsKey");
const CFDateFormatterKey kCFDateFormatterVeryShortWeekdaySymbols = CFSTR("kCFDateFormatterVeryShortWeekdaySymbolsKey");
const CFDateFormatterKey kCFDateFormatterWeekdaySymbols = CFSTR("kCFDateFormatterWeekdaySymbolsKey");
const CFStringRef kCFErrorDescriptionKey = CFSTR("NSDescription");
const CFErrorDomain kCFErrorDomainCocoa = CFSTR("NSCocoaErrorDomain");
const CFErrorDomain kCFErrorDomainMach = CFSTR("NSMachErrorDomain");
const CFErrorDomain kCFErrorDomainOSStatus = CFSTR("NSOSStatusErrorDomain");
const CFErrorDomain kCFErrorDomainPOSIX = CFSTR("NSPOSIXErrorDomain");
const CFStringRef kCFErrorFilePathKey = CFSTR("NSFilePath");
const CFStringRef kCFErrorLocalizedDescriptionKey = CFSTR("NSLocalizedDescription");
const CFStringRef kCFErrorLocalizedFailureKey = CFSTR("NSLocalizedFailure");
const CFStringRef kCFErrorLocalizedFailureReasonKey = CFSTR("NSLocalizedFailureReason");
const CFStringRef kCFErrorLocalizedRecoverySuggestionKey = CFSTR("NSLocalizedRecoverySuggestion");
const CFStringRef kCFErrorURLKey = CFSTR("NSURL");
const CFStringRef kCFErrorUnderlyingErrorKey = CFSTR("NSUnderlyingError");
const CFCalendarIdentifier kCFGregorianCalendar = CFSTR("gregorian");
const CFCalendarIdentifier kCFGujaratiCalendar = CFSTR("gujarati");
const CFCalendarIdentifier kCFHebrewCalendar = CFSTR("hebrew");
const CFCalendarIdentifier kCFISO8601Calendar = CFSTR("iso8601");
const CFCalendarIdentifier kCFIndianCalendar = CFSTR("indian");
const CFCalendarIdentifier kCFIslamicCalendar = CFSTR("islamic");
const CFCalendarIdentifier kCFIslamicCivilCalendar = CFSTR("islamic-civil");
const CFCalendarIdentifier kCFIslamicTabularCalendar = CFSTR("islamic-tbla");
const CFCalendarIdentifier kCFIslamicUmmAlQuraCalendar = CFSTR("islamic-umalqura");
const CFCalendarIdentifier kCFJapaneseCalendar = CFSTR("japanese");
const CFCalendarIdentifier kCFKannadaCalendar = CFSTR("kannada");
const CFLocaleKey kCFLocaleAlternateQuotationBeginDelimiterKey = CFSTR("kCFLocaleAlternateQuotationBeginDelimiterKey");
const CFLocaleKey kCFLocaleAlternateQuotationEndDelimiterKey = CFSTR("kCFLocaleAlternateQuotationEndDelimiterKey");
const CFLocaleKey kCFLocaleCalendar = CFSTR("kCFLocaleCalendarKey");
const CFLocaleKey kCFLocaleCalendarIdentifier = CFSTR("calendar");
const CFLocaleKey kCFLocaleCollationIdentifier = CFSTR("collation");
const CFLocaleKey kCFLocaleCollatorIdentifier = CFSTR("kCFLocaleCollatorIdentifierKey");
const CFLocaleKey kCFLocaleCountryCode = CFSTR("kCFLocaleCountryCodeKey");
const CFLocaleKey kCFLocaleCurrencyCode = CFSTR("currency");
const CFLocaleKey kCFLocaleCurrencySymbol = CFSTR("kCFLocaleCurrencySymbolKey");
const CFNotificationName kCFLocaleCurrentLocaleDidChangeNotification = CFSTR("kCFLocaleCurrentLocaleDidChangeNotification");
const CFLocaleKey kCFLocaleDecimalSeparator = CFSTR("kCFLocaleDecimalSeparatorKey");
const CFLocaleKey kCFLocaleExemplarCharacterSet = CFSTR("kCFLocaleExemplarCharacterSetKey");
const CFLocaleKey kCFLocaleGroupingSeparator = CFSTR("kCFLocaleGroupingSeparatorKey");
const CFLocaleKey kCFLocaleIdentifier = CFSTR("kCFLocaleIdentifierKey");
const CFLocaleKey kCFLocaleLanguageCode = CFSTR("kCFLocaleLanguageCodeKey");
const CFLocaleKey kCFLocaleMeasurementSystem = CFSTR("kCFLocaleMeasurementSystemKey");
const CFLocaleKey kCFLocaleQuotationBeginDelimiterKey = CFSTR("kCFLocaleQuotationBeginDelimiterKey");
const CFLocaleKey kCFLocaleQuotationEndDelimiterKey = CFSTR("kCFLocaleQuotationEndDelimiterKey");
const CFLocaleKey kCFLocaleScriptCode = CFSTR("kCFLocaleScriptCodeKey");
const CFLocaleKey kCFLocaleUsesMetricSystem = CFSTR("kCFLocaleUsesMetricSystemKey");
const CFLocaleKey kCFLocaleVariantCode = CFSTR("kCFLocaleVariantCodeKey");
const CFCalendarIdentifier kCFMalayalamCalendar = CFSTR("malayalam");
const CFCalendarIdentifier kCFMarathiCalendar = CFSTR("marathi");
const CFNullRef kCFNull;
const CFNumberFormatterKey kCFNumberFormatterAlwaysShowDecimalSeparator = CFSTR("kCFNumberFormatterAlwaysShowDecimalSeparatorKey");
const CFNumberFormatterKey kCFNumberFormatterCurrencyCode = CFSTR("kCFNumberFormatterCurrencyCodeKey");
const CFNumberFormatterKey kCFNumberFormatterCurrencyDecimalSeparator = CFSTR("kCFNumberFormatterCurrencyDecimalSeparatorKey");
const CFNumberFormatterKey kCFNumberFormatterCurrencyGroupingSeparator = CFSTR("kCFNumberFormatterCurrencyGroupingSeparatorKey");
const CFNumberFormatterKey kCFNumberFormatterCurrencySymbol = CFSTR("kCFNumberFormatterCurrencySymbolKey");
const CFNumberFormatterKey kCFNumberFormatterDecimalSeparator = CFSTR("kCFNumberFormatterDecimalSeparatorKey");
const CFNumberFormatterKey kCFNumberFormatterDefaultFormat = CFSTR("kCFNumberFormatterDefaultFormatKey");
const CFNumberFormatterKey kCFNumberFormatterExponentSymbol = CFSTR("kCFNumberFormatterExponentSymbolKey");
const CFNumberFormatterKey kCFNumberFormatterFormatWidth = CFSTR("kCFNumberFormatterFormatWidthKey");
const CFNumberFormatterKey kCFNumberFormatterGroupingSeparator = CFSTR("kCFNumberFormatterGroupingSeparatorKey");
const CFNumberFormatterKey kCFNumberFormatterGroupingSize = CFSTR("kCFNumberFormatterGroupingSizeKey");
const CFNumberFormatterKey kCFNumberFormatterInfinitySymbol = CFSTR("kCFNumberFormatterInfinitySymbolKey");
const CFNumberFormatterKey kCFNumberFormatterInternationalCurrencySymbol = CFSTR("kCFNumberFormatterInternationalCurrencySymbolKey");
const CFNumberFormatterKey kCFNumberFormatterIsLenient = CFSTR("kCFNumberFormatterIsLenientKey");
const CFNumberFormatterKey kCFNumberFormatterMaxFractionDigits = CFSTR("kCFNumberFormatterMaxFractionDigitsKey");
const CFNumberFormatterKey kCFNumberFormatterMaxIntegerDigits = CFSTR("kCFNumberFormatterMaxIntegerDigitsKey");
const CFNumberFormatterKey kCFNumberFormatterMaxSignificantDigits = CFSTR("kCFNumberFormatterMaxSignificantDigitsKey");
const CFNumberFormatterKey kCFNumberFormatterMinFractionDigits = CFSTR("kCFNumberFormatterMinFractionDigitsKey");
const CFNumberFormatterKey kCFNumberFormatterMinGroupingDigits = CFSTR("kCFNumberFormatterMinGroupingDigitsKey");
const CFNumberFormatterKey kCFNumberFormatterMinIntegerDigits = CFSTR("kCFNumberFormatterMinIntegerDigitsKey");
const CFNumberFormatterKey kCFNumberFormatterMinSignificantDigits = CFSTR("kCFNumberFormatterMinSignificantDigitsKey");
const CFNumberFormatterKey kCFNumberFormatterMinusSign = CFSTR("kCFNumberFormatterMinusSignKey");
const CFNumberFormatterKey kCFNumberFormatterMultiplier = CFSTR("kCFNumberFormatterMultiplierKey");
const CFNumberFormatterKey kCFNumberFormatterNaNSymbol = CFSTR("kCFNumberFormatterNaNSymbolKey");
const CFNumberFormatterKey kCFNumberFormatterNegativePrefix = CFSTR("kCFNumberFormatterNegativePrefixKey");
const CFNumberFormatterKey kCFNumberFormatterNegativeSuffix = CFSTR("kCFNumberFormatterNegativeSuffixKey");
const CFNumberFormatterKey kCFNumberFormatterPaddingCharacter = CFSTR("kCFNumberFormatterPaddingCharacterKey");
const CFNumberFormatterKey kCFNumberFormatterPaddingPosition = CFSTR("kCFNumberFormatterPaddingPositionKey");
const CFNumberFormatterKey kCFNumberFormatterPerMillSymbol = CFSTR("kCFNumberFormatterPerMillSymbolKey");
const CFNumberFormatterKey kCFNumberFormatterPercentSymbol = CFSTR("kCFNumberFormatterPercentSymbolKey");
const CFNumberFormatterKey kCFNumberFormatterPlusSign = CFSTR("kCFNumberFormatterPlusSignKey");
const CFNumberFormatterKey kCFNumberFormatterPositivePrefix = CFSTR("kCFNumberFormatterPositivePrefixKey");
const CFNumberFormatterKey kCFNumberFormatterPositiveSuffix = CFSTR("kCFNumberFormatterPositiveSuffixKey");
const CFNumberFormatterKey kCFNumberFormatterRoundingIncrement = CFSTR("kCFNumberFormatterRoundingIncrementKey");
const CFNumberFormatterKey kCFNumberFormatterRoundingMode = CFSTR("kCFNumberFormatterRoundingModeKey");
const CFNumberFormatterKey kCFNumberFormatterSecondaryGroupingSize = CFSTR("kCFNumberFormatterSecondaryGroupingSizeKey");
const CFNumberFormatterKey kCFNumberFormatterUseGroupingSeparator = CFSTR("kCFNumberFormatterUseGroupingSeparatorKey");
const CFNumberFormatterKey kCFNumberFormatterUseSignificantDigits = CFSTR("kCFNumberFormatterUseSignificantDigitsKey");
const CFNumberFormatterKey kCFNumberFormatterZeroSymbol = CFSTR("kCFNumberFormatterZeroSymbolKey");
const CFNumberRef kCFNumberNaN;
const CFNumberRef kCFNumberNegativeInfinity;
const CFNumberRef kCFNumberPositiveInfinity;
const CFCalendarIdentifier kCFOdiaCalendar = CFSTR("odia");
const CFCalendarIdentifier kCFPersianCalendar = CFSTR("persian");
const CFStringRef kCFPlugInDynamicRegisterFunctionKey = CFSTR("CFPlugInDynamicRegisterFunction");
const CFStringRef kCFPlugInDynamicRegistrationKey = CFSTR("CFPlugInDynamicRegistration");
const CFStringRef kCFPlugInFactoriesKey = CFSTR("CFPlugInFactories");
const CFStringRef kCFPlugInTypesKey = CFSTR("CFPlugInTypes");
const CFStringRef kCFPlugInUnloadFunctionKey = CFSTR("CFPlugInUnloadFunction");
const CFStringRef _Nonnull kCFPreferencesAnyApplication = CFSTR("kCFPreferencesAnyApplication");
const CFStringRef _Nonnull kCFPreferencesAnyHost = CFSTR("kCFPreferencesAnyHost");
const CFStringRef _Nonnull kCFPreferencesAnyUser = CFSTR("kCFPreferencesAnyUser");
const CFStringRef _Nonnull kCFPreferencesCurrentApplication = CFSTR("kCFPreferencesCurrentApplication");
const CFStringRef _Nonnull kCFPreferencesCurrentHost = CFSTR("kCFPreferencesCurrentHost");
const CFStringRef _Nonnull kCFPreferencesCurrentUser = CFSTR("kCFPreferencesCurrentUser");
const CFCalendarIdentifier kCFRepublicOfChinaCalendar = CFSTR("roc");
const CFRunLoopMode kCFRunLoopCommonModes = CFSTR("kCFRunLoopCommonModes");
const CFRunLoopMode kCFRunLoopDefaultMode = CFSTR("kCFRunLoopDefaultMode");
const CFStringRef kCFSocketCommandKey = CFSTR("Command");
const CFStringRef kCFSocketErrorKey = CFSTR("Error");
const CFStringRef kCFSocketNameKey = CFSTR("Name");
const CFStringRef kCFSocketRegisterCommand = CFSTR("Register");
const CFStringRef kCFSocketResultKey = CFSTR("Result");
const CFStringRef kCFSocketRetrieveCommand = CFSTR("Retrieve");
const CFStringRef kCFSocketValueKey = CFSTR("Value");
const int kCFStreamErrorDomainSOCKS = 5;
const int kCFStreamErrorDomainSSL = 3;
CFStreamPropertyKey _Null_unspecified const kCFStreamPropertyAppendToFile = CFSTR("kCFStreamPropertyAppendToFile");
CFStreamPropertyKey _Null_unspecified const kCFStreamPropertyDataWritten = CFSTR("kCFStreamPropertyDataWritten");
CFStreamPropertyKey _Null_unspecified const kCFStreamPropertyFileCurrentOffset = CFSTR("kCFStreamPropertyFileCurrentOffset");
const CFStringRef kCFStreamPropertySOCKSPassword = CFSTR("kCFStreamPropertySOCKSPassword");
const CFStringRef kCFStreamPropertySOCKSProxy = CFSTR("kCFStreamPropertySOCKSProxy");
const CFStringRef kCFStreamPropertySOCKSProxyHost = CFSTR("SOCKSProxy");
const CFStringRef kCFStreamPropertySOCKSProxyPort = CFSTR("SOCKSPort");
const CFStringRef kCFStreamPropertySOCKSUser = CFSTR("kCFStreamPropertySOCKSUser");
const CFStringRef kCFStreamPropertySOCKSVersion = CFSTR("kCFStreamPropertySOCKSVersion");
const CFStringRef kCFStreamPropertyShouldCloseNativeSocket = CFSTR("kCFStreamPropertyShouldCloseNativeSocket");
CFStreamPropertyKey _Null_unspecified const kCFStreamPropertySocketNativeHandle = CFSTR("kCFStreamPropertySocketNativeHandle");
CFStreamPropertyKey _Null_unspecified const kCFStreamPropertySocketRemoteHostName = CFSTR("kCFStreamPropertySocketRemoteHostName");
CFStreamPropertyKey _Null_unspecified const kCFStreamPropertySocketRemotePortNumber = CFSTR("kCFStreamPropertySocketRemotePortNumber");
const CFStringRef kCFStreamPropertySocketSecurityLevel = CFSTR("kCFStreamPropertySocketSecurityLevel");
const CFStringRef kCFStreamSocketSOCKSVersion4 = CFSTR("kCFStreamSocketSOCKSVersion4");
const CFStringRef kCFStreamSocketSOCKSVersion5 = CFSTR("kCFStreamSocketSOCKSVersion5");
const CFStringRef kCFStreamSocketSecurityLevelNegotiatedSSL = CFSTR("kCFStreamSocketSecurityLevelNegotiatedSSL");
const CFStringRef kCFStreamSocketSecurityLevelNone = CFSTR("kCFStreamSocketSecurityLevelNone");
const CFStringRef kCFStreamSocketSecurityLevelSSLv2 = CFSTR("kCFStreamSocketSecurityLevelSSLv2");
const CFStringRef kCFStreamSocketSecurityLevelSSLv3 = CFSTR("kCFStreamSocketSecurityLevelSSLv3");
const CFStringRef kCFStreamSocketSecurityLevelTLSv1 = CFSTR("kCFStreamSocketSecurityLevelTLSv1");
const CFBinaryHeapCallBacks kCFStringBinaryHeapCallBacks;
const CFStringRef kCFStringTransformFullwidthHalfwidth = CFSTR(")kCFStringTransformFullwidthHalfwidth");
const CFStringRef kCFStringTransformHiraganaKatakana = CFSTR(")kCFStringTransformHiraganaKatakana");
const CFStringRef kCFStringTransformLatinArabic = CFSTR(")kCFStringTransformLatinArabic");
const CFStringRef kCFStringTransformLatinCyrillic = CFSTR(")kCFStringTransformLatinCyrillic");
const CFStringRef kCFStringTransformLatinGreek = CFSTR(")kCFStringTransformLatinGreek");
const CFStringRef kCFStringTransformLatinHangul = CFSTR(")kCFStringTransformLatinHangul");
const CFStringRef kCFStringTransformLatinHebrew = CFSTR(")kCFStringTransformLatinHebrew");
const CFStringRef kCFStringTransformLatinHiragana = CFSTR(")kCFStringTransformLatinHiragana");
const CFStringRef kCFStringTransformLatinKatakana = CFSTR(")kCFStringTransformLatinKatakana");
const CFStringRef kCFStringTransformLatinThai = CFSTR(")kCFStringTransformLatinThai");
const CFStringRef kCFStringTransformMandarinLatin = CFSTR(")kCFStringTransformMandarinLatin");
const CFStringRef kCFStringTransformStripCombiningMarks = CFSTR(")kCFStringTransformStripCombiningMarks");
const CFStringRef kCFStringTransformStripDiacritics = CFSTR(")kCFStringTransformStripDiacritics");
const CFStringRef kCFStringTransformToLatin = CFSTR(")kCFStringTransformToLatin");
const CFStringRef kCFStringTransformToUnicodeName = CFSTR(")kCFStringTransformToUnicodeName");
const CFStringRef kCFStringTransformToXMLHex = CFSTR(")kCFStringTransformToXMLHex");
const CFCalendarIdentifier kCFTamilCalendar = CFSTR("tamil");
const CFCalendarIdentifier kCFTeluguCalendar = CFSTR("telugu");
const CFNotificationName kCFTimeZoneSystemTimeZoneDidChangeNotification = CFSTR("kCFTimeZoneSystemTimeZoneDidChangeNotification");
const CFArrayCallBacks kCFTypeArrayCallBacks;
const CFBagCallBacks kCFTypeBagCallBacks;
const CFDictionaryKeyCallBacks kCFTypeDictionaryKeyCallBacks;
const CFDictionaryValueCallBacks kCFTypeDictionaryValueCallBacks;
const CFSetCallBacks kCFTypeSetCallBacks;
const CFStringRef kCFURLAddedToDirectoryDateKey = CFSTR("NSURLAddedToDirectoryDateKey");
const CFStringRef kCFURLApplicationIsScriptableKey = CFSTR("NSURLApplicationIsScriptableKey");
const CFStringRef kCFURLAttributeModificationDateKey = CFSTR("NSURLAttributeModificationDateKey");
const CFStringRef kCFURLCanonicalPathKey = CFSTR("NSURLCanonicalPathKey");
const CFStringRef kCFURLContentAccessDateKey = CFSTR("NSURLContentAccessDateKey");
const CFStringRef kCFURLContentModificationDateKey = CFSTR("NSURLContentModificationDateKey");
const CFStringRef kCFURLCreationDateKey = CFSTR("NSURLCreationDateKey");
const CFStringRef kCFURLCustomIconKey = CFSTR("kCFURLCustomIconKey");
const CFStringRef kCFURLDirectoryEntryCountKey = CFSTR("NSURLDirectoryEntryCountKey");
const CFStringRef kCFURLDocumentIdentifierKey = CFSTR("NSURLDocumentIdentifierKey");
const CFStringRef kCFURLEffectiveIconKey = CFSTR("kCFURLEffectiveIconKey");
const CFStringRef kCFURLFileAllocatedSizeKey = CFSTR("NSURLFileAllocatedSizeKey");
const CFStringRef kCFURLFileContentIdentifierKey = CFSTR("NSURLFileContentIdentifierKey");
const CFStringRef kCFURLFileDirectoryContents = CFSTR("kCFURLFileDirectoryContents");
const CFStringRef kCFURLFileExists = CFSTR("kCFURLFileExists");
const CFStringRef kCFURLFileIdentifierKey = CFSTR("NSURLFileIdentifierKey");
const CFStringRef kCFURLFileLastModificationTime = CFSTR("kCFURLFileLastModificationTime");
const CFStringRef kCFURLFileLength = CFSTR("kCFURLFileLength");
const CFStringRef kCFURLFileOwnerID = CFSTR("kCFURLFileOwnerID");
const CFStringRef kCFURLFilePOSIXMode = CFSTR("kCFURLFilePOSIXMode");
const CFStringRef kCFURLFileResourceIdentifierKey = CFSTR("NSURLFileResourceIdentifierKey");
const CFStringRef kCFURLFileResourceTypeBlockSpecial = CFSTR("NSURLFileResourceTypeBlockSpecial");
const CFStringRef kCFURLFileResourceTypeCharacterSpecial = CFSTR("NSURLFileResourceTypeCharacterSpecial");
const CFStringRef kCFURLFileResourceTypeDirectory = CFSTR("NSURLFileResourceTypeDirectory");
const CFStringRef kCFURLFileResourceTypeKey = CFSTR("NSURLFileResourceTypeKey");
const CFStringRef kCFURLFileResourceTypeNamedPipe = CFSTR("NSURLFileResourceTypeNamedPipe");
const CFStringRef kCFURLFileResourceTypeRegular = CFSTR("NSURLFileResourceTypeRegular");
const CFStringRef kCFURLFileResourceTypeSocket = CFSTR("NSURLFileResourceTypeSocket");
const CFStringRef kCFURLFileResourceTypeSymbolicLink = CFSTR("NSURLFileResourceTypeSymbolicLink");
const CFStringRef kCFURLFileResourceTypeUnknown = CFSTR("NSURLFileResourceTypeUnknown");
const CFStringRef kCFURLFileSecurityKey = CFSTR("NSURLFileSecurityKey");
const CFStringRef kCFURLFileSizeKey = CFSTR("NSURLFileSizeKey");
const CFStringRef kCFURLGenerationIdentifierKey = CFSTR("NSURLGenerationIdentifierKey");
const CFStringRef kCFURLHTTPStatusCode = CFSTR("kCFURLHTTPStatusCode");
const CFStringRef kCFURLHTTPStatusLine = CFSTR("kCFURLHTTPStatusLine");
const CFStringRef kCFURLHasHiddenExtensionKey = CFSTR("NSURLHasHiddenExtensionKey");
const CFStringRef kCFURLIsAliasFileKey = CFSTR("NSURLIsAliasFileKey");
const CFStringRef kCFURLIsApplicationKey = CFSTR("_NSURLIsApplicationKey");
const CFStringRef kCFURLIsDirectoryKey = CFSTR("NSURLIsDirectoryKey");
const CFStringRef kCFURLIsExcludedFromBackupKey = CFSTR("NSURLIsExcludedFromBackupKey");
const CFStringRef kCFURLIsExecutableKey = CFSTR("NSURLIsExecutableKey");
const CFStringRef kCFURLIsHiddenKey = CFSTR("NSURLIsHiddenKey");
const CFStringRef kCFURLIsMountTriggerKey = CFSTR("NSURLIsMountTriggerKey");
const CFStringRef kCFURLIsPackageKey = CFSTR("NSURLIsPackageKey");
const CFStringRef kCFURLIsPurgeableKey = CFSTR("NSURLIsPurgeableKey");
const CFStringRef kCFURLIsReadableKey = CFSTR("NSURLIsReadableKey");
const CFStringRef kCFURLIsRegularFileKey = CFSTR("NSURLIsRegularFileKey");
const CFStringRef kCFURLIsSparseKey = CFSTR("NSURLIsSparseKey");
const CFStringRef kCFURLIsSymbolicLinkKey = CFSTR("NSURLIsSymbolicLinkKey");
const CFStringRef kCFURLIsSystemImmutableKey = CFSTR("NSURLIsSystemImmutableKey");
const CFStringRef kCFURLIsUbiquitousItemKey = CFSTR("NSURLIsUbiquitousItemKey");
const CFStringRef kCFURLIsUserImmutableKey = CFSTR("NSURLIsUserImmutableKey");
const CFStringRef kCFURLIsVolumeKey = CFSTR("NSURLIsVolumeKey");
const CFStringRef kCFURLIsWritableKey = CFSTR("NSURLIsWritableKey");
const CFStringRef kCFURLKeysOfUnsetValuesKey = CFSTR("NSURLKeysOfUnsetValuesKey");
const CFStringRef kCFURLLabelColorKey = CFSTR("kCFURLLabelColorKey");
const CFStringRef kCFURLLabelNumberKey = CFSTR("NSURLLabelNumberKey");
const CFStringRef kCFURLLinkCountKey = CFSTR("NSURLLinkCountKey");
const CFStringRef kCFURLLocalizedLabelKey = CFSTR("NSURLLocalizedLabelKey");
const CFStringRef kCFURLLocalizedNameKey = CFSTR("NSURLLocalizedNameKey");
const CFStringRef kCFURLLocalizedTypeDescriptionKey = CFSTR("NSURLLocalizedTypeDescriptionKey");
const CFStringRef kCFURLMayHaveExtendedAttributesKey = CFSTR("NSURLMayHaveExtendedAttributesKey");
const CFStringRef kCFURLMayShareFileContentKey = CFSTR("NSURLMayShareFileContentKey");
const CFStringRef kCFURLNameKey = CFSTR("NSURLNameKey");
const CFStringRef kCFURLParentDirectoryURLKey = CFSTR("NSURLParentDirectoryURLKey");
const CFStringRef kCFURLPathKey = CFSTR("_NSURLPathKey");
const CFStringRef kCFURLPreferredIOBlockSizeKey = CFSTR("NSURLPreferredIOBlockSizeKey");
const CFStringRef kCFURLQuarantinePropertiesKey = CFSTR("NSURLQuarantinePropertiesKey");
const CFStringRef kCFURLTagNamesKey = CFSTR("NSURLTagNamesKey");
const CFStringRef kCFURLTotalFileAllocatedSizeKey = CFSTR("NSURLTotalFileAllocatedSizeKey");
const CFStringRef kCFURLTotalFileSizeKey = CFSTR("NSURLTotalFileSizeKey");
const CFStringRef kCFURLTypeIdentifierKey = CFSTR("NSURLTypeIdentifierKey");
const CFStringRef kCFURLUbiquitousItemDownloadingErrorKey = CFSTR("NSURLUbiquitousItemDownloadingErrorKey");
const CFStringRef kCFURLUbiquitousItemDownloadingStatusCurrent = CFSTR("NSURLUbiquitousItemDownloadingStatusCurrent");
const CFStringRef kCFURLUbiquitousItemDownloadingStatusDownloaded = CFSTR("NSURLUbiquitousItemDownloadingStatusDownloaded");
const CFStringRef kCFURLUbiquitousItemDownloadingStatusKey = CFSTR("NSURLUbiquitousItemDownloadingStatusKey");
const CFStringRef kCFURLUbiquitousItemDownloadingStatusNotDownloaded = CFSTR("NSURLUbiquitousItemDownloadingStatusNotDownloaded");
const CFStringRef kCFURLUbiquitousItemHasUnresolvedConflictsKey = CFSTR("NSURLUbiquitousItemHasUnresolvedConflictsKey");
const CFStringRef kCFURLUbiquitousItemIsDownloadedKey = CFSTR("NSURLUbiquitousItemIsDownloadedKey");
const CFStringRef kCFURLUbiquitousItemIsDownloadingKey = CFSTR("NSURLUbiquitousItemIsDownloadingKey");
const CFStringRef kCFURLUbiquitousItemIsExcludedFromSyncKey = CFSTR("NSURLUbiquitousItemIsExcludedFromSyncKey");
const CFStringRef kCFURLUbiquitousItemIsSyncPausedKey = CFSTR("NSURLUbiquitousItemIsSyncPausedKey");
const CFStringRef kCFURLUbiquitousItemIsUploadedKey = CFSTR("NSURLUbiquitousItemIsUploadedKey");
const CFStringRef kCFURLUbiquitousItemIsUploadingKey = CFSTR("NSURLUbiquitousItemIsUploadingKey");
const CFStringRef kCFURLUbiquitousItemPercentDownloadedKey = CFSTR("NSURLUbiquitousItemPercentDownloadedKey");
const CFStringRef kCFURLUbiquitousItemPercentUploadedKey = CFSTR("NSURLUbiquitousItemPercentUploadedKey");
const CFStringRef kCFURLUbiquitousItemSupportedSyncControlsKey = CFSTR("NSURLUbiquitousItemSupportedSyncControlsKey");
const CFStringRef kCFURLUbiquitousItemUploadingErrorKey = CFSTR("NSURLUbiquitousItemUploadingErrorKey");
const CFStringRef kCFURLVolumeAvailableCapacityForImportantUsageKey = CFSTR("NSURLVolumeAvailableCapacityForImportantUsageKey");
const CFStringRef kCFURLVolumeAvailableCapacityForOpportunisticUsageKey = CFSTR("NSURLVolumeAvailableCapacityForOpportunisticUsageKey");
const CFStringRef kCFURLVolumeAvailableCapacityKey = CFSTR("NSURLVolumeAvailableCapacityKey");
const CFStringRef kCFURLVolumeCreationDateKey = CFSTR("NSURLVolumeCreationDateKey");
const CFStringRef kCFURLVolumeIdentifierKey = CFSTR("NSURLVolumeIdentifierKey");
const CFStringRef kCFURLVolumeIsAutomountedKey = CFSTR("NSURLVolumeIsAutomountedKey");
const CFStringRef kCFURLVolumeIsBrowsableKey = CFSTR("NSURLVolumeIsBrowsableKey");
const CFStringRef kCFURLVolumeIsEjectableKey = CFSTR("NSURLVolumeIsEjectableKey");
const CFStringRef kCFURLVolumeIsEncryptedKey = CFSTR("NSURLVolumeIsEncryptedKey");
const CFStringRef kCFURLVolumeIsInternalKey = CFSTR("NSURLVolumeIsInternalKey");
const CFStringRef kCFURLVolumeIsJournalingKey = CFSTR("NSURLVolumeIsJournalingKey");
const CFStringRef kCFURLVolumeIsLocalKey = CFSTR("NSURLVolumeIsLocalKey");
const CFStringRef kCFURLVolumeIsReadOnlyKey = CFSTR("NSURLVolumeIsReadOnlyKey");
const CFStringRef kCFURLVolumeIsRemovableKey = CFSTR("NSURLVolumeIsRemovableKey");
const CFStringRef kCFURLVolumeIsRootFileSystemKey = CFSTR("NSURLVolumeIsRootFileSystemKey");
const CFStringRef kCFURLVolumeLocalizedFormatDescriptionKey = CFSTR("NSURLVolumeLocalizedFormatDescriptionKey");
const CFStringRef kCFURLVolumeLocalizedNameKey = CFSTR("NSURLVolumeLocalizedNameKey");
const CFStringRef kCFURLVolumeMaximumFileSizeKey = CFSTR("NSURLVolumeMaximumFileSizeKey");
const CFStringRef kCFURLVolumeMountFromLocationKey = CFSTR("NSURLVolumeMountFromLocationKey");
const CFStringRef kCFURLVolumeNameKey = CFSTR("NSURLVolumeNameKey");
const CFStringRef kCFURLVolumeResourceCountKey = CFSTR("NSURLVolumeResourceCountKey");
const CFStringRef kCFURLVolumeSubtypeKey = CFSTR("NSURLVolumeSubtypeKey");
const CFStringRef kCFURLVolumeSupportsAccessPermissionsKey = CFSTR("NSURLVolumeSupportsAccessPermissionsKey");
const CFStringRef kCFURLVolumeSupportsAdvisoryFileLockingKey = CFSTR("NSURLVolumeSupportsAdvisoryFileLockingKey");
const CFStringRef kCFURLVolumeSupportsCasePreservedNamesKey = CFSTR("NSURLVolumeSupportsCasePreservedNamesKey");
const CFStringRef kCFURLVolumeSupportsCaseSensitiveNamesKey = CFSTR("NSURLVolumeSupportsCaseSensitiveNamesKey");
const CFStringRef kCFURLVolumeSupportsCompressionKey = CFSTR("NSURLVolumeSupportsCompressionKey");
const CFStringRef kCFURLVolumeSupportsExclusiveRenamingKey = CFSTR("NSURLVolumeSupportsExclusiveRenamingKey");
const CFStringRef kCFURLVolumeSupportsExtendedSecurityKey = CFSTR("NSURLVolumeSupportsExtendedSecurityKey");
const CFStringRef kCFURLVolumeSupportsFileCloningKey = CFSTR("NSURLVolumeSupportsFileCloningKey");
const CFStringRef kCFURLVolumeSupportsFileProtectionKey = CFSTR("NSURLVolumeSupportsFileProtectionKey");
const CFStringRef kCFURLVolumeSupportsHardLinksKey = CFSTR("NSURLVolumeSupportsHardLinksKey");
const CFStringRef kCFURLVolumeSupportsImmutableFilesKey = CFSTR("NSURLVolumeSupportsImmutableFilesKey");
const CFStringRef kCFURLVolumeSupportsJournalingKey = CFSTR("NSURLVolumeSupportsJournalingKey");
const CFStringRef kCFURLVolumeSupportsPersistentIDsKey = CFSTR("NSURLVolumeSupportsPersistentIDsKey");
const CFStringRef kCFURLVolumeSupportsRenamingKey = CFSTR("NSURLVolumeSupportsRenamingKey");
const CFStringRef kCFURLVolumeSupportsRootDirectoryDatesKey = CFSTR("NSURLVolumeSupportsRootDirectoryDatesKey");
const CFStringRef kCFURLVolumeSupportsSparseFilesKey = CFSTR("NSURLVolumeSupportsSparseFilesKey");
const CFStringRef kCFURLVolumeSupportsSwapRenamingKey = CFSTR("NSURLVolumeSupportsSwapRenamingKey");
const CFStringRef kCFURLVolumeSupportsSymbolicLinksKey = CFSTR("NSURLVolumeSupportsSymbolicLinksKey");
const CFStringRef kCFURLVolumeSupportsVolumeSizesKey = CFSTR("NSURLVolumeSupportsVolumeSizesKey");
const CFStringRef kCFURLVolumeSupportsZeroRunsKey = CFSTR("NSURLVolumeSupportsZeroRunsKey");
const CFStringRef kCFURLVolumeTotalCapacityKey = CFSTR("NSURLVolumeTotalCapacityKey");
const CFStringRef kCFURLVolumeTypeNameKey = CFSTR("NSURLVolumeTypeNameKey");
const CFStringRef kCFURLVolumeURLForRemountingKey = CFSTR("NSURLVolumeURLForRemountingKey");
const CFStringRef kCFURLVolumeURLKey = CFSTR("NSURLVolumeURLKey");
const CFStringRef kCFURLVolumeUUIDStringKey = CFSTR("NSURLVolumeUUIDStringKey");
const CFStringRef kCFUserNotificationAlertHeaderKey = CFSTR("AlertHeader");
const CFStringRef kCFUserNotificationAlertMessageKey = CFSTR("AlertMessage");
const CFStringRef kCFUserNotificationAlertTopMostKey = CFSTR("AlertTopMost");
const CFStringRef kCFUserNotificationAlternateButtonTitleKey = CFSTR("AlternateButtonTitle");
const CFStringRef kCFUserNotificationCheckBoxTitlesKey = CFSTR("CheckBoxTitles");
const CFStringRef kCFUserNotificationDefaultButtonTitleKey = CFSTR("DefaultButtonTitle");
const CFStringRef kCFUserNotificationIconURLKey = CFSTR("IconURL");
const CFStringRef kCFUserNotificationKeyboardTypesKey = CFSTR("KeyboardTypes");
const CFStringRef kCFUserNotificationLocalizationURLKey = CFSTR("LocalizationURL");
const CFStringRef kCFUserNotificationOtherButtonTitleKey = CFSTR("OtherButtonTitle");
const CFStringRef kCFUserNotificationPopUpSelectionKey = CFSTR("PopUpSelection");
const CFStringRef kCFUserNotificationPopUpTitlesKey = CFSTR("PopUpTitles");
const CFStringRef kCFUserNotificationProgressIndicatorValueKey = CFSTR("ProgressIndicatorValue");
const CFStringRef kCFUserNotificationSoundURLKey = CFSTR("SoundURL");
const CFStringRef kCFUserNotificationTextFieldTitlesKey = CFSTR("TextFieldTitles");
const CFStringRef kCFUserNotificationTextFieldValuesKey = CFSTR("TextFieldValues");
const CFCalendarIdentifier kCFVietnameseCalendar = CFSTR("vietnamese");
const CFCalendarIdentifier kCFVikramCalendar = CFSTR("vikram");
const CFStringRef kCFXMLTreeErrorDescription = CFSTR("kCFXMLTreeErrorDescription");
const CFStringRef kCFXMLTreeErrorLineNumber = CFSTR("kCFXMLTreeErrorLineNumber");
const CFStringRef kCFXMLTreeErrorLocation = CFSTR("kCFXMLTreeErrorLocation");
const CFStringRef kCFXMLTreeErrorStatusCode = CFSTR("kCFXMLTreeErrorStatusCode");
