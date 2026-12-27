/// Static text, edit text and Unicode text fields.
#ifndef __HITEXTVIEWS__
#define __HITEXTVIEWS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/MacTextEditor.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Constants.
enum {
    /// Control static text proc.
    kControlStaticTextProc = 288
};

/// Constants.
enum {
    /// Control kind static text.
    kControlKindStaticText = 'stxt'
};

/// The HIObject class identifier of the HI static text view.
#define kHIStaticTextViewClassID CFSTR ("com.apple.HIStaticTextView")

/// Control static text values.
enum {
    /// Control static text: style tag.
    kControlStaticTextStyleTag = kControlFontStyleTag,
    /// Control static text: text tag.
    kControlStaticTextTextTag = 'text',
    /// Control static text: text height tag.
    kControlStaticTextTextHeightTag = 'thei',
    /// Control static text: trunc tag.
    kControlStaticTextTruncTag = 'trun',
    /// Control static text: CF string tag.
    kControlStaticTextCFStringTag = 'cfst',
    /// Control static text: is multiline tag.
    kControlStaticTextIsMultilineTag = 'stim'
};

/// Constants.
enum {
    /// Event class text field.
    kEventClassTextField = 'txfd'
};

/// Event param values.
enum {
    /// Event param: text selection.
    kEventParamTextSelection = 'txsl',
    /// Event param: candidate text.
    kEventParamCandidateText = 'tstx',
    /// Event param: replacement text.
    kEventParamReplacementText = 'trtx',
    /// Event param: unconfirmed range.
    kEventParamUnconfirmedRange = 'tunr',
    /// Event param: unconfirmed text.
    kEventParamUnconfirmedText = 'txun'
};

/// Constants.
enum {
    /// Event text accepted.
    kEventTextAccepted = 1
};

/// Constants.
enum {
    /// Event text should change in range.
    kEventTextShouldChangeInRange = 2
};

/// Constants.
enum {
    /// Event text did change.
    kEventTextDidChange = 3
};

/// HI text view class ID.
extern const CFStringRef kHITextViewClassID AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Constants.
enum {
    /// Control kind HI text view.
    kControlKindHITextView = 'hitx'
};

/// Control edit unicode text values.
enum {
    /// Control edit unicode text: proc.
    kControlEditUnicodeTextProc = 912,
    /// Control edit unicode text: password proc.
    kControlEditUnicodeTextPasswordProc = 914
};

/// Constants.
enum {
    /// Control kind edit unicode text.
    kControlKindEditUnicodeText = 'eutx'
};

/// The HIObject class identifier of the HI text field.
#define kHITextFieldClassID CFSTR ("com.apple.HITextField")

/// Control edit text values.
enum {
    /// Control edit text: style tag.
    kControlEditTextStyleTag = kControlFontStyleTag,
    /// Control edit text: text tag.
    kControlEditTextTextTag = 'text',
    /// Control edit text: key filter tag.
    kControlEditTextKeyFilterTag = kControlKeyFilterTag,
    /// Control edit text: selection tag.
    kControlEditTextSelectionTag = 'sele',
    /// Control edit text: password tag.
    kControlEditTextPasswordTag = 'pass',
    /// Control edit text: char count.
    kControlEditTextCharCount = 'chrc'
};

/// Control edit text values.
enum {
    /// Control edit text: key script behavior tag.
    kControlEditTextKeyScriptBehaviorTag = 'kscr',
    /// Control edit text: locked tag.
    kControlEditTextLockedTag = 'lock',
    /// Control edit text: fixed text tag.
    kControlEditTextFixedTextTag = 'ftxt',
    /// Control edit text: validation proc tag.
    kControlEditTextValidationProcTag = 'vali'
};

/// Control edit text values.
enum {
    /// Control edit text: CF string tag.
    kControlEditTextCFStringTag = 'cfst',
    /// Control edit text: password CF string tag.
    kControlEditTextPasswordCFStringTag = 'pwcf'
};

/// Control edit values.
enum {
    /// Control edit: text single line tag.
    kControlEditTextSingleLineTag = 'sglc',
    /// Control edit: text insert text buffer tag.
    kControlEditTextInsertTextBufferTag = 'intx',
    /// Control edit: text insert CF string ref tag.
    kControlEditTextInsertCFStringRefTag = 'incf',
    /// Control edit: unicode text post update proc tag.
    kControlEditUnicodeTextPostUpdateProcTag = 'upup',
    /// Control edit: text spell checking tag.
    kControlEditTextSpellCheckingTag = 'spck',
    /// Control edit: text spell check as you type tag.
    kControlEditTextSpellCheckAsYouTypeTag = 'scat'
};

/// The layout of a control edit text selection rec.
struct ControlEditTextSelectionRec {
    /// Sel start.
    SInt16 selStart;
    /// Sel end.
    SInt16 selEnd;
};

/// The control edit text selection rec record.
typedef struct ControlEditTextSelectionRec ControlEditTextSelectionRec;

/// A pointer to a control edit text selection.
typedef ControlEditTextSelectionRec *ControlEditTextSelectionPtr;

/// The callback signature for control edit text validation.
typedef void (*ControlEditTextValidationProcPtr)(ControlRef control);

/// The callback signature for edit unicode post update.
typedef Boolean (*EditUnicodePostUpdateProcPtr)(UniCharArrayHandle uniText, UniCharCount uniTextLength, UniCharArrayOffset iStartOffset, UniCharArrayOffset iEndOffset, void *refcon);

/// A universal procedure pointer to a control edit text validation callback.
typedef ControlEditTextValidationProcPtr ControlEditTextValidationUPP;

/// A universal procedure pointer to an edit unicode post update callback.
typedef EditUnicodePostUpdateProcPtr EditUnicodePostUpdateUPP;

/// Wraps a procedure as a control edit text validation UPP.
extern ControlEditTextValidationUPP NewControlEditTextValidationUPP(ControlEditTextValidationProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as an edit unicode post update UPP.
extern EditUnicodePostUpdateUPP NewEditUnicodePostUpdateUPP(EditUnicodePostUpdateProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a control edit text validation UPP.
extern void DisposeControlEditTextValidationUPP(ControlEditTextValidationUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an edit unicode post update UPP.
extern void DisposeEditUnicodePostUpdateUPP(EditUnicodePostUpdateUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a control edit text validation UPP wraps.
extern void InvokeControlEditTextValidationUPP(ControlRef control, ControlEditTextValidationUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an edit unicode post update UPP wraps.
extern Boolean InvokeEditUnicodePostUpdateUPP(UniCharArrayHandle uniText, UniCharCount uniTextLength, UniCharArrayOffset iStartOffset, UniCharArrayOffset iEndOffset, void *refcon, EditUnicodePostUpdateUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the control edit text validation UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ControlEditTextValidationUPP NewControlEditTextValidationUPP(ControlEditTextValidationProcPtr userRoutine) { return userRoutine; }
    inline void DisposeControlEditTextValidationUPP(ControlEditTextValidationUPP) { }
    inline void InvokeControlEditTextValidationUPP(ControlRef control, ControlEditTextValidationUPP userUPP) { (*userUPP)(control); }
#else
    #define NewControlEditTextValidationUPP(userRoutine) ((ControlEditTextValidationUPP)userRoutine)
    #define DisposeControlEditTextValidationUPP(userUPP)
    #define InvokeControlEditTextValidationUPP(control, userUPP) (*userUPP)(control)
#endif

/// Inline and macro forms of the edit unicode post update UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline EditUnicodePostUpdateUPP NewEditUnicodePostUpdateUPP(EditUnicodePostUpdateProcPtr userRoutine) { return userRoutine; }
    inline void DisposeEditUnicodePostUpdateUPP(EditUnicodePostUpdateUPP) { }
    inline Boolean InvokeEditUnicodePostUpdateUPP(UniCharArrayHandle uniText, UniCharCount uniTextLength, UniCharArrayOffset iStartOffset, UniCharArrayOffset iEndOffset, void *refcon, EditUnicodePostUpdateUPP userUPP) { return (*userUPP)(uniText, uniTextLength, iStartOffset, iEndOffset, refcon); }
#else
    #define NewEditUnicodePostUpdateUPP(userRoutine) ((EditUnicodePostUpdateUPP)userRoutine)
    #define DisposeEditUnicodePostUpdateUPP(userUPP)
    #define InvokeEditUnicodePostUpdateUPP(uniText, uniTextLength, iStartOffset, iEndOffset, refcon, userUPP) (*userUPP)(uniText, uniTextLength, iStartOffset, iEndOffset, refcon)
#endif

#if !__LP64__

/// Makes a Unicode edit text control, for a password if asked. The text and the style may be NULL.
extern OSStatus CreateEditUnicodeTextControl(WindowRef window, const Rect *boundsRect, CFStringRef text, Boolean isPassword, const ControlFontStyleRec *style, ControlRef *outControl);

/// Makes a hidden text view backed by a text object with these frame options. The bounds may be NULL; there are no other options.
extern OSStatus HITextViewCreate(const HIRect *inBoundsRect, OptionBits inOptions, TXNFrameOptions inTXNFrameOptions, HIViewRef *outTextView);

/// The text object that holds a text view's text.
extern TXNObject HITextViewGetTXNObject(HIViewRef inTextView);

/// Keeps the color to draw behind a text view's text; NULL draws nothing there.
extern OSStatus HITextViewSetBackgroundColor(HIViewRef inTextView, CGColorRef inColor);

/// Gives the color set for a text view's background, which the caller releases, or NULL.
extern OSStatus HITextViewCopyBackgroundColor(HIViewRef inTextView, CGColorRef *outColor);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __HITEXTVIEWS__ */
