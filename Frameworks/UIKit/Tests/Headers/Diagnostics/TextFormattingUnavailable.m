// The formatting panel's Objective-C names on Mac Catalyst and on iOS. The SDK makes each of them unavailable
// on Mac Catalyst by itself: the classes, the delegate, the typed names (component keys, alignments, lists,
// highlights, kinds of change) and every constant of those. Swift cannot tell them apart, since it reports
// the unavailable class their names are nested in, so they are checked here one by one. On iOS all of them
// are offered. Type-checked with clang's -verify against the SDK's UIKit and this repository's.
// ios-no-diagnostics
#import <UIKit/UIKit.h>

void TextFormattingClasses(void) {
    (void)[UITextFormattingViewController class]; // catalyst-error {{'UITextFormattingViewController' is unavailable: not available on macCatalyst}}
    (void)[UITextFormattingViewControllerComponent class]; // catalyst-error {{'UITextFormattingViewControllerComponent' is unavailable: not available on macCatalyst}}
    (void)[UITextFormattingViewControllerComponentGroup class]; // catalyst-error {{'UITextFormattingViewControllerComponentGroup' is unavailable: not available on macCatalyst}}
    (void)[UITextFormattingViewControllerConfiguration class]; // catalyst-error {{'UITextFormattingViewControllerConfiguration' is unavailable: not available on macCatalyst}}
    (void)[UITextFormattingViewControllerFormattingStyle class]; // catalyst-error {{'UITextFormattingViewControllerFormattingStyle' is unavailable: not available on macCatalyst}}
    (void)[UITextFormattingViewControllerFormattingDescriptor class]; // catalyst-error {{'UITextFormattingViewControllerFormattingDescriptor' is unavailable: not available on macCatalyst}}
    (void)[UITextFormattingViewControllerChangeValue class]; // catalyst-error {{'UITextFormattingViewControllerChangeValue' is unavailable: not available on macCatalyst}}
    (void)sizeof(id<UITextFormattingViewControllerDelegate>); // catalyst-error {{'UITextFormattingViewControllerDelegate' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerComponentSizeLarge; // catalyst-error {{'UITextFormattingViewControllerComponentSizeLarge' is unavailable: not available on macCatalyst}}
}

void TextFormattingTypedNames(void) {
    (void)sizeof(UITextFormattingViewControllerComponentKey); // catalyst-error {{'UITextFormattingViewControllerComponentKey' is unavailable: not available on macCatalyst}}
    (void)sizeof(UITextFormattingViewControllerTextAlignment); // catalyst-error {{'UITextFormattingViewControllerTextAlignment' is unavailable: not available on macCatalyst}}
    (void)sizeof(UITextFormattingViewControllerTextList); // catalyst-error {{'UITextFormattingViewControllerTextList' is unavailable: not available on macCatalyst}}
    (void)sizeof(UITextFormattingViewControllerHighlight); // catalyst-error {{'UITextFormattingViewControllerHighlight' is unavailable: not available on macCatalyst}}
    (void)sizeof(UITextFormattingViewControllerChangeType); // catalyst-error {{'UITextFormattingViewControllerChangeType' is unavailable: not available on macCatalyst}}
}

void TextFormattingConstants(void) {
    (void)UITextFormattingViewControllerFormattingStylesComponentKey; // catalyst-error {{'UITextFormattingViewControllerFormattingStylesComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerFontAttributesComponentKey; // catalyst-error {{'UITextFormattingViewControllerFontAttributesComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerFontPickerComponentKey; // catalyst-error {{'UITextFormattingViewControllerFontPickerComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerFontSizeComponentKey; // catalyst-error {{'UITextFormattingViewControllerFontSizeComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerFontPointSizeComponentKey; // catalyst-error {{'UITextFormattingViewControllerFontPointSizeComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextAlignmentComponentKey; // catalyst-error {{'UITextFormattingViewControllerTextAlignmentComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextAlignmentAndJustificationComponentKey; // catalyst-error {{'UITextFormattingViewControllerTextAlignmentAndJustificationComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextIndentationComponentKey; // catalyst-error {{'UITextFormattingViewControllerTextIndentationComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerLineHeightComponentKey; // catalyst-error {{'UITextFormattingViewControllerLineHeightComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerListStylesComponentKey; // catalyst-error {{'UITextFormattingViewControllerListStylesComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextColorComponentKey; // catalyst-error {{'UITextFormattingViewControllerTextColorComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerHighlightComponentKey; // catalyst-error {{'UITextFormattingViewControllerHighlightComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerHighlightPickerComponentKey; // catalyst-error {{'UITextFormattingViewControllerHighlightPickerComponentKey' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextAlignmentLeft; // catalyst-error {{'UITextFormattingViewControllerTextAlignmentLeft' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextAlignmentCenter; // catalyst-error {{'UITextFormattingViewControllerTextAlignmentCenter' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextAlignmentRight; // catalyst-error {{'UITextFormattingViewControllerTextAlignmentRight' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextAlignmentJustified; // catalyst-error {{'UITextFormattingViewControllerTextAlignmentJustified' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextAlignmentNatural; // catalyst-error {{'UITextFormattingViewControllerTextAlignmentNatural' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextListDisc; // catalyst-error {{'UITextFormattingViewControllerTextListDisc' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextListHyphen; // catalyst-error {{'UITextFormattingViewControllerTextListHyphen' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextListDecimal; // catalyst-error {{'UITextFormattingViewControllerTextListDecimal' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextListOther; // catalyst-error {{'UITextFormattingViewControllerTextListOther' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerHighlightDefault; // catalyst-error {{'UITextFormattingViewControllerHighlightDefault' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerHighlightPurple; // catalyst-error {{'UITextFormattingViewControllerHighlightPurple' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerHighlightPink; // catalyst-error {{'UITextFormattingViewControllerHighlightPink' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerHighlightOrange; // catalyst-error {{'UITextFormattingViewControllerHighlightOrange' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerHighlightMint; // catalyst-error {{'UITextFormattingViewControllerHighlightMint' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerHighlightBlue; // catalyst-error {{'UITextFormattingViewControllerHighlightBlue' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerUndefinedChangeType; // catalyst-error {{'UITextFormattingViewControllerUndefinedChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerSetBoldChangeType; // catalyst-error {{'UITextFormattingViewControllerSetBoldChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerRemoveBoldChangeType; // catalyst-error {{'UITextFormattingViewControllerRemoveBoldChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerSetItalicChangeType; // catalyst-error {{'UITextFormattingViewControllerSetItalicChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerRemoveItalicChangeType; // catalyst-error {{'UITextFormattingViewControllerRemoveItalicChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerSetUnderlineChangeType; // catalyst-error {{'UITextFormattingViewControllerSetUnderlineChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerRemoveUnderlineChangeType; // catalyst-error {{'UITextFormattingViewControllerRemoveUnderlineChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerSetStrikethroughChangeType; // catalyst-error {{'UITextFormattingViewControllerSetStrikethroughChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerRemoveStrikethroughChangeType; // catalyst-error {{'UITextFormattingViewControllerRemoveStrikethroughChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerFontChangeType; // catalyst-error {{'UITextFormattingViewControllerFontChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerFontSizeChangeType; // catalyst-error {{'UITextFormattingViewControllerFontSizeChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerIncreaseFontSizeChangeType; // catalyst-error {{'UITextFormattingViewControllerIncreaseFontSizeChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerDecreaseFontSizeChangeType; // catalyst-error {{'UITextFormattingViewControllerDecreaseFontSizeChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextColorChangeType; // catalyst-error {{'UITextFormattingViewControllerTextColorChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerLineHeightPointSizeChangeType; // catalyst-error {{'UITextFormattingViewControllerLineHeightPointSizeChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerIncreaseIndentationChangeType; // catalyst-error {{'UITextFormattingViewControllerIncreaseIndentationChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerDecreaseIndentationChangeType; // catalyst-error {{'UITextFormattingViewControllerDecreaseIndentationChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerFormattingStyleChangeType; // catalyst-error {{'UITextFormattingViewControllerFormattingStyleChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextListChangeType; // catalyst-error {{'UITextFormattingViewControllerTextListChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerTextAlignmentChangeType; // catalyst-error {{'UITextFormattingViewControllerTextAlignmentChangeType' is unavailable: not available on macCatalyst}}
    (void)UITextFormattingViewControllerHighlightChangeType; // catalyst-error {{'UITextFormattingViewControllerHighlightChangeType' is unavailable: not available on macCatalyst}}
}
