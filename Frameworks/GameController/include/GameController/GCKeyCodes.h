#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

/// The number of a key, by where it is and not by what is printed on it.
typedef CFIndex GCKeyCode __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

#ifdef __cplusplus
extern "C" {
#endif

/// The key A of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyA API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key B of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyB API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key C of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyC API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key D of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyD API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key E of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyE API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key F of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyF API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key G of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyG API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key H of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyH API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key I of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyI API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key J of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyJ API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key K of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyK API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key L of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyL API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key M of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyM API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key N of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyN API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key O of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyO API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key P of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyP API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key Q of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyQ API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key R of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyR API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key S of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyS API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key T of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyT API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key U of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyU API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key V of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyV API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key W of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyW API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key X of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyX API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key Y of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyY API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key Z of a US keyboard.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeyZ API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number one above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeOne API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number two above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeTwo API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number three above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeThree API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number four above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeFour API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number five above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeFive API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number six above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeSix API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number seven above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeSeven API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number eight above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeEight API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number nine above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeNine API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key of the number zero above the letters.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeZero API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The return key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeReturnOrEnter API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The escape key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeEscape API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key that deletes backward.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeDeleteOrBackspace API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The tab key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeTab API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The spacebar key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeSpacebar API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The hyphen key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeHyphen API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The equal sign key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeEqualSign API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The open bracket key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeOpenBracket API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The close bracket key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeCloseBracket API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The backslash key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeBackslash API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key next to return on keyboards that aren't from the US.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeNonUSPound API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The semicolon key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeSemicolon API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The quote key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeQuote API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The grave accent and tilde key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeGraveAccentAndTilde API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The comma key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeComma API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The period key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodePeriod API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The slash key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeSlash API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The caps lock key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeCapsLock API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F1.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF1 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F2.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF2 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F3.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF3 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F4.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF4 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F5.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF5 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F6.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF6 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F7.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF7 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F8.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF8 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F9.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF9 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F10.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF10 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F11.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF11 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F12.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF12 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The function key F13.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF13 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The function key F14.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF14 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The function key F15.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF15 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The function key F16.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF16 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The function key F17.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF17 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The function key F18.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF18 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The function key F19.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF19 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The function key F20.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeF20 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The print screen key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodePrintScreen API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The scroll lock key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeScrollLock API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The pause key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodePause API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The insert key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInsert API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The home key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeHome API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The page up key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodePageUp API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key that deletes forward.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeDeleteForward API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The end key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeEnd API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The page down key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodePageDown API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The arrow key that points right.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeRightArrow API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The arrow key that points left.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLeftArrow API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The arrow key that points down.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeDownArrow API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The arrow key that points up.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeUpArrow API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key that locks the number pad, or clears.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypadNumLock API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The slash key of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypadSlash API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The asterisk key of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypadAsterisk API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The hyphen key of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypadHyphen API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The plus key of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypadPlus API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The enter key of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypadEnter API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 1 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad1 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 2 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad2 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 3 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad3 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 4 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad4 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 5 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad5 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 6 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad6 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 7 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad7 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 8 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad8 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 9 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad9 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The 0 of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypad0 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The period key of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypadPeriod API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The equal sign key of the number pad.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeKeypadEqualSign API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key next to the left shift on keyboards that aren't from the US.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeNonUSBackslash API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The key that opens a menu.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeApplication API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The power key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodePower API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 1 of those that only some countries have.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInternational1 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 2 of those that only some countries have.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInternational2 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 3 of those that only some countries have.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInternational3 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 4 of those that only some countries have.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInternational4 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 5 of those that only some countries have.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInternational5 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 6 of those that only some countries have.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInternational6 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 7 of those that only some countries have.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInternational7 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 8 of those that only some countries have.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInternational8 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 9 of those that only some countries have.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeInternational9 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 1 of those that change between ways of writing.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLANG1 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 2 of those that change between ways of writing.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLANG2 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 3 of those that change between ways of writing.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLANG3 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 4 of those that change between ways of writing.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLANG4 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 5 of those that change between ways of writing.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLANG5 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 6 of those that change between ways of writing.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLANG6 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 7 of those that change between ways of writing.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLANG7 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 8 of those that change between ways of writing.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLANG8 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Key 9 of those that change between ways of writing.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLANG9 API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The left control key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLeftControl API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The left shift key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLeftShift API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The left option key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLeftAlt API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The left command key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeLeftGUI API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The right control key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeRightControl API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The right shift key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeRightShift API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The right option key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeRightAlt API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The right command key.
__attribute__((visibility("default"))) extern const GCKeyCode GCKeyCodeRightGUI API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

#ifdef __cplusplus
}
#endif
