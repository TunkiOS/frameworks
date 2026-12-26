#include <CarbonCore/CarbonCore.h>
#include <unicode/uchar.h>

__asm__(".linker_option \"-licucore\"");

// The character categories have other numbers here than in ICU.
static const UInt8 categories[] = {
    [U_UNASSIGNED] = 0, [U_UPPERCASE_LETTER] = 14, [U_LOWERCASE_LETTER] = 15, [U_TITLECASE_LETTER] = 16, [U_MODIFIER_LETTER] = 17, [U_OTHER_LETTER] = 18,
    [U_NON_SPACING_MARK] = 5, [U_ENCLOSING_MARK] = 7, [U_COMBINING_SPACING_MARK] = 6, [U_DECIMAL_DIGIT_NUMBER] = 8, [U_LETTER_NUMBER] = 9,
    [U_OTHER_NUMBER] = 10, [U_SPACE_SEPARATOR] = 11, [U_LINE_SEPARATOR] = 12, [U_PARAGRAPH_SEPARATOR] = 13, [U_CONTROL_CHAR] = 1, [U_FORMAT_CHAR] = 2,
    [U_PRIVATE_USE_CHAR] = 4, [U_SURROGATE] = 3, [U_DASH_PUNCTUATION] = 21, [U_START_PUNCTUATION] = 22, [U_END_PUNCTUATION] = 23,
    [U_CONNECTOR_PUNCTUATION] = 20, [U_OTHER_PUNCTUATION] = 26, [U_MATH_SYMBOL] = 28, [U_CURRENCY_SYMBOL] = 29, [U_MODIFIER_SYMBOL] = 30,
    [U_OTHER_SYMBOL] = 31, [U_INITIAL_PUNCTUATION] = 24, [U_FINAL_PUNCTUATION] = 25,
};
static const UInt8 directions[] = {
    [U_LEFT_TO_RIGHT] = 1, [U_RIGHT_TO_LEFT] = 2, [U_EUROPEAN_NUMBER] = 3, [U_EUROPEAN_NUMBER_SEPARATOR] = 4, [U_EUROPEAN_NUMBER_TERMINATOR] = 5,
    [U_ARABIC_NUMBER] = 6, [U_COMMON_NUMBER_SEPARATOR] = 7, [U_BLOCK_SEPARATOR] = 8, [U_SEGMENT_SEPARATOR] = 9, [U_WHITE_SPACE_NEUTRAL] = 10,
    [U_OTHER_NEUTRAL] = 11, [U_LEFT_TO_RIGHT_EMBEDDING] = 13, [U_LEFT_TO_RIGHT_OVERRIDE] = 15, [U_RIGHT_TO_LEFT_ARABIC] = 12,
    [U_RIGHT_TO_LEFT_EMBEDDING] = 14, [U_RIGHT_TO_LEFT_OVERRIDE] = 16, [U_POP_DIRECTIONAL_FORMAT] = 17, [U_DIR_NON_SPACING_MARK] = 18,
    [U_BOUNDARY_NEUTRAL] = 19, [U_FIRST_STRONG_ISOLATE] = 22, [U_LEFT_TO_RIGHT_ISOLATE] = 20, [U_RIGHT_TO_LEFT_ISOLATE] = 21,
    [U_POP_DIRECTIONAL_ISOLATE] = 23,
};

/// Looks up a property of the first character of a text.
OSStatus UCGetCharProperty(const UniChar *text, UniCharCount length, UCCharPropertyType property, UCCharPropertyValue *value) {
    if (!text || !length || !value) return paramErr;
    UChar32 character = text[0];
    if (length > 1 && (text[0] & 0xFC00) == 0xD800 && (text[1] & 0xFC00) == 0xDC00) character = U16_GET_SUPPLEMENTARY(text[0], text[1]);
    *value = 0;
    switch (property) {
        case kUCCharPropTypeGenlCategory: {
            int category = u_charType(character);
            *value = category < (int)sizeof(categories) ? categories[category] : 0;
            return noErr;
        }
        case kUCCharPropTypeCombiningClass: *value = u_getCombiningClass(character); return noErr;
        case kUCCharPropTypeBidiCategory: {
            int direction = u_charDirection(character);
            *value = direction < (int)sizeof(directions) ? directions[direction] : 0;
            return noErr;
        }
        case kUCCharPropTypeDecimalDigitValue: {
            int32_t digit = u_charDigitValue(character);
            if (digit < 0) return paramErr;
            *value = digit;
            return noErr;
        }
        // QUIRK: a property there is none of gets resNotFound. Observed on macOS 27.0, pinned by TestCharacters in Tests/main.m.
        default: return resNotFound;
    }
}
