/// Rez definitions for HITextViews.h: its constants and resource templates.

#ifndef __HITEXTVIEWS_R__
#define __HITEXTVIEWS_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Control static text proc.
#define kControlStaticTextProc 288
/// Control kind static text.
#define kControlKindStaticText 'stxt'
/// Control static text style tag.
#define kControlStaticTextStyleTag 'font'
/// Control static text text tag.
#define kControlStaticTextTextTag 'text'
/// Control static text text height tag.
#define kControlStaticTextTextHeightTag 'thei'
/// Control static text trunc tag.
#define kControlStaticTextTruncTag 'trun'
/// Control static text CF string tag.
#define kControlStaticTextCFStringTag 'cfst'
/// Control static text is multiline tag.
#define kControlStaticTextIsMultilineTag 'stim'

/// Control edit unicode text proc.
#define kControlEditUnicodeTextProc 912
/// Control edit unicode text password proc.
#define kControlEditUnicodeTextPasswordProc 914

/// Control kind edit unicode text.
#define kControlKindEditUnicodeText 'eutx'
/// Control edit text style tag.
#define kControlEditTextStyleTag 'font'
/// Control edit text text tag.
#define kControlEditTextTextTag 'text'
/// Control edit text key filter tag.
#define kControlEditTextKeyFilterTag 'fltr'
/// Control edit text selection tag.
#define kControlEditTextSelectionTag 'sele'
/// Control edit text password tag.
#define kControlEditTextPasswordTag 'pass'
/// Control edit text char count.
#define kControlEditTextCharCount 'chrc'

/// Control edit text key script behavior tag.
#define kControlEditTextKeyScriptBehaviorTag 'kscr'

/// Control edit text locked tag.
#define kControlEditTextLockedTag 'lock'
/// Control edit text fixed text tag.
#define kControlEditTextFixedTextTag 'ftxt'
/// Control edit text validation proc tag.
#define kControlEditTextValidationProcTag 'vali'

/// Control edit text CF string tag.
#define kControlEditTextCFStringTag 'cfst'
/// Control edit text password CF string tag.
#define kControlEditTextPasswordCFStringTag 'pwcf'

/// Control edit text single line tag.
#define kControlEditTextSingleLineTag 'sglc'
/// Control edit text insert text buffer tag.
#define kControlEditTextInsertTextBufferTag 'intx'
/// Control edit text insert CF string ref tag.
#define kControlEditTextInsertCFStringRefTag 'incf'
/// Control edit unicode text post update proc tag.
#define kControlEditUnicodeTextPostUpdateProcTag 'upup'
/// Control edit text spell checking tag.
#define kControlEditTextSpellCheckingTag 'spck'
/// Control edit text spell check as you type tag.
#define kControlEditTextSpellCheckAsYouTypeTag 'scat'

#endif
