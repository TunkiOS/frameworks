// Placeholder bodies for what CoreFoundation declares and this repository has not written yet.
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

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreFoundation: %s is not implemented\n", name);
    abort();
}

CFAbsoluteTime CFAbsoluteTimeAddGregorianUnits(CFAbsoluteTime at, CFTimeZoneRef tz, CFGregorianUnits units) { Stop(__func__); }
CFAbsoluteTime CFAbsoluteTimeGetCurrent(void) { Stop(__func__); }
SInt32 CFAbsoluteTimeGetDayOfWeek(CFAbsoluteTime at, CFTimeZoneRef tz) { Stop(__func__); }
SInt32 CFAbsoluteTimeGetDayOfYear(CFAbsoluteTime at, CFTimeZoneRef tz) { Stop(__func__); }
CFGregorianUnits CFAbsoluteTimeGetDifferenceAsGregorianUnits(CFAbsoluteTime at1, CFAbsoluteTime at2, CFTimeZoneRef tz, CFOptionFlags unitFlags) { Stop(__func__); }
CFGregorianDate CFAbsoluteTimeGetGregorianDate(CFAbsoluteTime at, CFTimeZoneRef tz) { Stop(__func__); }
SInt32 CFAbsoluteTimeGetWeekOfYear(CFAbsoluteTime at, CFTimeZoneRef tz) { Stop(__func__); }
void *CFAllocatorAllocate(CFAllocatorRef allocator, CFIndex size, CFOptionFlags hint) { Stop(__func__); }
void *CFAllocatorAllocateBytes(CFAllocatorRef allocator, CFIndex size, CFOptionFlags hint) { Stop(__func__); }
void *CFAllocatorAllocateTyped(CFAllocatorRef allocator, CFIndex size, CFAllocatorTypeID descriptor, CFOptionFlags hint) { Stop(__func__); }
CFAllocatorRef CFAllocatorCreate(CFAllocatorRef allocator, CFAllocatorContext *context) { Stop(__func__); }
void CFAllocatorDeallocate(CFAllocatorRef allocator, void *ptr) { Stop(__func__); }
void CFAllocatorGetContext(CFAllocatorRef allocator, CFAllocatorContext *context) { Stop(__func__); }
CFAllocatorRef CFAllocatorGetDefault(void) { Stop(__func__); }
CFIndex CFAllocatorGetPreferredSizeForSize(CFAllocatorRef allocator, CFIndex size, CFOptionFlags hint) { Stop(__func__); }
CFTypeID CFAllocatorGetTypeID(void) { Stop(__func__); }
void *CFAllocatorReallocate(CFAllocatorRef allocator, void *ptr, CFIndex newsize, CFOptionFlags hint) { Stop(__func__); }
void *CFAllocatorReallocateBytes(CFAllocatorRef allocator, void *ptr, CFIndex newsize, CFOptionFlags hint) { Stop(__func__); }
void *CFAllocatorReallocateTyped(CFAllocatorRef allocator, void *ptr, CFIndex newsize, CFAllocatorTypeID descriptor, CFOptionFlags hint) { Stop(__func__); }
void CFAllocatorSetDefault(CFAllocatorRef allocator) { Stop(__func__); }
void CFArrayAppendArray(CFMutableArrayRef theArray, CFArrayRef otherArray, CFRange otherRange) { Stop(__func__); }
void CFArrayAppendValue(CFMutableArrayRef theArray, const void *value) { Stop(__func__); }
void CFArrayApplyFunction(CFArrayRef theArray, CFRange range, CFArrayApplierFunction applier, void *context) { Stop(__func__); }
CFIndex CFArrayBSearchValues(CFArrayRef theArray, CFRange range, const void *value, CFComparatorFunction comparator, void *context) { Stop(__func__); }
Boolean CFArrayContainsValue(CFArrayRef theArray, CFRange range, const void *value) { Stop(__func__); }
CFArrayRef CFArrayCreate(CFAllocatorRef allocator, const void **values, CFIndex numValues, const CFArrayCallBacks *callBacks) { Stop(__func__); }
CFArrayRef CFArrayCreateCopy(CFAllocatorRef allocator, CFArrayRef theArray) { Stop(__func__); }
CFMutableArrayRef CFArrayCreateMutable(CFAllocatorRef allocator, CFIndex capacity, const CFArrayCallBacks *callBacks) { Stop(__func__); }
CFMutableArrayRef CFArrayCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFArrayRef theArray) { Stop(__func__); }
void CFArrayExchangeValuesAtIndices(CFMutableArrayRef theArray, CFIndex idx1, CFIndex idx2) { Stop(__func__); }
CFIndex CFArrayGetCount(CFArrayRef theArray) { Stop(__func__); }
CFIndex CFArrayGetCountOfValue(CFArrayRef theArray, CFRange range, const void *value) { Stop(__func__); }
CFIndex CFArrayGetFirstIndexOfValue(CFArrayRef theArray, CFRange range, const void *value) { Stop(__func__); }
CFIndex CFArrayGetLastIndexOfValue(CFArrayRef theArray, CFRange range, const void *value) { Stop(__func__); }
CFTypeID CFArrayGetTypeID(void) { Stop(__func__); }
const void *CFArrayGetValueAtIndex(CFArrayRef theArray, CFIndex idx) { Stop(__func__); }
void CFArrayGetValues(CFArrayRef theArray, CFRange range, const void **values) { Stop(__func__); }
void CFArrayInsertValueAtIndex(CFMutableArrayRef theArray, CFIndex idx, const void *value) { Stop(__func__); }
void CFArrayRemoveAllValues(CFMutableArrayRef theArray) { Stop(__func__); }
void CFArrayRemoveValueAtIndex(CFMutableArrayRef theArray, CFIndex idx) { Stop(__func__); }
void CFArrayReplaceValues(CFMutableArrayRef theArray, CFRange range, const void **newValues, CFIndex newCount) { Stop(__func__); }
void CFArraySetValueAtIndex(CFMutableArrayRef theArray, CFIndex idx, const void *value) { Stop(__func__); }
void CFArraySortValues(CFMutableArrayRef theArray, CFRange range, CFComparatorFunction comparator, void *context) { Stop(__func__); }
void CFAttributedStringBeginEditing(CFMutableAttributedStringRef aStr) { Stop(__func__); }
CFAttributedStringRef CFAttributedStringCreate(CFAllocatorRef alloc, CFStringRef str, CFDictionaryRef attributes) { Stop(__func__); }
CFAttributedStringRef CFAttributedStringCreateCopy(CFAllocatorRef alloc, CFAttributedStringRef aStr) { Stop(__func__); }
CFMutableAttributedStringRef CFAttributedStringCreateMutable(CFAllocatorRef alloc, CFIndex maxLength) { Stop(__func__); }
CFMutableAttributedStringRef CFAttributedStringCreateMutableCopy(CFAllocatorRef alloc, CFIndex maxLength, CFAttributedStringRef aStr) { Stop(__func__); }
CFAttributedStringRef CFAttributedStringCreateWithSubstring(CFAllocatorRef alloc, CFAttributedStringRef aStr, CFRange range) { Stop(__func__); }
void CFAttributedStringEndEditing(CFMutableAttributedStringRef aStr) { Stop(__func__); }
CFTypeRef CFAttributedStringGetAttribute(CFAttributedStringRef aStr, CFIndex loc, CFStringRef attrName, CFRange *effectiveRange) { Stop(__func__); }
CFTypeRef CFAttributedStringGetAttributeAndLongestEffectiveRange(CFAttributedStringRef aStr, CFIndex loc, CFStringRef attrName, CFRange inRange, CFRange *longestEffectiveRange) { Stop(__func__); }
CFDictionaryRef CFAttributedStringGetAttributes(CFAttributedStringRef aStr, CFIndex loc, CFRange *effectiveRange) { Stop(__func__); }
CFDictionaryRef CFAttributedStringGetAttributesAndLongestEffectiveRange(CFAttributedStringRef aStr, CFIndex loc, CFRange inRange, CFRange *longestEffectiveRange) { Stop(__func__); }
bool CFAttributedStringGetBidiLevelsAndResolvedDirections(CFAttributedStringRef attributedString, CFRange range, int8_t baseDirection, uint8_t *bidiLevels, uint8_t *baseDirections) { Stop(__func__); }
CFIndex CFAttributedStringGetLength(CFAttributedStringRef aStr) { Stop(__func__); }
CFMutableStringRef CFAttributedStringGetMutableString(CFMutableAttributedStringRef aStr) { Stop(__func__); }
bool CFAttributedStringGetStatisticalWritingDirections(CFAttributedStringRef attributedString, CFRange range, int8_t baseDirection, uint8_t *bidiLevels, uint8_t *baseDirections) { Stop(__func__); }
CFStringRef CFAttributedStringGetString(CFAttributedStringRef aStr) { Stop(__func__); }
CFTypeID CFAttributedStringGetTypeID(void) { Stop(__func__); }
void CFAttributedStringRemoveAttribute(CFMutableAttributedStringRef aStr, CFRange range, CFStringRef attrName) { Stop(__func__); }
void CFAttributedStringReplaceAttributedString(CFMutableAttributedStringRef aStr, CFRange range, CFAttributedStringRef replacement) { Stop(__func__); }
void CFAttributedStringReplaceString(CFMutableAttributedStringRef aStr, CFRange range, CFStringRef replacement) { Stop(__func__); }
void CFAttributedStringSetAttribute(CFMutableAttributedStringRef aStr, CFRange range, CFStringRef attrName, CFTypeRef value) { Stop(__func__); }
void CFAttributedStringSetAttributes(CFMutableAttributedStringRef aStr, CFRange range, CFDictionaryRef replacement, Boolean clearOtherAttributes) { Stop(__func__); }
CFTypeRef CFAutorelease(CFTypeRef arg) { Stop(__func__); }
void CFBagAddValue(CFMutableBagRef theBag, const void *value) { Stop(__func__); }
void CFBagApplyFunction(CFBagRef theBag, CFBagApplierFunction applier, void *context) { Stop(__func__); }
Boolean CFBagContainsValue(CFBagRef theBag, const void *value) { Stop(__func__); }
CFBagRef CFBagCreate(CFAllocatorRef allocator, const void **values, CFIndex numValues, const CFBagCallBacks *callBacks) { Stop(__func__); }
CFBagRef CFBagCreateCopy(CFAllocatorRef allocator, CFBagRef theBag) { Stop(__func__); }
CFMutableBagRef CFBagCreateMutable(CFAllocatorRef allocator, CFIndex capacity, const CFBagCallBacks *callBacks) { Stop(__func__); }
CFMutableBagRef CFBagCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFBagRef theBag) { Stop(__func__); }
CFIndex CFBagGetCount(CFBagRef theBag) { Stop(__func__); }
CFIndex CFBagGetCountOfValue(CFBagRef theBag, const void *value) { Stop(__func__); }
CFTypeID CFBagGetTypeID(void) { Stop(__func__); }
const void *CFBagGetValue(CFBagRef theBag, const void *value) { Stop(__func__); }
Boolean CFBagGetValueIfPresent(CFBagRef theBag, const void *candidate, const void **value) { Stop(__func__); }
void CFBagGetValues(CFBagRef theBag, const void **values) { Stop(__func__); }
void CFBagRemoveAllValues(CFMutableBagRef theBag) { Stop(__func__); }
void CFBagRemoveValue(CFMutableBagRef theBag, const void *value) { Stop(__func__); }
void CFBagReplaceValue(CFMutableBagRef theBag, const void *value) { Stop(__func__); }
void CFBagSetValue(CFMutableBagRef theBag, const void *value) { Stop(__func__); }
void CFBinaryHeapAddValue(CFBinaryHeapRef heap, const void *value) { Stop(__func__); }
void CFBinaryHeapApplyFunction(CFBinaryHeapRef heap, CFBinaryHeapApplierFunction applier, void *context) { Stop(__func__); }
Boolean CFBinaryHeapContainsValue(CFBinaryHeapRef heap, const void *value) { Stop(__func__); }
CFBinaryHeapRef CFBinaryHeapCreate(CFAllocatorRef allocator, CFIndex capacity, const CFBinaryHeapCallBacks *callBacks, const CFBinaryHeapCompareContext *compareContext) { Stop(__func__); }
CFBinaryHeapRef CFBinaryHeapCreateCopy(CFAllocatorRef allocator, CFIndex capacity, CFBinaryHeapRef heap) { Stop(__func__); }
CFIndex CFBinaryHeapGetCount(CFBinaryHeapRef heap) { Stop(__func__); }
CFIndex CFBinaryHeapGetCountOfValue(CFBinaryHeapRef heap, const void *value) { Stop(__func__); }
const void *CFBinaryHeapGetMinimum(CFBinaryHeapRef heap) { Stop(__func__); }
Boolean CFBinaryHeapGetMinimumIfPresent(CFBinaryHeapRef heap, const void **value) { Stop(__func__); }
CFTypeID CFBinaryHeapGetTypeID(void) { Stop(__func__); }
void CFBinaryHeapGetValues(CFBinaryHeapRef heap, const void **values) { Stop(__func__); }
void CFBinaryHeapRemoveAllValues(CFBinaryHeapRef heap) { Stop(__func__); }
void CFBinaryHeapRemoveMinimumValue(CFBinaryHeapRef heap) { Stop(__func__); }
Boolean CFBitVectorContainsBit(CFBitVectorRef bv, CFRange range, CFBit value) { Stop(__func__); }
CFBitVectorRef CFBitVectorCreate(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex numBits) { Stop(__func__); }
CFBitVectorRef CFBitVectorCreateCopy(CFAllocatorRef allocator, CFBitVectorRef bv) { Stop(__func__); }
CFMutableBitVectorRef CFBitVectorCreateMutable(CFAllocatorRef allocator, CFIndex capacity) { Stop(__func__); }
CFMutableBitVectorRef CFBitVectorCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFBitVectorRef bv) { Stop(__func__); }
void CFBitVectorFlipBitAtIndex(CFMutableBitVectorRef bv, CFIndex idx) { Stop(__func__); }
void CFBitVectorFlipBits(CFMutableBitVectorRef bv, CFRange range) { Stop(__func__); }
CFBit CFBitVectorGetBitAtIndex(CFBitVectorRef bv, CFIndex idx) { Stop(__func__); }
void CFBitVectorGetBits(CFBitVectorRef bv, CFRange range, UInt8 *bytes) { Stop(__func__); }
CFIndex CFBitVectorGetCount(CFBitVectorRef bv) { Stop(__func__); }
CFIndex CFBitVectorGetCountOfBit(CFBitVectorRef bv, CFRange range, CFBit value) { Stop(__func__); }
CFIndex CFBitVectorGetFirstIndexOfBit(CFBitVectorRef bv, CFRange range, CFBit value) { Stop(__func__); }
CFIndex CFBitVectorGetLastIndexOfBit(CFBitVectorRef bv, CFRange range, CFBit value) { Stop(__func__); }
CFTypeID CFBitVectorGetTypeID(void) { Stop(__func__); }
void CFBitVectorSetAllBits(CFMutableBitVectorRef bv, CFBit value) { Stop(__func__); }
void CFBitVectorSetBitAtIndex(CFMutableBitVectorRef bv, CFIndex idx, CFBit value) { Stop(__func__); }
void CFBitVectorSetBits(CFMutableBitVectorRef bv, CFRange range, CFBit value) { Stop(__func__); }
void CFBitVectorSetCount(CFMutableBitVectorRef bv, CFIndex count) { Stop(__func__); }
CFTypeID CFBooleanGetTypeID(void) { Stop(__func__); }
Boolean CFBooleanGetValue(CFBooleanRef boolean) { Stop(__func__); }
void CFBundleCloseBundleResourceMap(CFBundleRef bundle, CFBundleRefNum refNum) { Stop(__func__); }
CFURLRef CFBundleCopyAuxiliaryExecutableURL(CFBundleRef bundle, CFStringRef executableName) { Stop(__func__); }
CFURLRef CFBundleCopyBuiltInPlugInsURL(CFBundleRef bundle) { Stop(__func__); }
CFArrayRef CFBundleCopyBundleLocalizations(CFBundleRef bundle) { Stop(__func__); }
CFURLRef CFBundleCopyBundleURL(CFBundleRef bundle) { Stop(__func__); }
CFArrayRef CFBundleCopyExecutableArchitectures(CFBundleRef bundle) { Stop(__func__); }
CFArrayRef CFBundleCopyExecutableArchitecturesForURL(CFURLRef url) { Stop(__func__); }
CFURLRef CFBundleCopyExecutableURL(CFBundleRef bundle) { Stop(__func__); }
CFDictionaryRef CFBundleCopyInfoDictionaryForURL(CFURLRef url) { Stop(__func__); }
CFDictionaryRef CFBundleCopyInfoDictionaryInDirectory(CFURLRef bundleURL) { Stop(__func__); }
CFArrayRef CFBundleCopyLocalizationsForPreferences(CFArrayRef locArray, CFArrayRef prefArray) { Stop(__func__); }
CFArrayRef CFBundleCopyLocalizationsForURL(CFURLRef url) { Stop(__func__); }
CFStringRef CFBundleCopyLocalizedString(CFBundleRef bundle, CFStringRef key, CFStringRef value, CFStringRef tableName) { Stop(__func__); }
CFStringRef CFBundleCopyLocalizedStringForLocalizations(CFBundleRef bundle, CFStringRef key, CFStringRef value, CFStringRef tableName, CFArrayRef localizations) { Stop(__func__); }
CFArrayRef CFBundleCopyPreferredLocalizationsFromArray(CFArrayRef locArray) { Stop(__func__); }
CFURLRef CFBundleCopyPrivateFrameworksURL(CFBundleRef bundle) { Stop(__func__); }
CFURLRef CFBundleCopyResourceURL(CFBundleRef bundle, CFStringRef resourceName, CFStringRef resourceType, CFStringRef subDirName) { Stop(__func__); }
CFURLRef CFBundleCopyResourceURLForLocalization(CFBundleRef bundle, CFStringRef resourceName, CFStringRef resourceType, CFStringRef subDirName, CFStringRef localizationName) { Stop(__func__); }
CFURLRef CFBundleCopyResourceURLInDirectory(CFURLRef bundleURL, CFStringRef resourceName, CFStringRef resourceType, CFStringRef subDirName) { Stop(__func__); }
CFArrayRef CFBundleCopyResourceURLsOfType(CFBundleRef bundle, CFStringRef resourceType, CFStringRef subDirName) { Stop(__func__); }
CFArrayRef CFBundleCopyResourceURLsOfTypeForLocalization(CFBundleRef bundle, CFStringRef resourceType, CFStringRef subDirName, CFStringRef localizationName) { Stop(__func__); }
CFArrayRef CFBundleCopyResourceURLsOfTypeInDirectory(CFURLRef bundleURL, CFStringRef resourceType, CFStringRef subDirName) { Stop(__func__); }
CFURLRef CFBundleCopyResourcesDirectoryURL(CFBundleRef bundle) { Stop(__func__); }
CFURLRef CFBundleCopySharedFrameworksURL(CFBundleRef bundle) { Stop(__func__); }
CFURLRef CFBundleCopySharedSupportURL(CFBundleRef bundle) { Stop(__func__); }
CFURLRef CFBundleCopySupportFilesDirectoryURL(CFBundleRef bundle) { Stop(__func__); }
CFBundleRef CFBundleCreate(CFAllocatorRef allocator, CFURLRef bundleURL) { Stop(__func__); }
CFArrayRef CFBundleCreateBundlesFromDirectory(CFAllocatorRef allocator, CFURLRef directoryURL, CFStringRef bundleType) { Stop(__func__); }
CFArrayRef CFBundleGetAllBundles(void) { Stop(__func__); }
CFBundleRef CFBundleGetBundleWithIdentifier(CFStringRef bundleID) { Stop(__func__); }
void *CFBundleGetDataPointerForName(CFBundleRef bundle, CFStringRef symbolName) { Stop(__func__); }
void CFBundleGetDataPointersForNames(CFBundleRef bundle, CFArrayRef symbolNames, void *stbl[]) { Stop(__func__); }
CFStringRef CFBundleGetDevelopmentRegion(CFBundleRef bundle) { Stop(__func__); }
void *CFBundleGetFunctionPointerForName(CFBundleRef bundle, CFStringRef functionName) { Stop(__func__); }
void CFBundleGetFunctionPointersForNames(CFBundleRef bundle, CFArrayRef functionNames, void *ftbl[]) { Stop(__func__); }
CFStringRef CFBundleGetIdentifier(CFBundleRef bundle) { Stop(__func__); }
CFDictionaryRef CFBundleGetInfoDictionary(CFBundleRef bundle) { Stop(__func__); }
CFDictionaryRef CFBundleGetLocalInfoDictionary(CFBundleRef bundle) { Stop(__func__); }
CFBundleRef CFBundleGetMainBundle(void) { Stop(__func__); }
void CFBundleGetPackageInfo(CFBundleRef bundle, UInt32 *packageType, UInt32 *packageCreator) { Stop(__func__); }
Boolean CFBundleGetPackageInfoInDirectory(CFURLRef url, UInt32 *packageType, UInt32 *packageCreator) { Stop(__func__); }
CFPlugInRef CFBundleGetPlugIn(CFBundleRef bundle) { Stop(__func__); }
CFTypeID CFBundleGetTypeID(void) { Stop(__func__); }
CFTypeRef CFBundleGetValueForInfoDictionaryKey(CFBundleRef bundle, CFStringRef key) { Stop(__func__); }
UInt32 CFBundleGetVersionNumber(CFBundleRef bundle) { Stop(__func__); }
Boolean CFBundleIsArchitectureLoadable(cpu_type_t arch) { Stop(__func__); }
Boolean CFBundleIsExecutableLoadable(CFBundleRef bundle) { Stop(__func__); }
Boolean CFBundleIsExecutableLoadableForURL(CFURLRef url) { Stop(__func__); }
Boolean CFBundleIsExecutableLoaded(CFBundleRef bundle) { Stop(__func__); }
Boolean CFBundleLoadExecutable(CFBundleRef bundle) { Stop(__func__); }
Boolean CFBundleLoadExecutableAndReturnError(CFBundleRef bundle, CFErrorRef *error) { Stop(__func__); }
SInt32 CFBundleOpenBundleResourceFiles(CFBundleRef bundle, CFBundleRefNum *refNum, CFBundleRefNum *localizedRefNum) { Stop(__func__); }
CFBundleRefNum CFBundleOpenBundleResourceMap(CFBundleRef bundle) { Stop(__func__); }
Boolean CFBundlePreflightExecutable(CFBundleRef bundle, CFErrorRef *error) { Stop(__func__); }
void CFBundleUnloadExecutable(CFBundleRef bundle) { Stop(__func__); }
Boolean CFCalendarAddComponents(CFCalendarRef calendar, CFAbsoluteTime *at, CFOptionFlags options, const char *componentDesc, ...) { Stop(__func__); }
Boolean CFCalendarComposeAbsoluteTime(CFCalendarRef calendar, CFAbsoluteTime *at, const char *componentDesc, ...) { Stop(__func__); }
CFCalendarRef CFCalendarCopyCurrent(void) { Stop(__func__); }
CFLocaleRef CFCalendarCopyLocale(CFCalendarRef calendar) { Stop(__func__); }
CFTimeZoneRef CFCalendarCopyTimeZone(CFCalendarRef calendar) { Stop(__func__); }
CFCalendarRef CFCalendarCreateWithIdentifier(CFAllocatorRef allocator, CFCalendarIdentifier identifier) { Stop(__func__); }
Boolean CFCalendarDecomposeAbsoluteTime(CFCalendarRef calendar, CFAbsoluteTime at, const char *componentDesc, ...) { Stop(__func__); }
Boolean CFCalendarGetComponentDifference(CFCalendarRef calendar, CFAbsoluteTime startingAT, CFAbsoluteTime resultAT, CFOptionFlags options, const char *componentDesc, ...) { Stop(__func__); }
CFIndex CFCalendarGetFirstWeekday(CFCalendarRef calendar) { Stop(__func__); }
CFCalendarIdentifier CFCalendarGetIdentifier(CFCalendarRef calendar) { Stop(__func__); }
CFRange CFCalendarGetMaximumRangeOfUnit(CFCalendarRef calendar, CFCalendarUnit unit) { Stop(__func__); }
CFIndex CFCalendarGetMinimumDaysInFirstWeek(CFCalendarRef calendar) { Stop(__func__); }
CFRange CFCalendarGetMinimumRangeOfUnit(CFCalendarRef calendar, CFCalendarUnit unit) { Stop(__func__); }
CFIndex CFCalendarGetOrdinalityOfUnit(CFCalendarRef calendar, CFCalendarUnit smallerUnit, CFCalendarUnit biggerUnit, CFAbsoluteTime at) { Stop(__func__); }
CFRange CFCalendarGetRangeOfUnit(CFCalendarRef calendar, CFCalendarUnit smallerUnit, CFCalendarUnit biggerUnit, CFAbsoluteTime at) { Stop(__func__); }
Boolean CFCalendarGetTimeRangeOfUnit(CFCalendarRef calendar, CFCalendarUnit unit, CFAbsoluteTime at, CFAbsoluteTime *startp, CFTimeInterval *tip) { Stop(__func__); }
CFTypeID CFCalendarGetTypeID(void) { Stop(__func__); }
void CFCalendarSetFirstWeekday(CFCalendarRef calendar, CFIndex wkdy) { Stop(__func__); }
void CFCalendarSetLocale(CFCalendarRef calendar, CFLocaleRef locale) { Stop(__func__); }
void CFCalendarSetMinimumDaysInFirstWeek(CFCalendarRef calendar, CFIndex mwd) { Stop(__func__); }
void CFCalendarSetTimeZone(CFCalendarRef calendar, CFTimeZoneRef tz) { Stop(__func__); }
void CFCharacterSetAddCharactersInRange(CFMutableCharacterSetRef theSet, CFRange theRange) { Stop(__func__); }
void CFCharacterSetAddCharactersInString(CFMutableCharacterSetRef theSet, CFStringRef theString) { Stop(__func__); }
CFDataRef CFCharacterSetCreateBitmapRepresentation(CFAllocatorRef alloc, CFCharacterSetRef theSet) { Stop(__func__); }
CFCharacterSetRef CFCharacterSetCreateCopy(CFAllocatorRef alloc, CFCharacterSetRef theSet) { Stop(__func__); }
CFCharacterSetRef CFCharacterSetCreateInvertedSet(CFAllocatorRef alloc, CFCharacterSetRef theSet) { Stop(__func__); }
CFMutableCharacterSetRef CFCharacterSetCreateMutable(CFAllocatorRef alloc) { Stop(__func__); }
CFMutableCharacterSetRef CFCharacterSetCreateMutableCopy(CFAllocatorRef alloc, CFCharacterSetRef theSet) { Stop(__func__); }
CFCharacterSetRef CFCharacterSetCreateWithBitmapRepresentation(CFAllocatorRef alloc, CFDataRef theData) { Stop(__func__); }
CFCharacterSetRef CFCharacterSetCreateWithCharactersInRange(CFAllocatorRef alloc, CFRange theRange) { Stop(__func__); }
CFCharacterSetRef CFCharacterSetCreateWithCharactersInString(CFAllocatorRef alloc, CFStringRef theString) { Stop(__func__); }
CFCharacterSetRef CFCharacterSetGetPredefined(CFCharacterSetPredefinedSet theSetIdentifier) { Stop(__func__); }
CFTypeID CFCharacterSetGetTypeID(void) { Stop(__func__); }
Boolean CFCharacterSetHasMemberInPlane(CFCharacterSetRef theSet, CFIndex thePlane) { Stop(__func__); }
void CFCharacterSetIntersect(CFMutableCharacterSetRef theSet, CFCharacterSetRef theOtherSet) { Stop(__func__); }
void CFCharacterSetInvert(CFMutableCharacterSetRef theSet) { Stop(__func__); }
Boolean CFCharacterSetIsCharacterMember(CFCharacterSetRef theSet, UniChar theChar) { Stop(__func__); }
Boolean CFCharacterSetIsLongCharacterMember(CFCharacterSetRef theSet, UTF32Char theChar) { Stop(__func__); }
Boolean CFCharacterSetIsSupersetOfSet(CFCharacterSetRef theSet, CFCharacterSetRef theOtherset) { Stop(__func__); }
void CFCharacterSetRemoveCharactersInRange(CFMutableCharacterSetRef theSet, CFRange theRange) { Stop(__func__); }
void CFCharacterSetRemoveCharactersInString(CFMutableCharacterSetRef theSet, CFStringRef theString) { Stop(__func__); }
void CFCharacterSetUnion(CFMutableCharacterSetRef theSet, CFCharacterSetRef theOtherSet) { Stop(__func__); }
CFStringRef CFCopyDescription(CFTypeRef cf) { Stop(__func__); }
CFStringRef CFCopyTypeIDDescription(CFTypeID type_id) { Stop(__func__); }
void CFDataAppendBytes(CFMutableDataRef theData, const UInt8 *bytes, CFIndex length) { Stop(__func__); }
CFDataRef CFDataCreate(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex length) { Stop(__func__); }
CFDataRef CFDataCreateCopy(CFAllocatorRef allocator, CFDataRef theData) { Stop(__func__); }
CFMutableDataRef CFDataCreateMutable(CFAllocatorRef allocator, CFIndex capacity) { Stop(__func__); }
CFMutableDataRef CFDataCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFDataRef theData) { Stop(__func__); }
CFDataRef CFDataCreateWithBytesNoCopy(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex length, CFAllocatorRef bytesDeallocator) { Stop(__func__); }
void CFDataDeleteBytes(CFMutableDataRef theData, CFRange range) { Stop(__func__); }
CFRange CFDataFind(CFDataRef theData, CFDataRef dataToFind, CFRange searchRange, CFDataSearchFlags compareOptions) { Stop(__func__); }
const UInt8 *CFDataGetBytePtr(CFDataRef theData) { Stop(__func__); }
void CFDataGetBytes(CFDataRef theData, CFRange range, UInt8 *buffer) { Stop(__func__); }
CFIndex CFDataGetLength(CFDataRef theData) { Stop(__func__); }
UInt8 *CFDataGetMutableBytePtr(CFMutableDataRef theData) { Stop(__func__); }
CFTypeID CFDataGetTypeID(void) { Stop(__func__); }
void CFDataIncreaseLength(CFMutableDataRef theData, CFIndex extraLength) { Stop(__func__); }
void CFDataReplaceBytes(CFMutableDataRef theData, CFRange range, const UInt8 *newBytes, CFIndex newLength) { Stop(__func__); }
void CFDataSetLength(CFMutableDataRef theData, CFIndex length) { Stop(__func__); }
CFComparisonResult CFDateCompare(CFDateRef theDate, CFDateRef otherDate, void *context) { Stop(__func__); }
CFDateRef CFDateCreate(CFAllocatorRef allocator, CFAbsoluteTime at) { Stop(__func__); }
CFTypeRef CFDateFormatterCopyProperty(CFDateFormatterRef formatter, CFDateFormatterKey key) { Stop(__func__); }
CFDateFormatterRef CFDateFormatterCreate(CFAllocatorRef allocator, CFLocaleRef locale, CFDateFormatterStyle dateStyle, CFDateFormatterStyle timeStyle) { Stop(__func__); }
CFStringRef CFDateFormatterCreateDateFormatFromTemplate(CFAllocatorRef allocator, CFStringRef tmplate, CFOptionFlags options, CFLocaleRef locale) { Stop(__func__); }
CFDateRef CFDateFormatterCreateDateFromString(CFAllocatorRef allocator, CFDateFormatterRef formatter, CFStringRef string, CFRange *rangep) { Stop(__func__); }
CFDateFormatterRef CFDateFormatterCreateISO8601Formatter(CFAllocatorRef allocator, CFISO8601DateFormatOptions formatOptions) { Stop(__func__); }
CFStringRef CFDateFormatterCreateStringWithAbsoluteTime(CFAllocatorRef allocator, CFDateFormatterRef formatter, CFAbsoluteTime at) { Stop(__func__); }
CFStringRef CFDateFormatterCreateStringWithDate(CFAllocatorRef allocator, CFDateFormatterRef formatter, CFDateRef date) { Stop(__func__); }
Boolean CFDateFormatterGetAbsoluteTimeFromString(CFDateFormatterRef formatter, CFStringRef string, CFRange *rangep, CFAbsoluteTime *atp) { Stop(__func__); }
CFDateFormatterStyle CFDateFormatterGetDateStyle(CFDateFormatterRef formatter) { Stop(__func__); }
CFStringRef CFDateFormatterGetFormat(CFDateFormatterRef formatter) { Stop(__func__); }
CFLocaleRef CFDateFormatterGetLocale(CFDateFormatterRef formatter) { Stop(__func__); }
CFDateFormatterStyle CFDateFormatterGetTimeStyle(CFDateFormatterRef formatter) { Stop(__func__); }
CFTypeID CFDateFormatterGetTypeID(void) { Stop(__func__); }
void CFDateFormatterSetFormat(CFDateFormatterRef formatter, CFStringRef formatString) { Stop(__func__); }
void CFDateFormatterSetProperty(CFDateFormatterRef formatter, CFStringRef key, CFTypeRef value) { Stop(__func__); }
CFAbsoluteTime CFDateGetAbsoluteTime(CFDateRef theDate) { Stop(__func__); }
CFTimeInterval CFDateGetTimeIntervalSinceDate(CFDateRef theDate, CFDateRef otherDate) { Stop(__func__); }
CFTypeID CFDateGetTypeID(void) { Stop(__func__); }
void CFDictionaryAddValue(CFMutableDictionaryRef theDict, const void *key, const void *value) { Stop(__func__); }
void CFDictionaryApplyFunction(CFDictionaryRef theDict, CFDictionaryApplierFunction applier, void *context) { Stop(__func__); }
Boolean CFDictionaryContainsKey(CFDictionaryRef theDict, const void *key) { Stop(__func__); }
Boolean CFDictionaryContainsValue(CFDictionaryRef theDict, const void *value) { Stop(__func__); }
CFDictionaryRef CFDictionaryCreate(CFAllocatorRef allocator, const void **keys, const void **values, CFIndex numValues, const CFDictionaryKeyCallBacks *keyCallBacks, const CFDictionaryValueCallBacks *valueCallBacks) { Stop(__func__); }
CFDictionaryRef CFDictionaryCreateCopy(CFAllocatorRef allocator, CFDictionaryRef theDict) { Stop(__func__); }
CFMutableDictionaryRef CFDictionaryCreateMutable(CFAllocatorRef allocator, CFIndex capacity, const CFDictionaryKeyCallBacks *keyCallBacks, const CFDictionaryValueCallBacks *valueCallBacks) { Stop(__func__); }
CFMutableDictionaryRef CFDictionaryCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFDictionaryRef theDict) { Stop(__func__); }
CFIndex CFDictionaryGetCount(CFDictionaryRef theDict) { Stop(__func__); }
CFIndex CFDictionaryGetCountOfKey(CFDictionaryRef theDict, const void *key) { Stop(__func__); }
CFIndex CFDictionaryGetCountOfValue(CFDictionaryRef theDict, const void *value) { Stop(__func__); }
void CFDictionaryGetKeysAndValues(CFDictionaryRef theDict, const void **keys, const void **values) { Stop(__func__); }
CFTypeID CFDictionaryGetTypeID(void) { Stop(__func__); }
const void *CFDictionaryGetValue(CFDictionaryRef theDict, const void *key) { Stop(__func__); }
Boolean CFDictionaryGetValueIfPresent(CFDictionaryRef theDict, const void *key, const void **value) { Stop(__func__); }
void CFDictionaryRemoveAllValues(CFMutableDictionaryRef theDict) { Stop(__func__); }
void CFDictionaryRemoveValue(CFMutableDictionaryRef theDict, const void *key) { Stop(__func__); }
void CFDictionaryReplaceValue(CFMutableDictionaryRef theDict, const void *key, const void *value) { Stop(__func__); }
void CFDictionarySetValue(CFMutableDictionaryRef theDict, const void *key, const void *value) { Stop(__func__); }
Boolean CFEqual(CFTypeRef cf1, CFTypeRef cf2) { Stop(__func__); }
CFStringRef CFErrorCopyDescription(CFErrorRef err) { Stop(__func__); }
CFStringRef CFErrorCopyFailureReason(CFErrorRef err) { Stop(__func__); }
CFStringRef CFErrorCopyRecoverySuggestion(CFErrorRef err) { Stop(__func__); }
CFDictionaryRef CFErrorCopyUserInfo(CFErrorRef err) { Stop(__func__); }
CFErrorRef CFErrorCreate(CFAllocatorRef allocator, CFErrorDomain domain, CFIndex code, CFDictionaryRef userInfo) { Stop(__func__); }
CFErrorRef CFErrorCreateWithUserInfoKeysAndValues(CFAllocatorRef allocator, CFErrorDomain domain, CFIndex code, const void *const *userInfoKeys, const void *const *userInfoValues, CFIndex numUserInfoValues) { Stop(__func__); }
CFIndex CFErrorGetCode(CFErrorRef err) { Stop(__func__); }
CFErrorDomain CFErrorGetDomain(CFErrorRef err) { Stop(__func__); }
CFTypeID CFErrorGetTypeID(void) { Stop(__func__); }
CFFileDescriptorRef CFFileDescriptorCreate(CFAllocatorRef allocator, CFFileDescriptorNativeDescriptor fd, Boolean closeOnInvalidate, CFFileDescriptorCallBack callout, const CFFileDescriptorContext *context) { Stop(__func__); }
CFRunLoopSourceRef CFFileDescriptorCreateRunLoopSource(CFAllocatorRef allocator, CFFileDescriptorRef f, CFIndex order) { Stop(__func__); }
void CFFileDescriptorDisableCallBacks(CFFileDescriptorRef f, CFOptionFlags callBackTypes) { Stop(__func__); }
void CFFileDescriptorEnableCallBacks(CFFileDescriptorRef f, CFOptionFlags callBackTypes) { Stop(__func__); }
void CFFileDescriptorGetContext(CFFileDescriptorRef f, CFFileDescriptorContext *context) { Stop(__func__); }
CFFileDescriptorNativeDescriptor CFFileDescriptorGetNativeDescriptor(CFFileDescriptorRef f) { Stop(__func__); }
CFTypeID CFFileDescriptorGetTypeID(void) { Stop(__func__); }
void CFFileDescriptorInvalidate(CFFileDescriptorRef f) { Stop(__func__); }
Boolean CFFileDescriptorIsValid(CFFileDescriptorRef f) { Stop(__func__); }
Boolean CFFileSecurityClearProperties(CFFileSecurityRef fileSec, CFFileSecurityClearOptions clearPropertyMask) { Stop(__func__); }
Boolean CFFileSecurityCopyAccessControlList(CFFileSecurityRef fileSec, acl_t *accessControlList) { Stop(__func__); }
Boolean CFFileSecurityCopyGroupUUID(CFFileSecurityRef fileSec, CFUUIDRef *groupUUID) { Stop(__func__); }
Boolean CFFileSecurityCopyOwnerUUID(CFFileSecurityRef fileSec, CFUUIDRef *ownerUUID) { Stop(__func__); }
CFFileSecurityRef CFFileSecurityCreate(CFAllocatorRef allocator) { Stop(__func__); }
CFFileSecurityRef CFFileSecurityCreateCopy(CFAllocatorRef allocator, CFFileSecurityRef fileSec) { Stop(__func__); }
Boolean CFFileSecurityGetGroup(CFFileSecurityRef fileSec, gid_t *group) { Stop(__func__); }
Boolean CFFileSecurityGetMode(CFFileSecurityRef fileSec, mode_t *mode) { Stop(__func__); }
Boolean CFFileSecurityGetOwner(CFFileSecurityRef fileSec, uid_t *owner) { Stop(__func__); }
CFTypeID CFFileSecurityGetTypeID(void) { Stop(__func__); }
Boolean CFFileSecuritySetAccessControlList(CFFileSecurityRef fileSec, acl_t accessControlList) { Stop(__func__); }
Boolean CFFileSecuritySetGroup(CFFileSecurityRef fileSec, gid_t group) { Stop(__func__); }
Boolean CFFileSecuritySetGroupUUID(CFFileSecurityRef fileSec, CFUUIDRef groupUUID) { Stop(__func__); }
Boolean CFFileSecuritySetMode(CFFileSecurityRef fileSec, mode_t mode) { Stop(__func__); }
Boolean CFFileSecuritySetOwner(CFFileSecurityRef fileSec, uid_t owner) { Stop(__func__); }
Boolean CFFileSecuritySetOwnerUUID(CFFileSecurityRef fileSec, CFUUIDRef ownerUUID) { Stop(__func__); }
CFAllocatorRef CFGetAllocator(CFTypeRef cf) { Stop(__func__); }
CFIndex CFGetRetainCount(CFTypeRef cf) { Stop(__func__); }
CFTypeID CFGetTypeID(CFTypeRef cf) { Stop(__func__); }
CFAbsoluteTime CFGregorianDateGetAbsoluteTime(CFGregorianDate gdate, CFTimeZoneRef tz) { Stop(__func__); }
Boolean CFGregorianDateIsValid(CFGregorianDate gdate, CFOptionFlags unitFlags) { Stop(__func__); }
CFHashCode CFHash(CFTypeRef cf) { Stop(__func__); }
CFArrayRef CFLocaleCopyAvailableLocaleIdentifiers(void) { Stop(__func__); }
CFArrayRef CFLocaleCopyCommonISOCurrencyCodes(void) { Stop(__func__); }
CFLocaleRef CFLocaleCopyCurrent(void) { Stop(__func__); }
CFStringRef CFLocaleCopyDisplayNameForPropertyValue(CFLocaleRef displayLocale, CFLocaleKey key, CFStringRef value) { Stop(__func__); }
CFArrayRef CFLocaleCopyISOCountryCodes(void) { Stop(__func__); }
CFArrayRef CFLocaleCopyISOCurrencyCodes(void) { Stop(__func__); }
CFArrayRef CFLocaleCopyISOLanguageCodes(void) { Stop(__func__); }
CFArrayRef CFLocaleCopyPreferredLanguages(void) { Stop(__func__); }
CFLocaleRef CFLocaleCreate(CFAllocatorRef allocator, CFLocaleIdentifier localeIdentifier) { Stop(__func__); }
CFLocaleIdentifier CFLocaleCreateCanonicalLanguageIdentifierFromString(CFAllocatorRef allocator, CFStringRef localeIdentifier) { Stop(__func__); }
CFLocaleIdentifier CFLocaleCreateCanonicalLocaleIdentifierFromScriptManagerCodes(CFAllocatorRef allocator, LangCode lcode, RegionCode rcode) { Stop(__func__); }
CFLocaleIdentifier CFLocaleCreateCanonicalLocaleIdentifierFromString(CFAllocatorRef allocator, CFStringRef localeIdentifier) { Stop(__func__); }
CFDictionaryRef CFLocaleCreateComponentsFromLocaleIdentifier(CFAllocatorRef allocator, CFLocaleIdentifier localeID) { Stop(__func__); }
CFLocaleRef CFLocaleCreateCopy(CFAllocatorRef allocator, CFLocaleRef locale) { Stop(__func__); }
CFLocaleIdentifier CFLocaleCreateLocaleIdentifierFromComponents(CFAllocatorRef allocator, CFDictionaryRef dictionary) { Stop(__func__); }
CFLocaleIdentifier CFLocaleCreateLocaleIdentifierFromWindowsLocaleCode(CFAllocatorRef allocator, uint32_t lcid) { Stop(__func__); }
CFLocaleIdentifier CFLocaleGetIdentifier(CFLocaleRef locale) { Stop(__func__); }
CFLocaleLanguageDirection CFLocaleGetLanguageCharacterDirection(CFStringRef isoLangCode) { Stop(__func__); }
CFLocaleLanguageDirection CFLocaleGetLanguageLineDirection(CFStringRef isoLangCode) { Stop(__func__); }
CFLocaleRef CFLocaleGetSystem(void) { Stop(__func__); }
CFTypeID CFLocaleGetTypeID(void) { Stop(__func__); }
CFTypeRef CFLocaleGetValue(CFLocaleRef locale, CFLocaleKey key) { Stop(__func__); }
uint32_t CFLocaleGetWindowsLocaleCodeFromLocaleIdentifier(CFLocaleIdentifier localeIdentifier) { Stop(__func__); }
CFMachPortRef CFMachPortCreate(CFAllocatorRef allocator, CFMachPortCallBack callout, CFMachPortContext *context, Boolean *shouldFreeInfo) { Stop(__func__); }
CFRunLoopSourceRef CFMachPortCreateRunLoopSource(CFAllocatorRef allocator, CFMachPortRef port, CFIndex order) { Stop(__func__); }
CFMachPortRef CFMachPortCreateWithPort(CFAllocatorRef allocator, mach_port_t portNum, CFMachPortCallBack callout, CFMachPortContext *context, Boolean *shouldFreeInfo) { Stop(__func__); }
void CFMachPortGetContext(CFMachPortRef port, CFMachPortContext *context) { Stop(__func__); }
CFMachPortInvalidationCallBack CFMachPortGetInvalidationCallBack(CFMachPortRef port) { Stop(__func__); }
mach_port_t CFMachPortGetPort(CFMachPortRef port) { Stop(__func__); }
CFTypeID CFMachPortGetTypeID(void) { Stop(__func__); }
void CFMachPortInvalidate(CFMachPortRef port) { Stop(__func__); }
Boolean CFMachPortIsValid(CFMachPortRef port) { Stop(__func__); }
void CFMachPortSetInvalidationCallBack(CFMachPortRef port, CFMachPortInvalidationCallBack callout) { Stop(__func__); }
CFTypeRef CFMakeCollectable(CFTypeRef cf) { Stop(__func__); }
CFMessagePortRef CFMessagePortCreateLocal(CFAllocatorRef allocator, CFStringRef name, CFMessagePortCallBack callout, CFMessagePortContext *context, Boolean *shouldFreeInfo) { Stop(__func__); }
CFMessagePortRef CFMessagePortCreateRemote(CFAllocatorRef allocator, CFStringRef name) { Stop(__func__); }
CFRunLoopSourceRef CFMessagePortCreateRunLoopSource(CFAllocatorRef allocator, CFMessagePortRef local, CFIndex order) { Stop(__func__); }
void CFMessagePortGetContext(CFMessagePortRef ms, CFMessagePortContext *context) { Stop(__func__); }
CFMessagePortInvalidationCallBack CFMessagePortGetInvalidationCallBack(CFMessagePortRef ms) { Stop(__func__); }
CFStringRef CFMessagePortGetName(CFMessagePortRef ms) { Stop(__func__); }
CFTypeID CFMessagePortGetTypeID(void) { Stop(__func__); }
void CFMessagePortInvalidate(CFMessagePortRef ms) { Stop(__func__); }
Boolean CFMessagePortIsRemote(CFMessagePortRef ms) { Stop(__func__); }
Boolean CFMessagePortIsValid(CFMessagePortRef ms) { Stop(__func__); }
SInt32 CFMessagePortSendRequest(CFMessagePortRef remote, SInt32 msgid, CFDataRef data, CFTimeInterval sendTimeout, CFTimeInterval rcvTimeout, CFStringRef replyMode, CFDataRef *returnData) { Stop(__func__); }
void CFMessagePortSetDispatchQueue(CFMessagePortRef ms, dispatch_queue_t queue) { Stop(__func__); }
void CFMessagePortSetInvalidationCallBack(CFMessagePortRef ms, CFMessagePortInvalidationCallBack callout) { Stop(__func__); }
Boolean CFMessagePortSetName(CFMessagePortRef ms, CFStringRef newName) { Stop(__func__); }
void CFNotificationCenterAddObserver(CFNotificationCenterRef center, const void *observer, CFNotificationCallback callBack, CFStringRef name, const void *object, CFNotificationSuspensionBehavior suspensionBehavior) { Stop(__func__); }
CFNotificationCenterRef CFNotificationCenterGetDarwinNotifyCenter(void) { Stop(__func__); }
CFNotificationCenterRef CFNotificationCenterGetDistributedCenter(void) { Stop(__func__); }
CFNotificationCenterRef CFNotificationCenterGetLocalCenter(void) { Stop(__func__); }
CFTypeID CFNotificationCenterGetTypeID(void) { Stop(__func__); }
void CFNotificationCenterPostNotification(CFNotificationCenterRef center, CFNotificationName name, const void *object, CFDictionaryRef userInfo, Boolean deliverImmediately) { Stop(__func__); }
void CFNotificationCenterPostNotificationWithOptions(CFNotificationCenterRef center, CFNotificationName name, const void *object, CFDictionaryRef userInfo, CFOptionFlags options) { Stop(__func__); }
void CFNotificationCenterRemoveEveryObserver(CFNotificationCenterRef center, const void *observer) { Stop(__func__); }
void CFNotificationCenterRemoveObserver(CFNotificationCenterRef center, const void *observer, CFNotificationName name, const void *object) { Stop(__func__); }
CFTypeID CFNullGetTypeID(void) { Stop(__func__); }
CFComparisonResult CFNumberCompare(CFNumberRef number, CFNumberRef otherNumber, void *context) { Stop(__func__); }
CFNumberRef CFNumberCreate(CFAllocatorRef allocator, CFNumberType theType, const void *valuePtr) { Stop(__func__); }
CFTypeRef CFNumberFormatterCopyProperty(CFNumberFormatterRef formatter, CFNumberFormatterKey key) { Stop(__func__); }
CFNumberFormatterRef CFNumberFormatterCreate(CFAllocatorRef allocator, CFLocaleRef locale, CFNumberFormatterStyle style) { Stop(__func__); }
CFNumberRef CFNumberFormatterCreateNumberFromString(CFAllocatorRef allocator, CFNumberFormatterRef formatter, CFStringRef string, CFRange *rangep, CFOptionFlags options) { Stop(__func__); }
CFStringRef CFNumberFormatterCreateStringWithNumber(CFAllocatorRef allocator, CFNumberFormatterRef formatter, CFNumberRef number) { Stop(__func__); }
CFStringRef CFNumberFormatterCreateStringWithValue(CFAllocatorRef allocator, CFNumberFormatterRef formatter, CFNumberType numberType, const void *valuePtr) { Stop(__func__); }
Boolean CFNumberFormatterGetDecimalInfoForCurrencyCode(CFStringRef currencyCode, int32_t *defaultFractionDigits, double *roundingIncrement) { Stop(__func__); }
CFStringRef CFNumberFormatterGetFormat(CFNumberFormatterRef formatter) { Stop(__func__); }
CFLocaleRef CFNumberFormatterGetLocale(CFNumberFormatterRef formatter) { Stop(__func__); }
CFNumberFormatterStyle CFNumberFormatterGetStyle(CFNumberFormatterRef formatter) { Stop(__func__); }
CFTypeID CFNumberFormatterGetTypeID(void) { Stop(__func__); }
Boolean CFNumberFormatterGetValueFromString(CFNumberFormatterRef formatter, CFStringRef string, CFRange *rangep, CFNumberType numberType, void *valuePtr) { Stop(__func__); }
void CFNumberFormatterSetFormat(CFNumberFormatterRef formatter, CFStringRef formatString) { Stop(__func__); }
void CFNumberFormatterSetProperty(CFNumberFormatterRef formatter, CFNumberFormatterKey key, CFTypeRef value) { Stop(__func__); }
CFIndex CFNumberGetByteSize(CFNumberRef number) { Stop(__func__); }
CFNumberType CFNumberGetType(CFNumberRef number) { Stop(__func__); }
CFTypeID CFNumberGetTypeID(void) { Stop(__func__); }
Boolean CFNumberGetValue(CFNumberRef number, CFNumberType theType, void *valuePtr) { Stop(__func__); }
Boolean CFNumberIsFloatType(CFNumberRef number) { Stop(__func__); }
void CFPlugInAddInstanceForFactory(CFUUIDRef factoryID) { Stop(__func__); }
CFPlugInRef CFPlugInCreate(CFAllocatorRef allocator, CFURLRef plugInURL) { Stop(__func__); }
CFArrayRef CFPlugInFindFactoriesForPlugInType(CFUUIDRef typeUUID) { Stop(__func__); }
CFArrayRef CFPlugInFindFactoriesForPlugInTypeInPlugIn(CFUUIDRef typeUUID, CFPlugInRef plugIn) { Stop(__func__); }
CFBundleRef CFPlugInGetBundle(CFPlugInRef plugIn) { Stop(__func__); }
CFTypeID CFPlugInGetTypeID(void) { Stop(__func__); }
void *CFPlugInInstanceCreate(CFAllocatorRef allocator, CFUUIDRef factoryUUID, CFUUIDRef typeUUID) { Stop(__func__); }
CFPlugInInstanceRef CFPlugInInstanceCreateWithInstanceDataSize(CFAllocatorRef allocator, CFIndex instanceDataSize, CFPlugInInstanceDeallocateInstanceDataFunction deallocateInstanceFunction, CFStringRef factoryName, CFPlugInInstanceGetInterfaceFunction getInterfaceFunction) { Stop(__func__); }
CFStringRef CFPlugInInstanceGetFactoryName(CFPlugInInstanceRef instance) { Stop(__func__); }
void *CFPlugInInstanceGetInstanceData(CFPlugInInstanceRef instance) { Stop(__func__); }
Boolean CFPlugInInstanceGetInterfaceFunctionTable(CFPlugInInstanceRef instance, CFStringRef interfaceName, void **ftbl) { Stop(__func__); }
CFTypeID CFPlugInInstanceGetTypeID(void) { Stop(__func__); }
Boolean CFPlugInIsLoadOnDemand(CFPlugInRef plugIn) { Stop(__func__); }
Boolean CFPlugInRegisterFactoryFunction(CFUUIDRef factoryUUID, CFPlugInFactoryFunction func) { Stop(__func__); }
Boolean CFPlugInRegisterFactoryFunctionByName(CFUUIDRef factoryUUID, CFPlugInRef plugIn, CFStringRef functionName) { Stop(__func__); }
Boolean CFPlugInRegisterPlugInType(CFUUIDRef factoryUUID, CFUUIDRef typeUUID) { Stop(__func__); }
void CFPlugInRemoveInstanceForFactory(CFUUIDRef factoryID) { Stop(__func__); }
void CFPlugInSetLoadOnDemand(CFPlugInRef plugIn, Boolean flag) { Stop(__func__); }
Boolean CFPlugInUnregisterFactory(CFUUIDRef factoryUUID) { Stop(__func__); }
Boolean CFPlugInUnregisterPlugInType(CFUUIDRef factoryUUID, CFUUIDRef typeUUID) { Stop(__func__); }
void CFPreferencesAddSuitePreferencesToApp(CFStringRef _Nonnull applicationID, CFStringRef _Nonnull suiteID) { Stop(__func__); }
Boolean CFPreferencesAppSynchronize(CFStringRef _Nonnull applicationID) { Stop(__func__); }
Boolean CFPreferencesAppValueIsForced(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID) { Stop(__func__); }
CFPropertyListRef _Nullable CFPreferencesCopyAppValue(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID) { Stop(__func__); }
CFArrayRef _Nullable CFPreferencesCopyApplicationList(CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName) { Stop(__func__); }
CFArrayRef _Nullable CFPreferencesCopyKeyList(CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName) { Stop(__func__); }
CFDictionaryRef _Nonnull CFPreferencesCopyMultiple(CFArrayRef _Nullable keysToFetch, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName) { Stop(__func__); }
CFPropertyListRef _Nullable CFPreferencesCopyValue(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName) { Stop(__func__); }
Boolean CFPreferencesGetAppBooleanValue(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID, Boolean * _Nullable keyExistsAndHasValidFormat) { Stop(__func__); }
CFIndex CFPreferencesGetAppIntegerValue(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID, Boolean * _Nullable keyExistsAndHasValidFormat) { Stop(__func__); }
void CFPreferencesRemoveSuitePreferencesFromApp(CFStringRef _Nonnull applicationID, CFStringRef _Nonnull suiteID) { Stop(__func__); }
void CFPreferencesSetAppValue(CFStringRef _Nonnull key, CFPropertyListRef _Nullable value, CFStringRef _Nonnull applicationID) { Stop(__func__); }
void CFPreferencesSetMultiple(CFDictionaryRef _Nullable keysToSet, CFArrayRef _Nullable keysToRemove, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName) { Stop(__func__); }
void CFPreferencesSetValue(CFStringRef _Nonnull key, CFPropertyListRef _Nullable value, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName) { Stop(__func__); }
Boolean CFPreferencesSynchronize(CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName) { Stop(__func__); }
CFDataRef CFPropertyListCreateData(CFAllocatorRef allocator, CFPropertyListRef propertyList, CFPropertyListFormat format, CFOptionFlags options, CFErrorRef *error) { Stop(__func__); }
CFPropertyListRef CFPropertyListCreateDeepCopy(CFAllocatorRef allocator, CFPropertyListRef propertyList, CFOptionFlags mutabilityOption) { Stop(__func__); }
CFPropertyListRef CFPropertyListCreateFromStream(CFAllocatorRef allocator, CFReadStreamRef stream, CFIndex streamLength, CFOptionFlags mutabilityOption, CFPropertyListFormat *format, CFStringRef *errorString) { Stop(__func__); }
CFPropertyListRef CFPropertyListCreateFromXMLData(CFAllocatorRef allocator, CFDataRef xmlData, CFOptionFlags mutabilityOption, CFStringRef *errorString) { Stop(__func__); }
CFPropertyListRef CFPropertyListCreateWithData(CFAllocatorRef allocator, CFDataRef data, CFOptionFlags options, CFPropertyListFormat *format, CFErrorRef *error) { Stop(__func__); }
CFPropertyListRef CFPropertyListCreateWithStream(CFAllocatorRef allocator, CFReadStreamRef stream, CFIndex streamLength, CFOptionFlags options, CFPropertyListFormat *format, CFErrorRef *error) { Stop(__func__); }
CFDataRef CFPropertyListCreateXMLData(CFAllocatorRef allocator, CFPropertyListRef propertyList) { Stop(__func__); }
Boolean CFPropertyListIsValid(CFPropertyListRef plist, CFPropertyListFormat format) { Stop(__func__); }
CFIndex CFPropertyListWrite(CFPropertyListRef propertyList, CFWriteStreamRef stream, CFPropertyListFormat format, CFOptionFlags options, CFErrorRef *error) { Stop(__func__); }
CFIndex CFPropertyListWriteToStream(CFPropertyListRef propertyList, CFWriteStreamRef stream, CFPropertyListFormat format, CFStringRef *errorString) { Stop(__func__); }
void CFReadStreamClose(CFReadStreamRef _Null_unspecified stream) { Stop(__func__); }
dispatch_queue_t _Null_unspecified CFReadStreamCopyDispatchQueue(CFReadStreamRef _Null_unspecified stream) { Stop(__func__); }
CFErrorRef _Null_unspecified CFReadStreamCopyError(CFReadStreamRef _Null_unspecified stream) { Stop(__func__); }
CFTypeRef _Null_unspecified CFReadStreamCopyProperty(CFReadStreamRef _Null_unspecified stream, CFStreamPropertyKey _Null_unspecified propertyName) { Stop(__func__); }
CFReadStreamRef _Null_unspecified CFReadStreamCreateWithBytesNoCopy(CFAllocatorRef _Null_unspecified alloc, const UInt8 * _Null_unspecified bytes, CFIndex length, CFAllocatorRef _Null_unspecified bytesDeallocator) { Stop(__func__); }
CFReadStreamRef _Null_unspecified CFReadStreamCreateWithFile(CFAllocatorRef _Null_unspecified alloc, CFURLRef _Null_unspecified fileURL) { Stop(__func__); }
const UInt8 * _Null_unspecified CFReadStreamGetBuffer(CFReadStreamRef _Null_unspecified stream, CFIndex maxBytesToRead, CFIndex * _Null_unspecified numBytesRead) { Stop(__func__); }
CFStreamError CFReadStreamGetError(CFReadStreamRef _Null_unspecified stream) { Stop(__func__); }
CFStreamStatus CFReadStreamGetStatus(CFReadStreamRef _Null_unspecified stream) { Stop(__func__); }
CFTypeID CFReadStreamGetTypeID(void) { Stop(__func__); }
Boolean CFReadStreamHasBytesAvailable(CFReadStreamRef _Null_unspecified stream) { Stop(__func__); }
Boolean CFReadStreamOpen(CFReadStreamRef _Null_unspecified stream) { Stop(__func__); }
CFIndex CFReadStreamRead(CFReadStreamRef _Null_unspecified stream, UInt8 * _Null_unspecified buffer, CFIndex bufferLength) { Stop(__func__); }
void CFReadStreamScheduleWithRunLoop(CFReadStreamRef _Null_unspecified stream, CFRunLoopRef _Null_unspecified runLoop, CFRunLoopMode _Null_unspecified runLoopMode) { Stop(__func__); }
Boolean CFReadStreamSetClient(CFReadStreamRef _Null_unspecified stream, CFOptionFlags streamEvents, CFReadStreamClientCallBack _Null_unspecified clientCB, CFStreamClientContext * _Null_unspecified clientContext) { Stop(__func__); }
void CFReadStreamSetDispatchQueue(CFReadStreamRef _Null_unspecified stream, dispatch_queue_t _Null_unspecified q) { Stop(__func__); }
Boolean CFReadStreamSetProperty(CFReadStreamRef _Null_unspecified stream, CFStreamPropertyKey _Null_unspecified propertyName, CFTypeRef _Null_unspecified propertyValue) { Stop(__func__); }
void CFReadStreamUnscheduleFromRunLoop(CFReadStreamRef _Null_unspecified stream, CFRunLoopRef _Null_unspecified runLoop, CFRunLoopMode _Null_unspecified runLoopMode) { Stop(__func__); }
void CFRelease(CFTypeRef cf) { Stop(__func__); }
CFTypeRef CFRetain(CFTypeRef cf) { Stop(__func__); }
void CFRunLoopAddCommonMode(CFRunLoopRef rl, CFRunLoopMode mode) { Stop(__func__); }
void CFRunLoopAddObserver(CFRunLoopRef rl, CFRunLoopObserverRef observer, CFRunLoopMode mode) { Stop(__func__); }
void CFRunLoopAddSource(CFRunLoopRef rl, CFRunLoopSourceRef source, CFRunLoopMode mode) { Stop(__func__); }
void CFRunLoopAddTimer(CFRunLoopRef rl, CFRunLoopTimerRef timer, CFRunLoopMode mode) { Stop(__func__); }
Boolean CFRunLoopContainsObserver(CFRunLoopRef rl, CFRunLoopObserverRef observer, CFRunLoopMode mode) { Stop(__func__); }
Boolean CFRunLoopContainsSource(CFRunLoopRef rl, CFRunLoopSourceRef source, CFRunLoopMode mode) { Stop(__func__); }
Boolean CFRunLoopContainsTimer(CFRunLoopRef rl, CFRunLoopTimerRef timer, CFRunLoopMode mode) { Stop(__func__); }
CFArrayRef CFRunLoopCopyAllModes(CFRunLoopRef rl) { Stop(__func__); }
CFRunLoopMode CFRunLoopCopyCurrentMode(CFRunLoopRef rl) { Stop(__func__); }
CFRunLoopRef CFRunLoopGetCurrent(void) { Stop(__func__); }
CFRunLoopRef CFRunLoopGetMain(void) { Stop(__func__); }
CFAbsoluteTime CFRunLoopGetNextTimerFireDate(CFRunLoopRef rl, CFRunLoopMode mode) { Stop(__func__); }
CFTypeID CFRunLoopGetTypeID(void) { Stop(__func__); }
Boolean CFRunLoopIsWaiting(CFRunLoopRef rl) { Stop(__func__); }
CFRunLoopObserverRef CFRunLoopObserverCreate(CFAllocatorRef allocator, CFOptionFlags activities, Boolean repeats, CFIndex order, CFRunLoopObserverCallBack callout, CFRunLoopObserverContext *context) { Stop(__func__); }
CFRunLoopObserverRef CFRunLoopObserverCreateWithHandler(CFAllocatorRef allocator, CFOptionFlags activities, Boolean repeats, CFIndex order, void (^block)(CFRunLoopObserverRef, CFRunLoopActivity)) { Stop(__func__); }
Boolean CFRunLoopObserverDoesRepeat(CFRunLoopObserverRef observer) { Stop(__func__); }
CFOptionFlags CFRunLoopObserverGetActivities(CFRunLoopObserverRef observer) { Stop(__func__); }
void CFRunLoopObserverGetContext(CFRunLoopObserverRef observer, CFRunLoopObserverContext *context) { Stop(__func__); }
CFIndex CFRunLoopObserverGetOrder(CFRunLoopObserverRef observer) { Stop(__func__); }
CFTypeID CFRunLoopObserverGetTypeID(void) { Stop(__func__); }
void CFRunLoopObserverInvalidate(CFRunLoopObserverRef observer) { Stop(__func__); }
Boolean CFRunLoopObserverIsValid(CFRunLoopObserverRef observer) { Stop(__func__); }
void CFRunLoopPerformBlock(CFRunLoopRef rl, CFTypeRef mode, void (^block)(void)) { Stop(__func__); }
void CFRunLoopRemoveObserver(CFRunLoopRef rl, CFRunLoopObserverRef observer, CFRunLoopMode mode) { Stop(__func__); }
void CFRunLoopRemoveSource(CFRunLoopRef rl, CFRunLoopSourceRef source, CFRunLoopMode mode) { Stop(__func__); }
void CFRunLoopRemoveTimer(CFRunLoopRef rl, CFRunLoopTimerRef timer, CFRunLoopMode mode) { Stop(__func__); }
void CFRunLoopRun(void) { Stop(__func__); }
CFRunLoopRunResult CFRunLoopRunInMode(CFRunLoopMode mode, CFTimeInterval seconds, Boolean returnAfterSourceHandled) { Stop(__func__); }
CFRunLoopSourceRef CFRunLoopSourceCreate(CFAllocatorRef allocator, CFIndex order, CFRunLoopSourceContext *context) { Stop(__func__); }
void CFRunLoopSourceGetContext(CFRunLoopSourceRef source, CFRunLoopSourceContext *context) { Stop(__func__); }
CFIndex CFRunLoopSourceGetOrder(CFRunLoopSourceRef source) { Stop(__func__); }
CFTypeID CFRunLoopSourceGetTypeID(void) { Stop(__func__); }
void CFRunLoopSourceInvalidate(CFRunLoopSourceRef source) { Stop(__func__); }
Boolean CFRunLoopSourceIsValid(CFRunLoopSourceRef source) { Stop(__func__); }
void CFRunLoopSourceSignal(CFRunLoopSourceRef source) { Stop(__func__); }
void CFRunLoopStop(CFRunLoopRef rl) { Stop(__func__); }
CFRunLoopTimerRef CFRunLoopTimerCreate(CFAllocatorRef allocator, CFAbsoluteTime fireDate, CFTimeInterval interval, CFOptionFlags flags, CFIndex order, CFRunLoopTimerCallBack callout, CFRunLoopTimerContext *context) { Stop(__func__); }
CFRunLoopTimerRef CFRunLoopTimerCreateWithHandler(CFAllocatorRef allocator, CFAbsoluteTime fireDate, CFTimeInterval interval, CFOptionFlags flags, CFIndex order, void (^block)(CFRunLoopTimerRef)) { Stop(__func__); }
Boolean CFRunLoopTimerDoesRepeat(CFRunLoopTimerRef timer) { Stop(__func__); }
void CFRunLoopTimerGetContext(CFRunLoopTimerRef timer, CFRunLoopTimerContext *context) { Stop(__func__); }
CFTimeInterval CFRunLoopTimerGetInterval(CFRunLoopTimerRef timer) { Stop(__func__); }
CFAbsoluteTime CFRunLoopTimerGetNextFireDate(CFRunLoopTimerRef timer) { Stop(__func__); }
CFIndex CFRunLoopTimerGetOrder(CFRunLoopTimerRef timer) { Stop(__func__); }
CFTimeInterval CFRunLoopTimerGetTolerance(CFRunLoopTimerRef timer) { Stop(__func__); }
CFTypeID CFRunLoopTimerGetTypeID(void) { Stop(__func__); }
void CFRunLoopTimerInvalidate(CFRunLoopTimerRef timer) { Stop(__func__); }
Boolean CFRunLoopTimerIsValid(CFRunLoopTimerRef timer) { Stop(__func__); }
void CFRunLoopTimerSetNextFireDate(CFRunLoopTimerRef timer, CFAbsoluteTime fireDate) { Stop(__func__); }
void CFRunLoopTimerSetTolerance(CFRunLoopTimerRef timer, CFTimeInterval tolerance) { Stop(__func__); }
void CFRunLoopWakeUp(CFRunLoopRef rl) { Stop(__func__); }
void CFSetAddValue(CFMutableSetRef theSet, const void *value) { Stop(__func__); }
void CFSetApplyFunction(CFSetRef theSet, CFSetApplierFunction applier, void *context) { Stop(__func__); }
Boolean CFSetContainsValue(CFSetRef theSet, const void *value) { Stop(__func__); }
CFSetRef CFSetCreate(CFAllocatorRef allocator, const void **values, CFIndex numValues, const CFSetCallBacks *callBacks) { Stop(__func__); }
CFSetRef CFSetCreateCopy(CFAllocatorRef allocator, CFSetRef theSet) { Stop(__func__); }
CFMutableSetRef CFSetCreateMutable(CFAllocatorRef allocator, CFIndex capacity, const CFSetCallBacks *callBacks) { Stop(__func__); }
CFMutableSetRef CFSetCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFSetRef theSet) { Stop(__func__); }
CFIndex CFSetGetCount(CFSetRef theSet) { Stop(__func__); }
CFIndex CFSetGetCountOfValue(CFSetRef theSet, const void *value) { Stop(__func__); }
CFTypeID CFSetGetTypeID(void) { Stop(__func__); }
const void *CFSetGetValue(CFSetRef theSet, const void *value) { Stop(__func__); }
Boolean CFSetGetValueIfPresent(CFSetRef theSet, const void *candidate, const void **value) { Stop(__func__); }
void CFSetGetValues(CFSetRef theSet, const void **values) { Stop(__func__); }
void CFSetRemoveAllValues(CFMutableSetRef theSet) { Stop(__func__); }
void CFSetRemoveValue(CFMutableSetRef theSet, const void *value) { Stop(__func__); }
void CFSetReplaceValue(CFMutableSetRef theSet, const void *value) { Stop(__func__); }
void CFSetSetValue(CFMutableSetRef theSet, const void *value) { Stop(__func__); }
void CFShow(CFTypeRef obj) { Stop(__func__); }
void CFShowStr(CFStringRef str) { Stop(__func__); }
CFSocketError CFSocketConnectToAddress(CFSocketRef s, CFDataRef address, CFTimeInterval timeout) { Stop(__func__); }
CFDataRef CFSocketCopyAddress(CFSocketRef s) { Stop(__func__); }
CFDataRef CFSocketCopyPeerAddress(CFSocketRef s) { Stop(__func__); }
CFSocketError CFSocketCopyRegisteredSocketSignature(const CFSocketSignature *nameServerSignature, CFTimeInterval timeout, CFStringRef name, CFSocketSignature *signature, CFDataRef *nameServerAddress) { Stop(__func__); }
CFSocketError CFSocketCopyRegisteredValue(const CFSocketSignature *nameServerSignature, CFTimeInterval timeout, CFStringRef name, CFPropertyListRef *value, CFDataRef *nameServerAddress) { Stop(__func__); }
CFSocketRef CFSocketCreate(CFAllocatorRef allocator, SInt32 protocolFamily, SInt32 socketType, SInt32 protocol, CFOptionFlags callBackTypes, CFSocketCallBack callout, const CFSocketContext *context) { Stop(__func__); }
CFSocketRef CFSocketCreateConnectedToSocketSignature(CFAllocatorRef allocator, const CFSocketSignature *signature, CFOptionFlags callBackTypes, CFSocketCallBack callout, const CFSocketContext *context, CFTimeInterval timeout) { Stop(__func__); }
CFRunLoopSourceRef CFSocketCreateRunLoopSource(CFAllocatorRef allocator, CFSocketRef s, CFIndex order) { Stop(__func__); }
CFSocketRef CFSocketCreateWithNative(CFAllocatorRef allocator, CFSocketNativeHandle sock, CFOptionFlags callBackTypes, CFSocketCallBack callout, const CFSocketContext *context) { Stop(__func__); }
CFSocketRef CFSocketCreateWithSocketSignature(CFAllocatorRef allocator, const CFSocketSignature *signature, CFOptionFlags callBackTypes, CFSocketCallBack callout, const CFSocketContext *context) { Stop(__func__); }
void CFSocketDisableCallBacks(CFSocketRef s, CFOptionFlags callBackTypes) { Stop(__func__); }
void CFSocketEnableCallBacks(CFSocketRef s, CFOptionFlags callBackTypes) { Stop(__func__); }
void CFSocketGetContext(CFSocketRef s, CFSocketContext *context) { Stop(__func__); }
UInt16 CFSocketGetDefaultNameRegistryPortNumber(void) { Stop(__func__); }
CFSocketNativeHandle CFSocketGetNative(CFSocketRef s) { Stop(__func__); }
CFOptionFlags CFSocketGetSocketFlags(CFSocketRef s) { Stop(__func__); }
CFTypeID CFSocketGetTypeID(void) { Stop(__func__); }
void CFSocketInvalidate(CFSocketRef s) { Stop(__func__); }
Boolean CFSocketIsValid(CFSocketRef s) { Stop(__func__); }
CFSocketError CFSocketRegisterSocketSignature(const CFSocketSignature *nameServerSignature, CFTimeInterval timeout, CFStringRef name, const CFSocketSignature *signature) { Stop(__func__); }
CFSocketError CFSocketRegisterValue(const CFSocketSignature *nameServerSignature, CFTimeInterval timeout, CFStringRef name, CFPropertyListRef value) { Stop(__func__); }
CFSocketError CFSocketSendData(CFSocketRef s, CFDataRef address, CFDataRef data, CFTimeInterval timeout) { Stop(__func__); }
CFSocketError CFSocketSetAddress(CFSocketRef s, CFDataRef address) { Stop(__func__); }
void CFSocketSetDefaultNameRegistryPortNumber(UInt16 port) { Stop(__func__); }
void CFSocketSetSocketFlags(CFSocketRef s, CFOptionFlags flags) { Stop(__func__); }
CFSocketError CFSocketUnregister(const CFSocketSignature *nameServerSignature, CFTimeInterval timeout, CFStringRef name) { Stop(__func__); }
void CFStreamCreateBoundPair(CFAllocatorRef _Null_unspecified alloc, CFReadStreamRef _Null_unspecified * _Null_unspecified readStream, CFWriteStreamRef _Null_unspecified * _Null_unspecified writeStream, CFIndex transferBufferSize) { Stop(__func__); }
void CFStreamCreatePairWithPeerSocketSignature(CFAllocatorRef _Null_unspecified alloc, const CFSocketSignature * _Null_unspecified signature, CFReadStreamRef _Null_unspecified * _Null_unspecified readStream, CFWriteStreamRef _Null_unspecified * _Null_unspecified writeStream) { Stop(__func__); }
void CFStreamCreatePairWithSocket(CFAllocatorRef _Null_unspecified alloc, CFSocketNativeHandle sock, CFReadStreamRef _Null_unspecified * _Null_unspecified readStream, CFWriteStreamRef _Null_unspecified * _Null_unspecified writeStream) { Stop(__func__); }
void CFStreamCreatePairWithSocketToHost(CFAllocatorRef _Null_unspecified alloc, CFStringRef _Null_unspecified host, UInt32 port, CFReadStreamRef _Null_unspecified * _Null_unspecified readStream, CFWriteStreamRef _Null_unspecified * _Null_unspecified writeStream) { Stop(__func__); }
void CFStringAppend(CFMutableStringRef theString, CFStringRef appendedString) { Stop(__func__); }
void CFStringAppendCString(CFMutableStringRef theString, const char *cStr, CFStringEncoding encoding) { Stop(__func__); }
void CFStringAppendCharacters(CFMutableStringRef theString, const UniChar *chars, CFIndex numChars) { Stop(__func__); }
void CFStringAppendFormat(CFMutableStringRef theString, CFDictionaryRef formatOptions, CFStringRef format, ...) { Stop(__func__); }
void CFStringAppendFormatAndArguments(CFMutableStringRef theString, CFDictionaryRef formatOptions, CFStringRef format, va_list arguments) { Stop(__func__); }
void CFStringAppendPascalString(CFMutableStringRef theString, ConstStr255Param pStr, CFStringEncoding encoding) { Stop(__func__); }
void CFStringCapitalize(CFMutableStringRef theString, CFLocaleRef locale) { Stop(__func__); }
CFComparisonResult CFStringCompare(CFStringRef theString1, CFStringRef theString2, CFStringCompareFlags compareOptions) { Stop(__func__); }
CFComparisonResult CFStringCompareWithOptions(CFStringRef theString1, CFStringRef theString2, CFRange rangeToCompare, CFStringCompareFlags compareOptions) { Stop(__func__); }
CFComparisonResult CFStringCompareWithOptionsAndLocale(CFStringRef theString1, CFStringRef theString2, CFRange rangeToCompare, CFStringCompareFlags compareOptions, CFLocaleRef locale) { Stop(__func__); }
CFStringRef CFStringConvertEncodingToIANACharSetName(CFStringEncoding encoding) { Stop(__func__); }
unsigned long CFStringConvertEncodingToNSStringEncoding(CFStringEncoding encoding) { Stop(__func__); }
UInt32 CFStringConvertEncodingToWindowsCodepage(CFStringEncoding encoding) { Stop(__func__); }
CFStringEncoding CFStringConvertIANACharSetNameToEncoding(CFStringRef theString) { Stop(__func__); }
CFStringEncoding CFStringConvertNSStringEncodingToEncoding(unsigned long encoding) { Stop(__func__); }
CFStringEncoding CFStringConvertWindowsCodepageToEncoding(UInt32 codepage) { Stop(__func__); }
CFArrayRef CFStringCreateArrayBySeparatingStrings(CFAllocatorRef alloc, CFStringRef theString, CFStringRef separatorString) { Stop(__func__); }
CFArrayRef CFStringCreateArrayWithFindResults(CFAllocatorRef alloc, CFStringRef theString, CFStringRef stringToFind, CFRange rangeToSearch, CFStringCompareFlags compareOptions) { Stop(__func__); }
CFStringRef CFStringCreateByCombiningStrings(CFAllocatorRef alloc, CFArrayRef theArray, CFStringRef separatorString) { Stop(__func__); }
CFStringRef CFStringCreateCopy(CFAllocatorRef alloc, CFStringRef theString) { Stop(__func__); }
CFDataRef CFStringCreateExternalRepresentation(CFAllocatorRef alloc, CFStringRef theString, CFStringEncoding encoding, UInt8 lossByte) { Stop(__func__); }
CFStringRef CFStringCreateFromExternalRepresentation(CFAllocatorRef alloc, CFDataRef data, CFStringEncoding encoding) { Stop(__func__); }
CFMutableStringRef CFStringCreateMutable(CFAllocatorRef alloc, CFIndex maxLength) { Stop(__func__); }
CFMutableStringRef CFStringCreateMutableCopy(CFAllocatorRef alloc, CFIndex maxLength, CFStringRef theString) { Stop(__func__); }
CFMutableStringRef CFStringCreateMutableWithExternalCharactersNoCopy(CFAllocatorRef alloc, UniChar *chars, CFIndex numChars, CFIndex capacity, CFAllocatorRef externalCharactersAllocator) { Stop(__func__); }
CFStringRef CFStringCreateStringWithValidatedFormat(CFAllocatorRef alloc, CFDictionaryRef formatOptions, CFStringRef validFormatSpecifiers, CFStringRef format, CFErrorRef *errorPtr, ...) { Stop(__func__); }
CFStringRef CFStringCreateStringWithValidatedFormatAndArguments(CFAllocatorRef alloc, CFDictionaryRef formatOptions, CFStringRef validFormatSpecifiers, CFStringRef format, va_list arguments, CFErrorRef *errorPtr) { Stop(__func__); }
CFStringRef CFStringCreateWithBytes(CFAllocatorRef alloc, const UInt8 *bytes, CFIndex numBytes, CFStringEncoding encoding, Boolean isExternalRepresentation) { Stop(__func__); }
CFStringRef CFStringCreateWithBytesNoCopy(CFAllocatorRef alloc, const UInt8 *bytes, CFIndex numBytes, CFStringEncoding encoding, Boolean isExternalRepresentation, CFAllocatorRef contentsDeallocator) { Stop(__func__); }
CFStringRef CFStringCreateWithCString(CFAllocatorRef alloc, const char *cStr, CFStringEncoding encoding) { Stop(__func__); }
CFStringRef CFStringCreateWithCStringNoCopy(CFAllocatorRef alloc, const char *cStr, CFStringEncoding encoding, CFAllocatorRef contentsDeallocator) { Stop(__func__); }
CFStringRef CFStringCreateWithCharacters(CFAllocatorRef alloc, const UniChar *chars, CFIndex numChars) { Stop(__func__); }
CFStringRef CFStringCreateWithCharactersNoCopy(CFAllocatorRef alloc, const UniChar *chars, CFIndex numChars, CFAllocatorRef contentsDeallocator) { Stop(__func__); }
CFStringRef CFStringCreateWithFileSystemRepresentation(CFAllocatorRef alloc, const char *buffer) { Stop(__func__); }
CFStringRef CFStringCreateWithFormat(CFAllocatorRef alloc, CFDictionaryRef formatOptions, CFStringRef format, ...) { Stop(__func__); }
CFStringRef CFStringCreateWithFormatAndArguments(CFAllocatorRef alloc, CFDictionaryRef formatOptions, CFStringRef format, va_list arguments) { Stop(__func__); }
CFStringRef CFStringCreateWithPascalString(CFAllocatorRef alloc, ConstStr255Param pStr, CFStringEncoding encoding) { Stop(__func__); }
CFStringRef CFStringCreateWithPascalStringNoCopy(CFAllocatorRef alloc, ConstStr255Param pStr, CFStringEncoding encoding, CFAllocatorRef contentsDeallocator) { Stop(__func__); }
CFStringRef CFStringCreateWithSubstring(CFAllocatorRef alloc, CFStringRef str, CFRange range) { Stop(__func__); }
void CFStringDelete(CFMutableStringRef theString, CFRange range) { Stop(__func__); }
CFRange CFStringFind(CFStringRef theString, CFStringRef stringToFind, CFStringCompareFlags compareOptions) { Stop(__func__); }
CFIndex CFStringFindAndReplace(CFMutableStringRef theString, CFStringRef stringToFind, CFStringRef replacementString, CFRange rangeToSearch, CFStringCompareFlags compareOptions) { Stop(__func__); }
Boolean CFStringFindCharacterFromSet(CFStringRef theString, CFCharacterSetRef theSet, CFRange rangeToSearch, CFStringCompareFlags searchOptions, CFRange *result) { Stop(__func__); }
Boolean CFStringFindWithOptions(CFStringRef theString, CFStringRef stringToFind, CFRange rangeToSearch, CFStringCompareFlags searchOptions, CFRange *result) { Stop(__func__); }
Boolean CFStringFindWithOptionsAndLocale(CFStringRef theString, CFStringRef stringToFind, CFRange rangeToSearch, CFStringCompareFlags searchOptions, CFLocaleRef locale, CFRange *result) { Stop(__func__); }
void CFStringFold(CFMutableStringRef theString, CFStringCompareFlags theFlags, CFLocaleRef theLocale) { Stop(__func__); }
CFIndex CFStringGetBytes(CFStringRef theString, CFRange range, CFStringEncoding encoding, UInt8 lossByte, Boolean isExternalRepresentation, UInt8 *buffer, CFIndex maxBufLen, CFIndex *usedBufLen) { Stop(__func__); }
Boolean CFStringGetCString(CFStringRef theString, char *buffer, CFIndex bufferSize, CFStringEncoding encoding) { Stop(__func__); }
const char *CFStringGetCStringPtr(CFStringRef theString, CFStringEncoding encoding) { Stop(__func__); }
UniChar CFStringGetCharacterAtIndex(CFStringRef theString, CFIndex idx) { Stop(__func__); }
void CFStringGetCharacters(CFStringRef theString, CFRange range, UniChar *buffer) { Stop(__func__); }
const UniChar *CFStringGetCharactersPtr(CFStringRef theString) { Stop(__func__); }
double CFStringGetDoubleValue(CFStringRef str) { Stop(__func__); }
CFStringEncoding CFStringGetFastestEncoding(CFStringRef theString) { Stop(__func__); }
Boolean CFStringGetFileSystemRepresentation(CFStringRef string, char *buffer, CFIndex maxBufLen) { Stop(__func__); }
CFIndex CFStringGetHyphenationLocationBeforeIndex(CFStringRef string, CFIndex location, CFRange limitRange, CFOptionFlags options, CFLocaleRef locale, UTF32Char *character) { Stop(__func__); }
SInt32 CFStringGetIntValue(CFStringRef str) { Stop(__func__); }
CFIndex CFStringGetLength(CFStringRef theString) { Stop(__func__); }
void CFStringGetLineBounds(CFStringRef theString, CFRange range, CFIndex *lineBeginIndex, CFIndex *lineEndIndex, CFIndex *contentsEndIndex) { Stop(__func__); }
const CFStringEncoding *CFStringGetListOfAvailableEncodings(void) { Stop(__func__); }
CFIndex CFStringGetMaximumSizeForEncoding(CFIndex length, CFStringEncoding encoding) { Stop(__func__); }
CFIndex CFStringGetMaximumSizeOfFileSystemRepresentation(CFStringRef string) { Stop(__func__); }
CFStringEncoding CFStringGetMostCompatibleMacStringEncoding(CFStringEncoding encoding) { Stop(__func__); }
CFStringRef CFStringGetNameOfEncoding(CFStringEncoding encoding) { Stop(__func__); }
void CFStringGetParagraphBounds(CFStringRef string, CFRange range, CFIndex *parBeginIndex, CFIndex *parEndIndex, CFIndex *contentsEndIndex) { Stop(__func__); }
Boolean CFStringGetPascalString(CFStringRef theString, StringPtr buffer, CFIndex bufferSize, CFStringEncoding encoding) { Stop(__func__); }
ConstStringPtr CFStringGetPascalStringPtr(CFStringRef theString, CFStringEncoding encoding) { Stop(__func__); }
CFRange CFStringGetRangeOfComposedCharactersAtIndex(CFStringRef theString, CFIndex theIndex) { Stop(__func__); }
CFStringEncoding CFStringGetSmallestEncoding(CFStringRef theString) { Stop(__func__); }
CFStringEncoding CFStringGetSystemEncoding(void) { Stop(__func__); }
CFTypeID CFStringGetTypeID(void) { Stop(__func__); }
Boolean CFStringHasPrefix(CFStringRef theString, CFStringRef prefix) { Stop(__func__); }
Boolean CFStringHasSuffix(CFStringRef theString, CFStringRef suffix) { Stop(__func__); }
void CFStringInsert(CFMutableStringRef str, CFIndex idx, CFStringRef insertedStr) { Stop(__func__); }
Boolean CFStringIsEncodingAvailable(CFStringEncoding encoding) { Stop(__func__); }
Boolean CFStringIsHyphenationAvailableForLocale(CFLocaleRef locale) { Stop(__func__); }
void CFStringLowercase(CFMutableStringRef theString, CFLocaleRef locale) { Stop(__func__); }
void CFStringNormalize(CFMutableStringRef theString, CFStringNormalizationForm theForm) { Stop(__func__); }
void CFStringPad(CFMutableStringRef theString, CFStringRef padString, CFIndex length, CFIndex indexIntoPad) { Stop(__func__); }
void CFStringReplace(CFMutableStringRef theString, CFRange range, CFStringRef replacement) { Stop(__func__); }
void CFStringReplaceAll(CFMutableStringRef theString, CFStringRef replacement) { Stop(__func__); }
void CFStringSetExternalCharactersNoCopy(CFMutableStringRef theString, UniChar *chars, CFIndex length, CFIndex capacity) { Stop(__func__); }
CFStringTokenizerTokenType CFStringTokenizerAdvanceToNextToken(CFStringTokenizerRef tokenizer) { Stop(__func__); }
CFStringRef CFStringTokenizerCopyBestStringLanguage(CFStringRef string, CFRange range) { Stop(__func__); }
CFTypeRef CFStringTokenizerCopyCurrentTokenAttribute(CFStringTokenizerRef tokenizer, CFOptionFlags attribute) { Stop(__func__); }
CFStringTokenizerRef CFStringTokenizerCreate(CFAllocatorRef alloc, CFStringRef string, CFRange range, CFOptionFlags options, CFLocaleRef locale) { Stop(__func__); }
CFIndex CFStringTokenizerGetCurrentSubTokens(CFStringTokenizerRef tokenizer, CFRange *ranges, CFIndex maxRangeLength, CFMutableArrayRef derivedSubTokens) { Stop(__func__); }
CFRange CFStringTokenizerGetCurrentTokenRange(CFStringTokenizerRef tokenizer) { Stop(__func__); }
CFTypeID CFStringTokenizerGetTypeID(void) { Stop(__func__); }
CFStringTokenizerTokenType CFStringTokenizerGoToTokenAtIndex(CFStringTokenizerRef tokenizer, CFIndex index) { Stop(__func__); }
void CFStringTokenizerSetString(CFStringTokenizerRef tokenizer, CFStringRef string, CFRange range) { Stop(__func__); }
Boolean CFStringTransform(CFMutableStringRef string, CFRange *range, CFStringRef transform, Boolean reverse) { Stop(__func__); }
void CFStringTrim(CFMutableStringRef theString, CFStringRef trimString) { Stop(__func__); }
void CFStringTrimWhitespace(CFMutableStringRef theString) { Stop(__func__); }
void CFStringUppercase(CFMutableStringRef theString, CFLocaleRef locale) { Stop(__func__); }
CFStringRef CFTimeZoneCopyAbbreviation(CFTimeZoneRef tz, CFAbsoluteTime at) { Stop(__func__); }
CFDictionaryRef CFTimeZoneCopyAbbreviationDictionary(void) { Stop(__func__); }
CFTimeZoneRef CFTimeZoneCopyDefault(void) { Stop(__func__); }
CFArrayRef CFTimeZoneCopyKnownNames(void) { Stop(__func__); }
CFStringRef CFTimeZoneCopyLocalizedName(CFTimeZoneRef tz, CFTimeZoneNameStyle style, CFLocaleRef locale) { Stop(__func__); }
CFTimeZoneRef CFTimeZoneCopySystem(void) { Stop(__func__); }
CFTimeZoneRef CFTimeZoneCreate(CFAllocatorRef allocator, CFStringRef name, CFDataRef data) { Stop(__func__); }
CFTimeZoneRef CFTimeZoneCreateWithName(CFAllocatorRef allocator, CFStringRef name, Boolean tryAbbrev) { Stop(__func__); }
CFTimeZoneRef CFTimeZoneCreateWithTimeIntervalFromGMT(CFAllocatorRef allocator, CFTimeInterval ti) { Stop(__func__); }
CFDataRef CFTimeZoneGetData(CFTimeZoneRef tz) { Stop(__func__); }
CFTimeInterval CFTimeZoneGetDaylightSavingTimeOffset(CFTimeZoneRef tz, CFAbsoluteTime at) { Stop(__func__); }
CFStringRef CFTimeZoneGetName(CFTimeZoneRef tz) { Stop(__func__); }
CFAbsoluteTime CFTimeZoneGetNextDaylightSavingTimeTransition(CFTimeZoneRef tz, CFAbsoluteTime at) { Stop(__func__); }
CFTimeInterval CFTimeZoneGetSecondsFromGMT(CFTimeZoneRef tz, CFAbsoluteTime at) { Stop(__func__); }
CFTypeID CFTimeZoneGetTypeID(void) { Stop(__func__); }
Boolean CFTimeZoneIsDaylightSavingTime(CFTimeZoneRef tz, CFAbsoluteTime at) { Stop(__func__); }
void CFTimeZoneResetSystem(void) { Stop(__func__); }
void CFTimeZoneSetAbbreviationDictionary(CFDictionaryRef dict) { Stop(__func__); }
void CFTimeZoneSetDefault(CFTimeZoneRef tz) { Stop(__func__); }
void CFTreeAppendChild(CFTreeRef tree, CFTreeRef newChild) { Stop(__func__); }
void CFTreeApplyFunctionToChildren(CFTreeRef tree, CFTreeApplierFunction applier, void *context) { Stop(__func__); }
CFTreeRef CFTreeCreate(CFAllocatorRef allocator, const CFTreeContext *context) { Stop(__func__); }
CFTreeRef CFTreeFindRoot(CFTreeRef tree) { Stop(__func__); }
CFTreeRef CFTreeGetChildAtIndex(CFTreeRef tree, CFIndex idx) { Stop(__func__); }
CFIndex CFTreeGetChildCount(CFTreeRef tree) { Stop(__func__); }
void CFTreeGetChildren(CFTreeRef tree, CFTreeRef *children) { Stop(__func__); }
void CFTreeGetContext(CFTreeRef tree, CFTreeContext *context) { Stop(__func__); }
CFTreeRef CFTreeGetFirstChild(CFTreeRef tree) { Stop(__func__); }
CFTreeRef CFTreeGetNextSibling(CFTreeRef tree) { Stop(__func__); }
CFTreeRef CFTreeGetParent(CFTreeRef tree) { Stop(__func__); }
CFTypeID CFTreeGetTypeID(void) { Stop(__func__); }
void CFTreeInsertSibling(CFTreeRef tree, CFTreeRef newSibling) { Stop(__func__); }
void CFTreePrependChild(CFTreeRef tree, CFTreeRef newChild) { Stop(__func__); }
void CFTreeRemove(CFTreeRef tree) { Stop(__func__); }
void CFTreeRemoveAllChildren(CFTreeRef tree) { Stop(__func__); }
void CFTreeSetContext(CFTreeRef tree, const CFTreeContext *context) { Stop(__func__); }
void CFTreeSortChildren(CFTreeRef tree, CFComparatorFunction comparator, void *context) { Stop(__func__); }
Boolean CFURLCanBeDecomposed(CFURLRef anURL) { Stop(__func__); }
void CFURLClearResourcePropertyCache(CFURLRef url) { Stop(__func__); }
void CFURLClearResourcePropertyCacheForKey(CFURLRef url, CFStringRef key) { Stop(__func__); }
CFURLRef CFURLCopyAbsoluteURL(CFURLRef relativeURL) { Stop(__func__); }
CFStringRef CFURLCopyFileSystemPath(CFURLRef anURL, CFURLPathStyle pathStyle) { Stop(__func__); }
CFStringRef CFURLCopyFragment(CFURLRef anURL, CFStringRef charactersToLeaveEscaped) { Stop(__func__); }
CFStringRef CFURLCopyHostName(CFURLRef anURL) { Stop(__func__); }
CFStringRef CFURLCopyLastPathComponent(CFURLRef url) { Stop(__func__); }
CFStringRef CFURLCopyNetLocation(CFURLRef anURL) { Stop(__func__); }
CFStringRef CFURLCopyParameterString(CFURLRef anURL, CFStringRef charactersToLeaveEscaped) { Stop(__func__); }
CFStringRef CFURLCopyPassword(CFURLRef anURL) { Stop(__func__); }
CFStringRef CFURLCopyPath(CFURLRef anURL) { Stop(__func__); }
CFStringRef CFURLCopyPathExtension(CFURLRef url) { Stop(__func__); }
CFStringRef CFURLCopyQueryString(CFURLRef anURL, CFStringRef charactersToLeaveEscaped) { Stop(__func__); }
CFDictionaryRef CFURLCopyResourcePropertiesForKeys(CFURLRef url, CFArrayRef keys, CFErrorRef *error) { Stop(__func__); }
Boolean CFURLCopyResourcePropertyForKey(CFURLRef url, CFStringRef key, void *propertyValueTypeRefPtr, CFErrorRef *error) { Stop(__func__); }
CFStringRef CFURLCopyResourceSpecifier(CFURLRef anURL) { Stop(__func__); }
CFStringRef CFURLCopyScheme(CFURLRef anURL) { Stop(__func__); }
CFStringRef CFURLCopyStrictPath(CFURLRef anURL, Boolean *isAbsolute) { Stop(__func__); }
CFStringRef CFURLCopyUserName(CFURLRef anURL) { Stop(__func__); }
CFURLRef CFURLCreateAbsoluteURLWithBytes(CFAllocatorRef alloc, const UInt8 *relativeURLBytes, CFIndex length, CFStringEncoding encoding, CFURLRef baseURL, Boolean useCompatibilityMode) { Stop(__func__); }
CFDataRef CFURLCreateBookmarkData(CFAllocatorRef allocator, CFURLRef url, CFURLBookmarkCreationOptions options, CFArrayRef resourcePropertiesToInclude, CFURLRef relativeToURL, CFErrorRef *error) { Stop(__func__); }
CFDataRef CFURLCreateBookmarkDataFromAliasRecord(CFAllocatorRef allocatorRef, CFDataRef aliasRecordDataRef) { Stop(__func__); }
CFDataRef CFURLCreateBookmarkDataFromFile(CFAllocatorRef allocator, CFURLRef fileURL, CFErrorRef *errorRef) { Stop(__func__); }
CFURLRef CFURLCreateByResolvingBookmarkData(CFAllocatorRef allocator, CFDataRef bookmark, CFURLBookmarkResolutionOptions options, CFURLRef relativeToURL, CFArrayRef resourcePropertiesToInclude, Boolean *isStale, CFErrorRef *error) { Stop(__func__); }
CFURLRef CFURLCreateCopyAppendingPathComponent(CFAllocatorRef allocator, CFURLRef url, CFStringRef pathComponent, Boolean isDirectory) { Stop(__func__); }
CFURLRef CFURLCreateCopyAppendingPathExtension(CFAllocatorRef allocator, CFURLRef url, CFStringRef extension) { Stop(__func__); }
CFURLRef CFURLCreateCopyDeletingLastPathComponent(CFAllocatorRef allocator, CFURLRef url) { Stop(__func__); }
CFURLRef CFURLCreateCopyDeletingPathExtension(CFAllocatorRef allocator, CFURLRef url) { Stop(__func__); }
CFDataRef CFURLCreateData(CFAllocatorRef allocator, CFURLRef url, CFStringEncoding encoding, Boolean escapeWhitespace) { Stop(__func__); }
Boolean CFURLCreateDataAndPropertiesFromResource(CFAllocatorRef alloc, CFURLRef url, CFDataRef *resourceData, CFDictionaryRef *properties, CFArrayRef desiredProperties, SInt32 *errorCode) { Stop(__func__); }
CFURLRef CFURLCreateFilePathURL(CFAllocatorRef allocator, CFURLRef url, CFErrorRef *error) { Stop(__func__); }
CFURLRef CFURLCreateFileReferenceURL(CFAllocatorRef allocator, CFURLRef url, CFErrorRef *error) { Stop(__func__); }
CFURLRef CFURLCreateFromFSRef(CFAllocatorRef allocator, const struct FSRef *fsRef) { Stop(__func__); }
CFURLRef CFURLCreateFromFileSystemRepresentation(CFAllocatorRef allocator, const UInt8 *buffer, CFIndex bufLen, Boolean isDirectory) { Stop(__func__); }
CFURLRef CFURLCreateFromFileSystemRepresentationRelativeToBase(CFAllocatorRef allocator, const UInt8 *buffer, CFIndex bufLen, Boolean isDirectory, CFURLRef baseURL) { Stop(__func__); }
CFTypeRef CFURLCreatePropertyFromResource(CFAllocatorRef alloc, CFURLRef url, CFStringRef property, SInt32 *errorCode) { Stop(__func__); }
CFDictionaryRef CFURLCreateResourcePropertiesForKeysFromBookmarkData(CFAllocatorRef allocator, CFArrayRef resourcePropertiesToReturn, CFDataRef bookmark) { Stop(__func__); }
CFTypeRef CFURLCreateResourcePropertyForKeyFromBookmarkData(CFAllocatorRef allocator, CFStringRef resourcePropertyKey, CFDataRef bookmark) { Stop(__func__); }
CFStringRef CFURLCreateStringByAddingPercentEscapes(CFAllocatorRef allocator, CFStringRef originalString, CFStringRef charactersToLeaveUnescaped, CFStringRef legalURLCharactersToBeEscaped, CFStringEncoding encoding) { Stop(__func__); }
CFStringRef CFURLCreateStringByReplacingPercentEscapes(CFAllocatorRef allocator, CFStringRef originalString, CFStringRef charactersToLeaveEscaped) { Stop(__func__); }
CFStringRef CFURLCreateStringByReplacingPercentEscapesUsingEncoding(CFAllocatorRef allocator, CFStringRef origString, CFStringRef charsToLeaveEscaped, CFStringEncoding encoding) { Stop(__func__); }
CFURLRef CFURLCreateWithBytes(CFAllocatorRef allocator, const UInt8 *URLBytes, CFIndex length, CFStringEncoding encoding, CFURLRef baseURL) { Stop(__func__); }
CFURLRef CFURLCreateWithFileSystemPath(CFAllocatorRef allocator, CFStringRef filePath, CFURLPathStyle pathStyle, Boolean isDirectory) { Stop(__func__); }
CFURLRef CFURLCreateWithFileSystemPathRelativeToBase(CFAllocatorRef allocator, CFStringRef filePath, CFURLPathStyle pathStyle, Boolean isDirectory, CFURLRef baseURL) { Stop(__func__); }
CFURLRef CFURLCreateWithString(CFAllocatorRef allocator, CFStringRef URLString, CFURLRef baseURL) { Stop(__func__); }
Boolean CFURLDestroyResource(CFURLRef url, SInt32 *errorCode) { Stop(__func__); }
CFURLEnumeratorRef CFURLEnumeratorCreateForDirectoryURL(CFAllocatorRef alloc, CFURLRef directoryURL, CFURLEnumeratorOptions option, CFArrayRef propertyKeys) { Stop(__func__); }
CFURLEnumeratorRef CFURLEnumeratorCreateForMountedVolumes(CFAllocatorRef alloc, CFURLEnumeratorOptions option, CFArrayRef propertyKeys) { Stop(__func__); }
CFIndex CFURLEnumeratorGetDescendentLevel(CFURLEnumeratorRef enumerator) { Stop(__func__); }
CFURLEnumeratorResult CFURLEnumeratorGetNextURL(CFURLEnumeratorRef enumerator, CFURLRef *url, CFErrorRef *error) { Stop(__func__); }
Boolean CFURLEnumeratorGetSourceDidChange(CFURLEnumeratorRef enumerator) { Stop(__func__); }
CFTypeID CFURLEnumeratorGetTypeID(void) { Stop(__func__); }
void CFURLEnumeratorSkipDescendents(CFURLEnumeratorRef enumerator) { Stop(__func__); }
CFURLRef CFURLGetBaseURL(CFURLRef anURL) { Stop(__func__); }
CFRange CFURLGetByteRangeForComponent(CFURLRef url, CFURLComponentType component, CFRange *rangeIncludingSeparators) { Stop(__func__); }
CFIndex CFURLGetBytes(CFURLRef url, UInt8 *buffer, CFIndex bufferLength) { Stop(__func__); }
Boolean CFURLGetFSRef(CFURLRef url, struct FSRef *fsRef) { Stop(__func__); }
Boolean CFURLGetFileSystemRepresentation(CFURLRef url, Boolean resolveAgainstBase, UInt8 *buffer, CFIndex maxBufLen) { Stop(__func__); }
SInt32 CFURLGetPortNumber(CFURLRef anURL) { Stop(__func__); }
CFStringRef CFURLGetString(CFURLRef anURL) { Stop(__func__); }
CFTypeID CFURLGetTypeID(void) { Stop(__func__); }
Boolean CFURLHasDirectoryPath(CFURLRef anURL) { Stop(__func__); }
Boolean CFURLIsFileReferenceURL(CFURLRef url) { Stop(__func__); }
Boolean CFURLResourceIsReachable(CFURLRef url, CFErrorRef *error) { Stop(__func__); }
Boolean CFURLSetResourcePropertiesForKeys(CFURLRef url, CFDictionaryRef keyedPropertyValues, CFErrorRef *error) { Stop(__func__); }
Boolean CFURLSetResourcePropertyForKey(CFURLRef url, CFStringRef key, CFTypeRef propertyValue, CFErrorRef *error) { Stop(__func__); }
void CFURLSetTemporaryResourcePropertyForKey(CFURLRef url, CFStringRef key, CFTypeRef propertyValue) { Stop(__func__); }
Boolean CFURLStartAccessingSecurityScopedResource(CFURLRef url) { Stop(__func__); }
void CFURLStopAccessingSecurityScopedResource(CFURLRef url) { Stop(__func__); }
Boolean CFURLWriteBookmarkDataToFile(CFDataRef bookmarkRef, CFURLRef fileURL, CFURLBookmarkFileCreationOptions options, CFErrorRef *errorRef) { Stop(__func__); }
Boolean CFURLWriteDataAndPropertiesToResource(CFURLRef url, CFDataRef dataToWrite, CFDictionaryRef propertiesToWrite, SInt32 *errorCode) { Stop(__func__); }
CFUUIDRef CFUUIDCreate(CFAllocatorRef alloc) { Stop(__func__); }
CFUUIDRef CFUUIDCreateFromString(CFAllocatorRef alloc, CFStringRef uuidStr) { Stop(__func__); }
CFUUIDRef CFUUIDCreateFromUUIDBytes(CFAllocatorRef alloc, CFUUIDBytes bytes) { Stop(__func__); }
CFStringRef CFUUIDCreateString(CFAllocatorRef alloc, CFUUIDRef uuid) { Stop(__func__); }
CFUUIDRef CFUUIDCreateWithBytes(CFAllocatorRef alloc, UInt8 byte0, UInt8 byte1, UInt8 byte2, UInt8 byte3, UInt8 byte4, UInt8 byte5, UInt8 byte6, UInt8 byte7, UInt8 byte8, UInt8 byte9, UInt8 byte10, UInt8 byte11, UInt8 byte12, UInt8 byte13, UInt8 byte14, UInt8 byte15) { Stop(__func__); }
CFUUIDRef CFUUIDGetConstantUUIDWithBytes(CFAllocatorRef alloc, UInt8 byte0, UInt8 byte1, UInt8 byte2, UInt8 byte3, UInt8 byte4, UInt8 byte5, UInt8 byte6, UInt8 byte7, UInt8 byte8, UInt8 byte9, UInt8 byte10, UInt8 byte11, UInt8 byte12, UInt8 byte13, UInt8 byte14, UInt8 byte15) { Stop(__func__); }
CFTypeID CFUUIDGetTypeID(void) { Stop(__func__); }
CFUUIDBytes CFUUIDGetUUIDBytes(CFUUIDRef uuid) { Stop(__func__); }
SInt32 CFUserNotificationCancel(CFUserNotificationRef userNotification) { Stop(__func__); }
CFUserNotificationRef CFUserNotificationCreate(CFAllocatorRef allocator, CFTimeInterval timeout, CFOptionFlags flags, SInt32 *error, CFDictionaryRef dictionary) { Stop(__func__); }
CFRunLoopSourceRef CFUserNotificationCreateRunLoopSource(CFAllocatorRef allocator, CFUserNotificationRef userNotification, CFUserNotificationCallBack callout, CFIndex order) { Stop(__func__); }
SInt32 CFUserNotificationDisplayAlert(CFTimeInterval timeout, CFOptionFlags flags, CFURLRef iconURL, CFURLRef soundURL, CFURLRef localizationURL, CFStringRef alertHeader, CFStringRef alertMessage, CFStringRef defaultButtonTitle, CFStringRef alternateButtonTitle, CFStringRef otherButtonTitle, CFOptionFlags *responseFlags) { Stop(__func__); }
SInt32 CFUserNotificationDisplayNotice(CFTimeInterval timeout, CFOptionFlags flags, CFURLRef iconURL, CFURLRef soundURL, CFURLRef localizationURL, CFStringRef alertHeader, CFStringRef alertMessage, CFStringRef defaultButtonTitle) { Stop(__func__); }
CFDictionaryRef CFUserNotificationGetResponseDictionary(CFUserNotificationRef userNotification) { Stop(__func__); }
CFStringRef CFUserNotificationGetResponseValue(CFUserNotificationRef userNotification, CFStringRef key, CFIndex idx) { Stop(__func__); }
CFTypeID CFUserNotificationGetTypeID(void) { Stop(__func__); }
SInt32 CFUserNotificationReceiveResponse(CFUserNotificationRef userNotification, CFTimeInterval timeout, CFOptionFlags *responseFlags) { Stop(__func__); }
SInt32 CFUserNotificationUpdate(CFUserNotificationRef userNotification, CFTimeInterval timeout, CFOptionFlags flags, CFDictionaryRef dictionary) { Stop(__func__); }
Boolean CFWriteStreamCanAcceptBytes(CFWriteStreamRef _Null_unspecified stream) { Stop(__func__); }
void CFWriteStreamClose(CFWriteStreamRef _Null_unspecified stream) { Stop(__func__); }
dispatch_queue_t _Null_unspecified CFWriteStreamCopyDispatchQueue(CFWriteStreamRef _Null_unspecified stream) { Stop(__func__); }
CFErrorRef _Null_unspecified CFWriteStreamCopyError(CFWriteStreamRef _Null_unspecified stream) { Stop(__func__); }
CFTypeRef _Null_unspecified CFWriteStreamCopyProperty(CFWriteStreamRef _Null_unspecified stream, CFStreamPropertyKey _Null_unspecified propertyName) { Stop(__func__); }
CFWriteStreamRef _Null_unspecified CFWriteStreamCreateWithAllocatedBuffers(CFAllocatorRef _Null_unspecified alloc, CFAllocatorRef _Null_unspecified bufferAllocator) { Stop(__func__); }
CFWriteStreamRef _Null_unspecified CFWriteStreamCreateWithBuffer(CFAllocatorRef _Null_unspecified alloc, UInt8 * _Null_unspecified buffer, CFIndex bufferCapacity) { Stop(__func__); }
CFWriteStreamRef _Null_unspecified CFWriteStreamCreateWithFile(CFAllocatorRef _Null_unspecified alloc, CFURLRef _Null_unspecified fileURL) { Stop(__func__); }
CFStreamError CFWriteStreamGetError(CFWriteStreamRef _Null_unspecified stream) { Stop(__func__); }
CFStreamStatus CFWriteStreamGetStatus(CFWriteStreamRef _Null_unspecified stream) { Stop(__func__); }
CFTypeID CFWriteStreamGetTypeID(void) { Stop(__func__); }
Boolean CFWriteStreamOpen(CFWriteStreamRef _Null_unspecified stream) { Stop(__func__); }
void CFWriteStreamScheduleWithRunLoop(CFWriteStreamRef _Null_unspecified stream, CFRunLoopRef _Null_unspecified runLoop, CFRunLoopMode _Null_unspecified runLoopMode) { Stop(__func__); }
Boolean CFWriteStreamSetClient(CFWriteStreamRef _Null_unspecified stream, CFOptionFlags streamEvents, CFWriteStreamClientCallBack _Null_unspecified clientCB, CFStreamClientContext * _Null_unspecified clientContext) { Stop(__func__); }
void CFWriteStreamSetDispatchQueue(CFWriteStreamRef _Null_unspecified stream, dispatch_queue_t _Null_unspecified q) { Stop(__func__); }
Boolean CFWriteStreamSetProperty(CFWriteStreamRef _Null_unspecified stream, CFStreamPropertyKey _Null_unspecified propertyName, CFTypeRef _Null_unspecified propertyValue) { Stop(__func__); }
void CFWriteStreamUnscheduleFromRunLoop(CFWriteStreamRef _Null_unspecified stream, CFRunLoopRef _Null_unspecified runLoop, CFRunLoopMode _Null_unspecified runLoopMode) { Stop(__func__); }
CFIndex CFWriteStreamWrite(CFWriteStreamRef _Null_unspecified stream, const UInt8 * _Null_unspecified buffer, CFIndex bufferLength) { Stop(__func__); }
CFStringRef CFXMLCreateStringByEscapingEntities(CFAllocatorRef allocator, CFStringRef string, CFDictionaryRef entitiesDictionary) { Stop(__func__); }
CFStringRef CFXMLCreateStringByUnescapingEntities(CFAllocatorRef allocator, CFStringRef string, CFDictionaryRef entitiesDictionary) { Stop(__func__); }
CFXMLNodeRef CFXMLNodeCreate(CFAllocatorRef alloc, CFXMLNodeTypeCode xmlType, CFStringRef dataString, const void *additionalInfoPtr, CFIndex version) { Stop(__func__); }
CFXMLNodeRef CFXMLNodeCreateCopy(CFAllocatorRef alloc, CFXMLNodeRef origNode) { Stop(__func__); }
const void *CFXMLNodeGetInfoPtr(CFXMLNodeRef node) { Stop(__func__); }
CFStringRef CFXMLNodeGetString(CFXMLNodeRef node) { Stop(__func__); }
CFXMLNodeTypeCode CFXMLNodeGetTypeCode(CFXMLNodeRef node) { Stop(__func__); }
CFTypeID CFXMLNodeGetTypeID(void) { Stop(__func__); }
CFIndex CFXMLNodeGetVersion(CFXMLNodeRef node) { Stop(__func__); }
void CFXMLParserAbort(CFXMLParserRef parser, CFXMLParserStatusCode errorCode, CFStringRef errorDescription) { Stop(__func__); }
CFStringRef CFXMLParserCopyErrorDescription(CFXMLParserRef parser) { Stop(__func__); }
CFXMLParserRef CFXMLParserCreate(CFAllocatorRef allocator, CFDataRef xmlData, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes, CFXMLParserCallBacks *callBacks, CFXMLParserContext *context) { Stop(__func__); }
CFXMLParserRef CFXMLParserCreateWithDataFromURL(CFAllocatorRef allocator, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes, CFXMLParserCallBacks *callBacks, CFXMLParserContext *context) { Stop(__func__); }
void CFXMLParserGetCallBacks(CFXMLParserRef parser, CFXMLParserCallBacks *callBacks) { Stop(__func__); }
void CFXMLParserGetContext(CFXMLParserRef parser, CFXMLParserContext *context) { Stop(__func__); }
void *CFXMLParserGetDocument(CFXMLParserRef parser) { Stop(__func__); }
CFIndex CFXMLParserGetLineNumber(CFXMLParserRef parser) { Stop(__func__); }
CFIndex CFXMLParserGetLocation(CFXMLParserRef parser) { Stop(__func__); }
CFURLRef CFXMLParserGetSourceURL(CFXMLParserRef parser) { Stop(__func__); }
CFXMLParserStatusCode CFXMLParserGetStatusCode(CFXMLParserRef parser) { Stop(__func__); }
CFTypeID CFXMLParserGetTypeID(void) { Stop(__func__); }
Boolean CFXMLParserParse(CFXMLParserRef parser) { Stop(__func__); }
CFXMLTreeRef CFXMLTreeCreateFromData(CFAllocatorRef allocator, CFDataRef xmlData, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes) { Stop(__func__); }
CFXMLTreeRef CFXMLTreeCreateFromDataWithError(CFAllocatorRef allocator, CFDataRef xmlData, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes, CFDictionaryRef *errorDict) { Stop(__func__); }
CFXMLTreeRef CFXMLTreeCreateWithDataFromURL(CFAllocatorRef allocator, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes) { Stop(__func__); }
CFXMLTreeRef CFXMLTreeCreateWithNode(CFAllocatorRef allocator, CFXMLNodeRef node) { Stop(__func__); }
CFDataRef CFXMLTreeCreateXMLData(CFAllocatorRef allocator, CFXMLTreeRef xmlTree) { Stop(__func__); }
CFXMLNodeRef CFXMLTreeGetNode(CFXMLTreeRef xmlTree) { Stop(__func__); }
CFRange __CFRangeMake(CFIndex loc, CFIndex len) { Stop(__func__); }
CFStringRef __CFStringMakeConstantString(const char *cStr) { Stop(__func__); }
