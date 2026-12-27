/* The properties of characters in ICU's C interface. See uchar.h in the ICU
 * API reference (https://unicode-org.github.io/icu-docs/apidoc/released/icu4c/uchar_8h.html). */
#ifndef _SYSROOT_UNICODE_UCHAR_H
#define _SYSROOT_UNICODE_UCHAR_H

#include <stdint.h>
#include <sys/cdefs.h>

typedef int32_t UChar32;
typedef int8_t UBool;

/* The code point of a surrogate pair (The Unicode Standard, section 3.9): ten bits of each, above the first plane. */
#define U16_GET_SUPPLEMENTARY(lead, trail) \
    ((UChar32)(((uint32_t)(lead) - 0xD800U) * 0x400U + ((uint32_t)(trail) - 0xDC00U) + 0x10000U))

/* The general category (Unicode Standard Annex #44, section 5.7.1). */
typedef enum UCharCategory {
    U_UNASSIGNED = 0,
    U_GENERAL_OTHER_TYPES = 0,
    U_UPPERCASE_LETTER,
    U_LOWERCASE_LETTER,
    U_TITLECASE_LETTER,
    U_MODIFIER_LETTER,
    U_OTHER_LETTER,
    U_NON_SPACING_MARK,
    U_ENCLOSING_MARK,
    U_COMBINING_SPACING_MARK,
    U_DECIMAL_DIGIT_NUMBER,
    U_LETTER_NUMBER,
    U_OTHER_NUMBER,
    U_SPACE_SEPARATOR,
    U_LINE_SEPARATOR,
    U_PARAGRAPH_SEPARATOR,
    U_CONTROL_CHAR,
    U_FORMAT_CHAR,
    U_PRIVATE_USE_CHAR,
    U_SURROGATE,
    U_DASH_PUNCTUATION,
    U_START_PUNCTUATION,
    U_END_PUNCTUATION,
    U_CONNECTOR_PUNCTUATION,
    U_OTHER_PUNCTUATION,
    U_MATH_SYMBOL,
    U_CURRENCY_SYMBOL,
    U_MODIFIER_SYMBOL,
    U_OTHER_SYMBOL,
    U_INITIAL_PUNCTUATION,
    U_FINAL_PUNCTUATION,
    U_CHAR_CATEGORY_COUNT
} UCharCategory;

/* The bidirectional class (Unicode Standard Annex #9, section 3.2). */
typedef enum UCharDirection {
    U_LEFT_TO_RIGHT,
    U_RIGHT_TO_LEFT,
    U_EUROPEAN_NUMBER,
    U_EUROPEAN_NUMBER_SEPARATOR,
    U_EUROPEAN_NUMBER_TERMINATOR,
    U_ARABIC_NUMBER,
    U_COMMON_NUMBER_SEPARATOR,
    U_BLOCK_SEPARATOR,
    U_SEGMENT_SEPARATOR,
    U_WHITE_SPACE_NEUTRAL,
    U_OTHER_NEUTRAL,
    U_LEFT_TO_RIGHT_EMBEDDING,
    U_LEFT_TO_RIGHT_OVERRIDE,
    U_RIGHT_TO_LEFT_ARABIC,
    U_RIGHT_TO_LEFT_EMBEDDING,
    U_RIGHT_TO_LEFT_OVERRIDE,
    U_POP_DIRECTIONAL_FORMAT,
    U_DIR_NON_SPACING_MARK,
    U_BOUNDARY_NEUTRAL,
    U_FIRST_STRONG_ISOLATE,
    U_LEFT_TO_RIGHT_ISOLATE,
    U_RIGHT_TO_LEFT_ISOLATE,
    U_POP_DIRECTIONAL_ISOLATE,
    U_CHAR_DIRECTION_COUNT
} UCharDirection;

__BEGIN_DECLS

int8_t u_charType(UChar32 character);
UCharDirection u_charDirection(UChar32 character);
uint8_t u_getCombiningClass(UChar32 character);
/* -1 for what is no decimal digit. */
int32_t u_charDigitValue(UChar32 character);

__END_DECLS

#endif
