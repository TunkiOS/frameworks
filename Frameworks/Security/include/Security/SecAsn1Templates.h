#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecAsn1Types.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const SecAsn1Template kSecAsn1AnyTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1BitStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1BMPStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1BooleanTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1EnumeratedTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1GeneralizedTimeTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1IA5StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1IntegerTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1UnsignedIntegerTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1NullTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1ObjectIDTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1OctetStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PrintableStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1T61StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1UniversalStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1UTCTimeTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1UTF8StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1VisibleStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1TeletexStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToAnyTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToBitStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToBMPStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToBooleanTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToEnumeratedTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToGeneralizedTimeTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToIA5StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToIntegerTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToNullTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToObjectIDTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToOctetStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToPrintableStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToT61StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToUniversalStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToUTCTimeTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToUTF8StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToVisibleStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1PointerToTeletexStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfAnyTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfBitStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfBMPStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfBooleanTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfEnumeratedTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfGeneralizedTimeTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfIA5StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfIntegerTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfNullTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfObjectIDTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfOctetStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfPrintableStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfT61StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfUniversalStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfUTCTimeTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfUTF8StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfVisibleStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SequenceOfTeletexStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfAnyTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfBitStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfBMPStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfBooleanTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfEnumeratedTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfGeneralizedTimeTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfIA5StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfIntegerTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfNullTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfObjectIDTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfOctetStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfPrintableStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfT61StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfUniversalStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfUTCTimeTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfUTF8StringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfVisibleStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SetOfTeletexStringTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const SecAsn1Template kSecAsn1SkipTemplate[] API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
#endif
