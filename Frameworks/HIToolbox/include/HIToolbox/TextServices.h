/// The Text Services Manager: documents, input methods and text service components.
#ifndef __TEXTSERVICES__
#define __TEXTSERVICES__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/AEInteraction.h>
#include <HIToolbox/CarbonEvents.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Constants.
enum {
    /// Text service.
    kTextService = 'tsvc'
};

/// TSM values.
enum {
    /// TSM: version.
    kTSMVersion = 0x0150,
    /// TSM: 15 version.
    kTSM15Version = kTSMVersion,
    /// TSM: 20 version.
    kTSM20Version = 0x0200,
    /// TSM: 22 version.
    kTSM22Version = 0x0220,
    /// TSM: 23 version.
    kTSM23Version = 0x0230,
    /// TSM: 24 version.
    kTSM24Version = 0x0240
};

/// The interface type list type.
typedef OSType InterfaceTypeList[1];

/// The TSM document interface type type.
typedef OSType TSMDocumentInterfaceType;

/// Constants.
enum {
    /// Text service document interface type.
    kTextServiceDocumentInterfaceType = kTextService,
    /// TSMTE document interface type.
    kTSMTEDocumentInterfaceType = 'tmTE',
    /// Unicode document interface type.
    kUnicodeDocumentInterfaceType = 'udoc',
    /// Unicode document.
    kUnicodeDocument = kUnicodeDocumentInterfaceType
};

/// The text service class type.
typedef OSType TextServiceClass;

/// Constants.
enum {
    /// Keyboard input method class.
    kKeyboardInputMethodClass = 'inpm',
    /// Ink input method class.
    kInkInputMethodClass = 'ink ',
    /// Character palette input method class.
    kCharacterPaletteInputMethodClass = 'cplt',
    /// Speech input method class.
    kSpeechInputMethodClass = 'voic',
    /// OCR input method class.
    kOCRInputMethodClass = 'ocr '
};

/// The opaque struct behind a TSM document ID reference.
struct OpaqueTSMDocumentID;

/// An opaque reference to a TSM document ID.
typedef struct OpaqueTSMDocumentID *TSMDocumentID;

/// The TSM document property tag type.
typedef OSType TSMDocumentPropertyTag;

/// TSM document values.
enum {
    /// TSM document: text service property tag.
    kTSMDocumentTextServicePropertyTag = kTextServiceDocumentInterfaceType,
    /// TSM document: unicode property tag.
    kTSMDocumentUnicodePropertyTag = kUnicodeDocumentInterfaceType,
    /// TSM document: TSMTE property tag.
    kTSMDocumentTSMTEPropertyTag = kTSMTEDocumentInterfaceType,
    /// TSM document: support glyph info property tag.
    kTSMDocumentSupportGlyphInfoPropertyTag = 'dpgi',
    /// TSM document: use floating window property tag.
    kTSMDocumentUseFloatingWindowPropertyTag = 'uswm',
    /// TSM document: unicode input window property tag.
    kTSMDocumentUnicodeInputWindowPropertyTag = 'dpub',
    /// TSM document: support document access property tag.
    kTSMDocumentSupportDocumentAccessPropertyTag = 'dapy',
    /// TSM document: property support glyph info.
    kTSMDocumentPropertySupportGlyphInfo = kTSMDocumentSupportGlyphInfoPropertyTag,
    /// TSM document: property unicode input window.
    kTSMDocumentPropertyUnicodeInputWindow = kTSMDocumentUnicodeInputWindowPropertyTag,
    /// TSM document: refcon property tag.
    kTSMDocumentRefconPropertyTag = 'refc',
    /// TSM document: input mode property tag.
    kTSMDocumentInputModePropertyTag = 'imim',
    /// TSM document: window level property tag.
    kTSMDocumentWindowLevelPropertyTag = 'twlp',
    /// TSM document: input source override property tag.
    kTSMDocumentInputSourceOverridePropertyTag = 'inis',
    /// TSM document: enabled input sources property tag.
    kTSMDocumentEnabledInputSourcesPropertyTag = 'enis'
};

/// Sets document property (TSM).
extern OSStatus TSMSetDocumentProperty(TSMDocumentID docID, TSMDocumentPropertyTag propertyTag, UInt32 propertySize, void *propertyData) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Gets document property (TSM).
extern OSStatus TSMGetDocumentProperty(TSMDocumentID docID, TSMDocumentPropertyTag propertyTag, UInt32 bufferSize, UInt32 *actualSize, void *propertyBuffer) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Removes document property (TSM).
extern OSStatus TSMRemoveDocumentProperty(TSMDocumentID docID, TSMDocumentPropertyTag propertyTag) AVAILABLE_MAC_OS_X_VERSION_10_2_AND_LATER;

/// Constants.
enum {
    /// Unknown language.
    kUnknownLanguage = 0xFFFF,
    /// Unknown script.
    kUnknownScript = 0xFFFF,
    /// Neutral script.
    kNeutralScript = 0xFFFF
};

/// B values.
enum {
    /// B: take active event.
    bTakeActiveEvent = 15,
    /// B: handle AE recording.
    bHandleAERecording = 16,
    /// B: script mask.
    bScriptMask = 0x00007F00,
    /// B: language mask.
    bLanguageMask = 0x000000FF,
    /// B: script language mask.
    bScriptLanguageMask = bScriptMask + bLanguageMask
};

/// Constants.
enum {
    /// CM get script lang support.
    kCMGetScriptLangSupport = 0x0001,
    /// CM initiate text service.
    kCMInitiateTextService = 0x0002,
    /// CM terminate text service.
    kCMTerminateTextService = 0x0003,
    /// CM activate text service.
    kCMActivateTextService = 0x0004,
    /// CM deactivate text service.
    kCMDeactivateTextService = 0x0005,
    /// CM text service event.
    kCMTextServiceEvent = 0x0006,
    /// CM text service event ref.
    kCMTextServiceEventRef = kCMTextServiceEvent,
    /// CM get text service menu.
    kCMGetTextServiceMenu = 0x0007,
    /// CM text service menu select.
    kCMTextServiceMenuSelect = 0x0008,
    /// CM fix text service.
    kCMFixTextService = 0x0009,
    /// CM set text service cursor.
    kCMSetTextServiceCursor = 0x000A,
    /// CM hide palette windows.
    kCMHidePaletteWindows = 0x000B,
    /// CM get text service property.
    kCMGetTextServiceProperty = 0x000C,
    /// CM set text service property.
    kCMSetTextServiceProperty = 0x000D,
    /// CMUC text service event.
    kCMUCTextServiceEvent = 0x000E,
    /// CM copy text service input mode list.
    kCMCopyTextServiceInputModeList = 0x000F,
    /// CM input mode palette item hit.
    kCMInputModePaletteItemHit = 0x0010,
    /// CM get input mode palette menu.
    kCMGetInputModePaletteMenu = 0x0011
};

/// M get script code.
#define mGetScriptCode(cdRec) ((ScriptCode) ((cdRec.componentFlags & bScriptMask) >> 8))

/// M get language code.
#define mGetLanguageCode(cdRec) ((LangCode) cdRec.componentFlags & bLanguageMask)

/// The layout of a text service info.
struct TextServiceInfo {
    /// F component.
    Component fComponent;
    /// F item name.
    Str255 fItemName;
};

/// The text service info record.
typedef struct TextServiceInfo TextServiceInfo;

/// A pointer to a text service info.
typedef TextServiceInfo *TextServiceInfoPtr;

/// The layout of a text service list.
struct TextServiceList {
    /// F text service count.
    short fTextServiceCount;
    /// F services.
    TextServiceInfo fServices[1];
};

/// The text service list record.
typedef struct TextServiceList TextServiceList;

/// A pointer to a text service list.
typedef TextServiceList *TextServiceListPtr;

/// The text service list handle type.
typedef TextServiceListPtr *TextServiceListHandle;

/// The layout of a script language record.
struct ScriptLanguageRecord {
    /// F script.
    ScriptCode fScript;
    /// F language.
    LangCode fLanguage;
};

/// The script language record record.
typedef struct ScriptLanguageRecord ScriptLanguageRecord;

/// The layout of a script language support.
struct ScriptLanguageSupport {
    /// F script language count.
    SInt16 fScriptLanguageCount;
    /// F script language array.
    ScriptLanguageRecord fScriptLanguageArray[1];
};

/// The script language support record.
typedef struct ScriptLanguageSupport ScriptLanguageSupport;

/// A pointer to a script language support.
typedef ScriptLanguageSupport *ScriptLanguageSupportPtr;

/// The script language support handle type.
typedef ScriptLanguageSupportPtr *ScriptLanguageSupportHandle;

/// The layout of a TSM glyph info.
struct TSMGlyphInfo {
    /// Range.
    CFRange range;
    /// Font ref.
    ATSFontRef fontRef;
    /// Collection.
    UInt16 collection;
    /// Glyph ID.
    UInt16 glyphID;
};

/// The TSM glyph info record.
typedef struct TSMGlyphInfo TSMGlyphInfo;

/// The layout of a TSM glyph info array.
struct TSMGlyphInfoArray {
    /// Num glyph info.
    ItemCount numGlyphInfo;
    /// Glyph info.
    TSMGlyphInfo glyphInfo[1];
};

/// The TSM glyph info array record.
typedef struct TSMGlyphInfoArray TSMGlyphInfoArray;

/// The text service property tag type.
typedef OSType TextServicePropertyTag;

/// Constants.
enum {
    /// Text service ja typing method property tag.
    kTextServiceJaTypingMethodPropertyTag = 'jtyp',
    /// Text service input mode property tag.
    kTextServiceInputModePropertyTag = kTSMDocumentInputModePropertyTag,
    /// IM ja typing method property.
    kIMJaTypingMethodProperty = kTextServiceJaTypingMethodPropertyTag,
    /// IM ja typing method roman.
    kIMJaTypingMethodRoman = 'roma',
    /// IM ja typing method kana.
    kIMJaTypingMethodKana = 'kana'
};

/// The text service property value type.
typedef void *TextServicePropertyValue;

/// Text service input mode roman.
#define kTextServiceInputModeRoman CFSTR ("com.apple.inputmethod.Roman")

/// Text service input mode password.
#define kTextServiceInputModePassword CFSTR ("com.apple.inputmethod.Password")

/// Text service input mode japanese hiragana.
#define kTextServiceInputModeJapaneseHiragana CFSTR ("com.apple.inputmethod.Japanese.Hiragana")

/// Text service input mode japanese katakana.
#define kTextServiceInputModeJapaneseKatakana CFSTR ("com.apple.inputmethod.Japanese.Katakana")

/// Text service input mode japanese full width roman.
#define kTextServiceInputModeJapaneseFullWidthRoman CFSTR ("com.apple.inputmethod.Japanese.FullWidthRoman")

/// Text service input mode japanese half width kana.
#define kTextServiceInputModeJapaneseHalfWidthKana CFSTR ("com.apple.inputmethod.Japanese.HalfWidthKana")

/// Text service input mode japanese place name.
#define kTextServiceInputModeJapanesePlaceName CFSTR ("com.apple.inputmethod.Japanese.PlaceName")

/// Text service input mode japanese first name.
#define kTextServiceInputModeJapaneseFirstName CFSTR ("com.apple.inputmethod.Japanese.FirstName")

/// Text service input mode japanese last name.
#define kTextServiceInputModeJapaneseLastName CFSTR ("com.apple.inputmethod.Japanese.LastName")

/// Text service input mode bopomofo.
#define kTextServiceInputModeBopomofo CFSTR ("com.apple.inputmethod.TradChinese.Bopomofo")

/// Text service input mode trad chinese place name.
#define kTextServiceInputModeTradChinesePlaceName CFSTR ("com.apple.inputmethod.TradChinese.PlaceName")

/// Text service input mode hangul.
#define kTextServiceInputModeHangul CFSTR ("com.apple.inputmethod.Korean.Hangul")

/// Text service input mode japanese.
#define kTextServiceInputModeJapanese CFSTR ("com.apple.inputmethod.Japanese")

/// Text service input mode trad chinese.
#define kTextServiceInputModeTradChinese CFSTR ("com.apple.inputmethod.TradChinese")

/// Text service input mode simp chinese.
#define kTextServiceInputModeSimpChinese CFSTR ("com.apple.inputmethod.SimpChinese")

/// Text service input mode korean.
#define kTextServiceInputModeKorean CFSTR ("com.apple.inputmethod.Korean")

/// Component bundle input mode dict key.
#define kComponentBundleInputModeDictKey CFSTR ("ComponentInputModeDict")

/// TS input method icon file key.
#define kTSInputMethodIconFileKey CFSTR ("tsInputMethodIconFileKey")

/// TS input method alternate icon file key.
#define kTSInputMethodAlternateIconFileKey CFSTR ("tsInputMethodAlternateIconFileKey")

/// TS input mode list key.
#define kTSInputModeListKey CFSTR ("tsInputModeListKey")

/// TS input mode menu icon file key.
#define kTSInputModeMenuIconFileKey CFSTR ("tsInputModeMenuIconFileKey")

/// TS input mode alternate menu icon file key.
#define kTSInputModeAlternateMenuIconFileKey CFSTR ("tsInputModeAlternateMenuIconFileKey")

/// TS input mode palette icon file key.
#define kTSInputModePaletteIconFileKey CFSTR ("tsInputModePaletteIconFileKey")

/// TS input mode default state key.
#define kTSInputModeDefaultStateKey CFSTR ("tsInputModeDefaultStateKey")

/// TS input mode script key.
#define kTSInputModeScriptKey CFSTR ("tsInputModeScriptKey")

/// TS input mode primary in script key.
#define kTSInputModePrimaryInScriptKey CFSTR ("tsInputModePrimaryInScriptKey")

/// TS input mode is visible key.
#define kTSInputModeIsVisibleKey CFSTR ("tsInputModeIsVisibleKey")

/// TS input mode key equivalent modifiers key.
#define kTSInputModeKeyEquivalentModifiersKey CFSTR ("tsInputModeKeyEquivalentModifiersKey")

/// TS input mode key equivalent key.
#define kTSInputModeKeyEquivalentKey CFSTR ("tsInputModeKeyEquivalentKey")

/// TS input mode JIS keyboard shortcut key.
#define kTSInputModeJISKeyboardShortcutKey CFSTR ("tsInputModeJISKeyboardShortcutKey")

/// TS visible input mode ordered array key.
#define kTSVisibleInputModeOrderedArrayKey CFSTR ("tsVisibleInputModeOrderedArrayKey")

/// Component bundle invisible in system UI key.
#define kComponentBundleInvisibleInSystemUIKey CFSTR ("ComponentInvisibleInSystemUI")

/// Gets active document (TSM).
extern TSMDocumentID TSMGetActiveDocument(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// TS input mode palette item type key.
#define kTSInputModePaletteItemTypeKey CFSTR ("tsInputModePaletteItemTypeKey")

/// TS input mode palette item icon key.
#define kTSInputModePaletteItemIconKey CFSTR ("tsInputModePaletteItemIconKey")

/// TS input mode palette item alt icon key.
#define kTSInputModePaletteItemAltIconKey CFSTR ("tsInputModePaletteItemAltIconKey")

/// TS input mode palette item state key.
#define kTSInputModePaletteItemStateKey CFSTR ("tsInputModePaletteItemStateKey")

/// TS input mode palette item enabled key.
#define kTSInputModePaletteItemEnabledKey CFSTR ("tsInputModePaletteItemEnabledKey")

/// TS input mode palette item ID key.
#define kTSInputModePaletteItemIDKey CFSTR ("tsInputModePaletteItemIDKey")

/// TS input mode palette item title key.
#define kTSInputModePaletteItemTitleKey CFSTR ("tsInputModePaletteItemTitleKey")

/// TS input mode palette item key equivalent key.
#define kTSInputModePaletteItemKeyEquivalentKey CFSTR ("tsInputModePaletteItemKeyEquivalentKey")

/// TS input mode palette item key equivalent modifiers key.
#define kTSInputModePaletteItemKeyEquivalentModifiersKey CFSTR ("tsInputModePaletteItemKeyEquivalentModifiersKey")

#if !__LP64__

// Text Services Manager documents and text services.

/// Makes a document with the interface types it supports.
extern OSErr NewTSMDocument(SInt16 numOfInterface, InterfaceTypeList supportedInterfaceTypes, TSMDocumentID *idocID, SRefCon refcon);

/// Deletes a document.
extern OSErr DeleteTSMDocument(TSMDocumentID idocID);

/// Makes a document the active one.
extern OSErr ActivateTSMDocument(TSMDocumentID idocID);

/// Makes a document inactive.
extern OSErr DeactivateTSMDocument(TSMDocumentID idocID);

/// Confirms the text being composed in a document.
extern OSErr FixTSMDocument(TSMDocumentID idocID);

/// Sets whether input goes through the floating input window.
extern OSErr UseInputWindow(TSMDocumentID idocID, Boolean useWindow);

/// Tells where a document has inline input.
extern OSStatus TSMSetInlineInputRegion(TSMDocumentID inTSMDocument, WindowRef inWindow, RgnHandle inRegion);

/// Lists the text service components for some interface types.
extern OSErr GetServiceList(SInt16 numOfInterface, const OSType *supportedInterfaceTypes, TextServiceListHandle *serviceInfo, SInt32 *seedValue);

/// Opens a text service component for a document.
extern OSErr OpenTextService(TSMDocumentID idocID, Component aComponent, ComponentInstance *aComponentInstance);

/// Closes a text service component for a document.
extern OSErr CloseTextService(TSMDocumentID idocID, ComponentInstance aComponentInstance);

/// The default input method for a script and language.
extern OSErr GetDefaultInputMethod(Component *ts, ScriptLanguageRecord *slRecordPtr);

/// Sets the default input method for a script and language.
extern OSErr SetDefaultInputMethod(Component ts, ScriptLanguageRecord *slRecordPtr);

/// The default input method of a class.
extern OSStatus GetDefaultInputMethodOfClass(Component *aComp, ScriptLanguageRecord *slRecPtr, TextServiceClass tsClass);

/// Sets the default input method of a class.
extern OSStatus SetDefaultInputMethodOfClass(Component aComp, ScriptLanguageRecord *slRecPtr, TextServiceClass tsClass);

/// The script and language text services work in.
extern OSErr GetTextServiceLanguage(ScriptLanguageRecord *slRecordPtr);

/// Sets the script and language text services work in.
extern OSErr SetTextServiceLanguage(ScriptLanguageRecord *slRecordPtr);

/// Selects a text service.
extern OSStatus SelectTextService(Component aComp);

/// Deselects a text service.
extern OSStatus DeselectTextService(Component aComp);

/// Whether a text service is selected.
extern Boolean IsTextServiceSelected(Component aComp);

/// The enabled input modes of an input method.
extern Boolean TSMCopyInputMethodEnabledInputModes(Component inComponent, CFArrayRef *outInputModeArray);

/// Selects an input mode of an input method.
extern OSStatus TSMSelectInputMode(Component inComponent, CFStringRef inInputMode);

/// Gives the input mode palette its buttons.
extern void TSMInputModePaletteLoadButtons(CFArrayRef paletteButtonsArray);

/// Updates the input mode palette buttons.
extern void TSMInputModePaletteUpdateButtons(CFArrayRef paletteButtonsArray);

/// Tells a text service to start.
extern ComponentResult InitiateTextService(ComponentInstance ts);

/// Tells a text service to stop.
extern ComponentResult TerminateTextService(ComponentInstance ts);

/// Tells a text service its document is active.
extern ComponentResult ActivateTextService(ComponentInstance ts);

/// Tells a text service its document is inactive.
extern ComponentResult DeactivateTextService(ComponentInstance ts);

/// The menu of a text service.
extern ComponentResult GetTextServiceMenu(ComponentInstance ts, MenuRef *serviceMenu);

/// Gives a text service an event.
extern ComponentResult TextServiceEventRef(ComponentInstance ts, EventRef event);

/// Tells a text service to hide its palettes.
extern ComponentResult HidePaletteWindows(ComponentInstance ts);

/// A property of a text service.
extern ComponentResult GetTextServiceProperty(ComponentInstance ts, TextServicePropertyTag inPropertyTag, TextServicePropertyValue *outPropertyValue);

/// Sets a property of a text service.
extern ComponentResult SetTextServiceProperty(ComponentInstance ts, TextServicePropertyTag inPropertyTag, TextServicePropertyValue inPropertyValue);

/// The input modes of a text service.
extern ComponentResult CopyTextServiceInputModeList(ComponentInstance ts, CFDictionaryRef *outInputModes);

/// The scripts and languages a text service works in.
extern ComponentResult GetScriptLanguageSupport(ComponentInstance ts, ScriptLanguageSupportHandle *scriptHdl);

/// Tells a text service to confirm the text being typed.
extern ComponentResult FixTextService(ComponentInstance ts);

/// Tells a text service an item of its input mode palette was chosen.
extern ComponentResult InputModePaletteItemHit(ComponentInstance inInstance, UInt32 inItemID, UInt32 inItemState);

/// The menu items of an item of a text service's input mode palette.
extern ComponentResult GetInputModePaletteMenu(ComponentInstance inInstance, UInt32 inItemID, CFArrayRef *outMenuItemsArray);

/// Sends an input method's text input event to the user's focus. Text no handler takes becomes key events.
extern OSStatus SendTextInputEvent(EventRef inEvent);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __TEXTSERVICES__ */
