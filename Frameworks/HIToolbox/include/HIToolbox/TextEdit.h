/// TextEdit: the simple styled text editor.
#ifndef __TEXTEDIT__
#define __TEXTEDIT__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The opaque struct behind a TE rec reference.
struct TERec;

/// The TE rec record.
typedef struct TERec TERec;

/// A pointer to a TE.
typedef TERec *TEPtr;

/// The TE handle type.
typedef TEPtr *TEHandle;

/// The callback signature for high hook.
typedef void (*HighHookProcPtr)(const Rect *r, TEPtr pTE);

/// The callback signature for EOL hook.
typedef Boolean (*EOLHookProcPtr)(char theChar, TEPtr pTE, TEHandle hTE);

/// The callback signature for caret hook.
typedef void (*CaretHookProcPtr)(const Rect *r, TEPtr pTE);

/// The callback signature for width hook.
typedef unsigned short (*WidthHookProcPtr)(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE);

/// The callback signature for text width hook.
typedef unsigned short (*TextWidthHookProcPtr)(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE);

/// The callback signature for n width hook.
typedef unsigned short (*NWidthHookProcPtr)(unsigned short styleRunLen, unsigned short styleRunOffset, short slop, short direction, void *textBufferPtr, short *lineStart, TEPtr pTE, TEHandle hTE);

/// The callback signature for draw hook.
typedef void (*DrawHookProcPtr)(unsigned short textOffset, unsigned short drawLen, void *textBufferPtr, TEPtr pTE, TEHandle hTE);

/// The callback signature for hit test hook.
typedef Boolean (*HitTestHookProcPtr)(unsigned short styleRunLen, unsigned short styleRunOffset, unsigned short slop, void *textBufferPtr, TEPtr pTE, TEHandle hTE, unsigned short *pixelWidth, unsigned short *charOffset, Boolean *pixelInChar);

/// The callback signature for TE find word.
typedef void (*TEFindWordProcPtr)(unsigned short currentPos, short caller, TEPtr pTE, TEHandle hTE, unsigned short *wordStart, unsigned short *wordEnd);

/// The callback signature for TE recalc.
typedef void (*TERecalcProcPtr)(TEPtr pTE, unsigned short changeLength, unsigned short *lineStart, unsigned short *firstChar, unsigned short *lastChar);

/// The callback signature for TE do text.
typedef void (*TEDoTextProcPtr)(TEPtr pTE, unsigned short firstChar, unsigned short lastChar, short selector, GrafPtr *currentGrafPort, short *charPosition);

/// The callback signature for TE click loop.
typedef Boolean (*TEClickLoopProcPtr)(TEPtr pTE);

/// The callback signature for word break.
typedef Boolean (*WordBreakProcPtr)(Ptr text, short charPos);

/// A universal procedure pointer to a high hook callback.
typedef HighHookProcPtr HighHookUPP;

/// A universal procedure pointer to an EOL hook callback.
typedef EOLHookProcPtr EOLHookUPP;

/// A universal procedure pointer to a caret hook callback.
typedef CaretHookProcPtr CaretHookUPP;

/// A universal procedure pointer to a width hook callback.
typedef WidthHookProcPtr WidthHookUPP;

/// A universal procedure pointer to a text width hook callback.
typedef TextWidthHookProcPtr TextWidthHookUPP;

/// A universal procedure pointer to a n width hook callback.
typedef NWidthHookProcPtr NWidthHookUPP;

/// A universal procedure pointer to a draw hook callback.
typedef DrawHookProcPtr DrawHookUPP;

/// A universal procedure pointer to a hit test hook callback.
typedef HitTestHookProcPtr HitTestHookUPP;

/// A universal procedure pointer to a TE find word callback.
typedef TEFindWordProcPtr TEFindWordUPP;

/// A universal procedure pointer to a TE recalc callback.
typedef TERecalcProcPtr TERecalcUPP;

/// A universal procedure pointer to a TE do text callback.
typedef TEDoTextProcPtr TEDoTextUPP;

/// A universal procedure pointer to a TE click loop callback.
typedef TEClickLoopProcPtr TEClickLoopUPP;

/// A universal procedure pointer to a word break callback.
typedef WordBreakProcPtr WordBreakUPP;

/// The layout of a TE rec.
struct TERec {
    /// Dest rect.
    Rect destRect;
    /// View rect.
    Rect viewRect;
    /// Sel rect.
    Rect selRect;
    /// Line height.
    short lineHeight;
    /// Font ascent.
    short fontAscent;
    /// Sel point.
    Point selPoint;
    /// Sel start.
    short selStart;
    /// Sel end.
    short selEnd;
    /// Active.
    short active;
    /// Word break.
    WordBreakUPP wordBreak;
    /// Click loop.
    TEClickLoopUPP clickLoop;
    /// Click time.
    long clickTime;
    /// Click loc.
    short clickLoc;
    /// Caret time.
    long caretTime;
    /// Caret state.
    short caretState;
    /// Just.
    short just;
    /// Te length.
    short teLength;
    /// H text.
    Handle hText;
    /// H dispatch rec.
    long hDispatchRec;
    /// Clik stuff.
    short clikStuff;
    /// Cr only.
    short crOnly;
    /// Tx font.
    short txFont;
    /// Tx face.
    StyleField txFace;
    /// Tx mode.
    short txMode;
    /// Tx size.
    short txSize;
    /// In port.
    GrafPtr inPort;
    /// High hook.
    HighHookUPP highHook;
    /// Caret hook.
    CaretHookUPP caretHook;
    /// N lines.
    short nLines;
    /// Line starts.
    short lineStarts[16001];
};

/// Te values.
enum {
    /// Te: just left.
    teJustLeft = 0,
    /// Te: just center.
    teJustCenter = 1,
    /// Te: just right.
    teJustRight = -1,
    /// Te: force left.
    teForceLeft = -2,
    /// Te: flush default.
    teFlushDefault = 0,
    /// Te: center.
    teCenter = 1,
    /// Te: flush right.
    teFlushRight = -1,
    /// Te: flush left.
    teFlushLeft = -2
};

/// Constants.
enum {
    /// Font bit.
    fontBit = 0,
    /// Face bit.
    faceBit = 1,
    /// Size bit.
    sizeBit = 2,
    /// Clr bit.
    clrBit = 3,
    /// Add size bit.
    addSizeBit = 4,
    /// Toggle bit.
    toggleBit = 5
};

/// Constants.
enum {
    /// Do font.
    doFont = 1,
    /// Do face.
    doFace = 2,
    /// Do size.
    doSize = 4,
    /// Do color.
    doColor = 8,
    /// Do all.
    doAll = 15,
    /// Add size.
    addSize = 16,
    /// Do toggle.
    doToggle = 32
};

/// Constants.
enum {
    /// EOL hook.
    EOLHook = 0,
    /// DRAW hook.
    DRAWHook = 4,
    /// WIDTH hook.
    WIDTHHook = 8,
    /// HITTEST hook.
    HITTESTHook = 12,
    /// N WIDTH hook.
    nWIDTHHook = 24,
    /// Text width hook.
    TextWidthHook = 28
};

/// Int values.
enum {
    /// Int: EOL hook.
    intEOLHook = 0,
    /// Int: draw hook.
    intDrawHook = 1,
    /// Int: width hook.
    intWidthHook = 2,
    /// Int: hit test hook.
    intHitTestHook = 3,
    /// Int: n width hook.
    intNWidthHook = 6,
    /// Int: text width hook.
    intTextWidthHook = 7,
    /// Int: inline input TSMTE pre update hook.
    intInlineInputTSMTEPreUpdateHook = 8,
    /// Int: inline input TSMTE post update hook.
    intInlineInputTSMTEPostUpdateHook = 9
};

/// Te f values.
enum {
    /// Te f: auto scroll.
    teFAutoScroll = 0,
    /// Te f: text buffering.
    teFTextBuffering = 1,
    /// Te f: outline hilite.
    teFOutlineHilite = 2,
    /// Te f: inline input.
    teFInlineInput = 3,
    /// Te f: use white background.
    teFUseWhiteBackground = 4,
    /// Te f: use inline input.
    teFUseInlineInput = 5,
    /// Te f: inline input auto scroll.
    teFInlineInputAutoScroll = 6
};

/// Constants.
enum {
    /// Te f idle with event loop timer.
    teFIdleWithEventLoopTimer = 7
};

/// Te bit values.
enum {
    /// Te bit: clear.
    teBitClear = 0,
    /// Te bit: set.
    teBitSet = 1,
    /// Te bit: test.
    teBitTest = -1
};

/// Te values.
enum {
    /// Te: word select.
    teWordSelect = 4,
    /// Te: word drag.
    teWordDrag = 8,
    /// Te: from find.
    teFromFind = 12,
    /// Te: from recal.
    teFromRecal = 16
};

/// Te values.
enum {
    /// Te: find.
    teFind = 0,
    /// Te: highlight.
    teHighlight = 1,
    /// Te: draw.
    teDraw = -1,
    /// Te: caret.
    teCaret = -2
};

/// The chars type.
typedef char Chars[32001];

/// A pointer to a chars.
typedef char *CharsPtr;

/// The chars handle type.
typedef CharsPtr *CharsHandle;

/// The layout of a style run.
struct StyleRun {
    /// Start char.
    short startChar;
    /// Style index.
    short styleIndex;
};

/// The style run record.
typedef struct StyleRun StyleRun;

/// The layout of a ST element.
struct STElement {
    /// St count.
    short stCount;
    /// St height.
    short stHeight;
    /// St ascent.
    short stAscent;
    /// St font.
    short stFont;
    /// St face.
    StyleField stFace;
    /// St size.
    short stSize;
    /// St color.
    RGBColor stColor;
};

/// The ST element record.
typedef struct STElement STElement;

/// The TE style table type.
typedef STElement TEStyleTable[1777];

/// A pointer to a ST.
typedef STElement *STPtr;

/// The ST handle type.
typedef STPtr *STHandle;

/// The layout of a LH element.
struct LHElement {
    /// Lh height.
    short lhHeight;
    /// Lh ascent.
    short lhAscent;
};

/// The LH element record.
typedef struct LHElement LHElement;

/// The LH table type.
typedef LHElement LHTable[8001];

/// A pointer to a LH.
typedef LHElement *LHPtr;

/// The LH handle type.
typedef LHPtr *LHHandle;

/// The layout of a scrp ST element.
struct ScrpSTElement {
    /// Scrp start char.
    SInt32 scrpStartChar;
    /// Scrp height.
    SInt16 scrpHeight;
    /// Scrp ascent.
    SInt16 scrpAscent;
    /// Scrp font.
    SInt16 scrpFont;
    /// Scrp face.
    StyleField scrpFace;
    /// Scrp size.
    SInt16 scrpSize;
    /// Scrp color.
    RGBColor scrpColor;
};

/// The scrp ST element record.
typedef struct ScrpSTElement ScrpSTElement;

/// The scrp ST table type.
typedef ScrpSTElement ScrpSTTable[1601];

/// The layout of a st scrp rec.
struct StScrpRec {
    /// Scrp n styles.
    short scrpNStyles;
    /// Scrp style tab.
    ScrpSTTable scrpStyleTab;
};

/// The st scrp rec record.
typedef struct StScrpRec StScrpRec;

/// A pointer to a st scrp.
typedef StScrpRec *StScrpPtr;

/// The st scrp handle type.
typedef StScrpPtr *StScrpHandle;

/// The layout of a null st rec.
struct NullStRec {
    /// Te reserved.
    long teReserved;
    /// Null scrap.
    StScrpHandle nullScrap;
};

/// The null st rec record.
typedef struct NullStRec NullStRec;

/// A pointer to a null st.
typedef NullStRec *NullStPtr;

/// The null st handle type.
typedef NullStPtr *NullStHandle;

/// The layout of a TE style rec.
struct TEStyleRec {
    /// N runs.
    short nRuns;
    /// N styles.
    short nStyles;
    /// Style tab.
    STHandle styleTab;
    /// Lh tab.
    LHHandle lhTab;
    /// Te ref con.
    long teRefCon;
    /// Null style.
    NullStHandle nullStyle;
    /// Runs.
    StyleRun runs[8001];
};

/// The TE style rec record.
typedef struct TEStyleRec TEStyleRec;

/// A pointer to a TE style.
typedef TEStyleRec *TEStylePtr;

/// The TE style handle type.
typedef TEStylePtr *TEStyleHandle;

/// The layout of a text style.
struct TextStyle {
    /// Ts font.
    short tsFont;
    /// Ts face.
    StyleField tsFace;
    /// Ts size.
    short tsSize;
    /// Ts color.
    RGBColor tsColor;
};

/// The text style record.
typedef struct TextStyle TextStyle;

/// A pointer to a text style.
typedef TextStyle *TextStylePtr;

/// The text style handle type.
typedef TextStylePtr *TextStyleHandle;

/// The TE int hook type.
typedef short TEIntHook;

/// Wraps a procedure as a high hook UPP.
extern HighHookUPP NewHighHookUPP(HighHookProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as an EOL hook UPP.
extern EOLHookUPP NewEOLHookUPP(EOLHookProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a caret hook UPP.
extern CaretHookUPP NewCaretHookUPP(CaretHookProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a width hook UPP.
extern WidthHookUPP NewWidthHookUPP(WidthHookProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a text width hook UPP.
extern TextWidthHookUPP NewTextWidthHookUPP(TextWidthHookProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a n width hook UPP.
extern NWidthHookUPP NewNWidthHookUPP(NWidthHookProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a draw hook UPP.
extern DrawHookUPP NewDrawHookUPP(DrawHookProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a hit test hook UPP.
extern HitTestHookUPP NewHitTestHookUPP(HitTestHookProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a TE find word UPP.
extern TEFindWordUPP NewTEFindWordUPP(TEFindWordProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a TE recalc UPP.
extern TERecalcUPP NewTERecalcUPP(TERecalcProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a TE do text UPP.
extern TEDoTextUPP NewTEDoTextUPP(TEDoTextProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a TE click loop UPP.
extern TEClickLoopUPP NewTEClickLoopUPP(TEClickLoopProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a high hook UPP.
extern void DisposeHighHookUPP(HighHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases an EOL hook UPP.
extern void DisposeEOLHookUPP(EOLHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a caret hook UPP.
extern void DisposeCaretHookUPP(CaretHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a width hook UPP.
extern void DisposeWidthHookUPP(WidthHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a text width hook UPP.
extern void DisposeTextWidthHookUPP(TextWidthHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a n width hook UPP.
extern void DisposeNWidthHookUPP(NWidthHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a draw hook UPP.
extern void DisposeDrawHookUPP(DrawHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a hit test hook UPP.
extern void DisposeHitTestHookUPP(HitTestHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a TE find word UPP.
extern void DisposeTEFindWordUPP(TEFindWordUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a TE recalc UPP.
extern void DisposeTERecalcUPP(TERecalcUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a TE do text UPP.
extern void DisposeTEDoTextUPP(TEDoTextUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a TE click loop UPP.
extern void DisposeTEClickLoopUPP(TEClickLoopUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a high hook UPP wraps.
extern void InvokeHighHookUPP(const Rect *r, TEPtr pTE, HighHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that an EOL hook UPP wraps.
extern Boolean InvokeEOLHookUPP(char theChar, TEPtr pTE, TEHandle hTE, EOLHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a caret hook UPP wraps.
extern void InvokeCaretHookUPP(const Rect *r, TEPtr pTE, CaretHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a width hook UPP wraps.
extern unsigned short InvokeWidthHookUPP(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE, WidthHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a text width hook UPP wraps.
extern unsigned short InvokeTextWidthHookUPP(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE, TextWidthHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a n width hook UPP wraps.
extern unsigned short InvokeNWidthHookUPP(unsigned short styleRunLen, unsigned short styleRunOffset, short slop, short direction, void *textBufferPtr, short *lineStart, TEPtr pTE, TEHandle hTE, NWidthHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a draw hook UPP wraps.
extern void InvokeDrawHookUPP(unsigned short textOffset, unsigned short drawLen, void *textBufferPtr, TEPtr pTE, TEHandle hTE, DrawHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a hit test hook UPP wraps.
extern Boolean InvokeHitTestHookUPP(unsigned short styleRunLen, unsigned short styleRunOffset, unsigned short slop, void *textBufferPtr, TEPtr pTE, TEHandle hTE, unsigned short *pixelWidth, unsigned short *charOffset, Boolean *pixelInChar, HitTestHookUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a TE find word UPP wraps.
extern void InvokeTEFindWordUPP(unsigned short currentPos, short caller, TEPtr pTE, TEHandle hTE, unsigned short *wordStart, unsigned short *wordEnd, TEFindWordUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a TE recalc UPP wraps.
extern void InvokeTERecalcUPP(TEPtr pTE, unsigned short changeLength, unsigned short *lineStart, unsigned short *firstChar, unsigned short *lastChar, TERecalcUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a TE do text UPP wraps.
extern void InvokeTEDoTextUPP(TEPtr pTE, unsigned short firstChar, unsigned short lastChar, short selector, GrafPtr *currentGrafPort, short *charPosition, TEDoTextUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a TE click loop UPP wraps.
extern Boolean InvokeTEClickLoopUPP(TEPtr pTE, TEClickLoopUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Inline and macro forms of the high hook UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline HighHookUPP NewHighHookUPP(HighHookProcPtr userRoutine) { return userRoutine; }
    inline void DisposeHighHookUPP(HighHookUPP) { }
    inline void InvokeHighHookUPP(const Rect *r, TEPtr pTE, HighHookUPP userUPP) { (*userUPP)(r, pTE); }
#else
    #define NewHighHookUPP(userRoutine) ((HighHookUPP)userRoutine)
    #define DisposeHighHookUPP(userUPP)
    #define InvokeHighHookUPP(r, pTE, userUPP) (*userUPP)(r, pTE)
#endif

/// Inline and macro forms of the EOL hook UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline EOLHookUPP NewEOLHookUPP(EOLHookProcPtr userRoutine) { return userRoutine; }
    inline void DisposeEOLHookUPP(EOLHookUPP) { }
    inline Boolean InvokeEOLHookUPP(char theChar, TEPtr pTE, TEHandle hTE, EOLHookUPP userUPP) { return (*userUPP)(theChar, pTE, hTE); }
#else
    #define NewEOLHookUPP(userRoutine) ((EOLHookUPP)userRoutine)
    #define DisposeEOLHookUPP(userUPP)
    #define InvokeEOLHookUPP(theChar, pTE, hTE, userUPP) (*userUPP)(theChar, pTE, hTE)
#endif

/// Inline and macro forms of the caret hook UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline CaretHookUPP NewCaretHookUPP(CaretHookProcPtr userRoutine) { return userRoutine; }
    inline void DisposeCaretHookUPP(CaretHookUPP) { }
    inline void InvokeCaretHookUPP(const Rect *r, TEPtr pTE, CaretHookUPP userUPP) { (*userUPP)(r, pTE); }
#else
    #define NewCaretHookUPP(userRoutine) ((CaretHookUPP)userRoutine)
    #define DisposeCaretHookUPP(userUPP)
    #define InvokeCaretHookUPP(r, pTE, userUPP) (*userUPP)(r, pTE)
#endif

/// Inline and macro forms of the width hook UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline WidthHookUPP NewWidthHookUPP(WidthHookProcPtr userRoutine) { return userRoutine; }
    inline void DisposeWidthHookUPP(WidthHookUPP) { }
    inline unsigned short InvokeWidthHookUPP(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE, WidthHookUPP userUPP) { return (*userUPP)(textLen, textOffset, textBufferPtr, pTE, hTE); }
#else
    #define NewWidthHookUPP(userRoutine) ((WidthHookUPP)userRoutine)
    #define DisposeWidthHookUPP(userUPP)
    #define InvokeWidthHookUPP(textLen, textOffset, textBufferPtr, pTE, hTE, userUPP) (*userUPP)(textLen, textOffset, textBufferPtr, pTE, hTE)
#endif

/// Inline and macro forms of the text width hook UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TextWidthHookUPP NewTextWidthHookUPP(TextWidthHookProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTextWidthHookUPP(TextWidthHookUPP) { }
    inline unsigned short InvokeTextWidthHookUPP(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE, TextWidthHookUPP userUPP) { return (*userUPP)(textLen, textOffset, textBufferPtr, pTE, hTE); }
#else
    #define NewTextWidthHookUPP(userRoutine) ((TextWidthHookUPP)userRoutine)
    #define DisposeTextWidthHookUPP(userUPP)
    #define InvokeTextWidthHookUPP(textLen, textOffset, textBufferPtr, pTE, hTE, userUPP) (*userUPP)(textLen, textOffset, textBufferPtr, pTE, hTE)
#endif

/// Inline and macro forms of the n width hook UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline NWidthHookUPP NewNWidthHookUPP(NWidthHookProcPtr userRoutine) { return userRoutine; }
    inline void DisposeNWidthHookUPP(NWidthHookUPP) { }
    inline unsigned short InvokeNWidthHookUPP(unsigned short styleRunLen, unsigned short styleRunOffset, short slop, short direction, void *textBufferPtr, short *lineStart, TEPtr pTE, TEHandle hTE, NWidthHookUPP userUPP) { return (*userUPP)(styleRunLen, styleRunOffset, slop, direction, textBufferPtr, lineStart, pTE, hTE); }
#else
    #define NewNWidthHookUPP(userRoutine) ((NWidthHookUPP)userRoutine)
    #define DisposeNWidthHookUPP(userUPP)
    #define InvokeNWidthHookUPP(styleRunLen, styleRunOffset, slop, direction, textBufferPtr, lineStart, pTE, hTE, userUPP) (*userUPP)(styleRunLen, styleRunOffset, slop, direction, textBufferPtr, lineStart, pTE, hTE)
#endif

/// Inline and macro forms of the draw hook UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DrawHookUPP NewDrawHookUPP(DrawHookProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDrawHookUPP(DrawHookUPP) { }
    inline void InvokeDrawHookUPP(unsigned short textOffset, unsigned short drawLen, void *textBufferPtr, TEPtr pTE, TEHandle hTE, DrawHookUPP userUPP) { (*userUPP)(textOffset, drawLen, textBufferPtr, pTE, hTE); }
#else
    #define NewDrawHookUPP(userRoutine) ((DrawHookUPP)userRoutine)
    #define DisposeDrawHookUPP(userUPP)
    #define InvokeDrawHookUPP(textOffset, drawLen, textBufferPtr, pTE, hTE, userUPP) (*userUPP)(textOffset, drawLen, textBufferPtr, pTE, hTE)
#endif

/// Inline and macro forms of the hit test hook UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline HitTestHookUPP NewHitTestHookUPP(HitTestHookProcPtr userRoutine) { return userRoutine; }
    inline void DisposeHitTestHookUPP(HitTestHookUPP) { }
    inline Boolean InvokeHitTestHookUPP(unsigned short styleRunLen, unsigned short styleRunOffset, unsigned short slop, void *textBufferPtr, TEPtr pTE, TEHandle hTE, unsigned short *pixelWidth, unsigned short *charOffset, Boolean *pixelInChar, HitTestHookUPP userUPP) { return (*userUPP)(styleRunLen, styleRunOffset, slop, textBufferPtr, pTE, hTE, pixelWidth, charOffset, pixelInChar); }
#else
    #define NewHitTestHookUPP(userRoutine) ((HitTestHookUPP)userRoutine)
    #define DisposeHitTestHookUPP(userUPP)
    #define InvokeHitTestHookUPP(styleRunLen, styleRunOffset, slop, textBufferPtr, pTE, hTE, pixelWidth, charOffset, pixelInChar, userUPP) (*userUPP)(styleRunLen, styleRunOffset, slop, textBufferPtr, pTE, hTE, pixelWidth, charOffset, pixelInChar)
#endif

/// Inline and macro forms of the TE find word UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TEFindWordUPP NewTEFindWordUPP(TEFindWordProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTEFindWordUPP(TEFindWordUPP) { }
    inline void InvokeTEFindWordUPP(unsigned short currentPos, short caller, TEPtr pTE, TEHandle hTE, unsigned short *wordStart, unsigned short *wordEnd, TEFindWordUPP userUPP) { (*userUPP)(currentPos, caller, pTE, hTE, wordStart, wordEnd); }
#else
    #define NewTEFindWordUPP(userRoutine) ((TEFindWordUPP)userRoutine)
    #define DisposeTEFindWordUPP(userUPP)
    #define InvokeTEFindWordUPP(currentPos, caller, pTE, hTE, wordStart, wordEnd, userUPP) (*userUPP)(currentPos, caller, pTE, hTE, wordStart, wordEnd)
#endif

/// Inline and macro forms of the TE recalc UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TERecalcUPP NewTERecalcUPP(TERecalcProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTERecalcUPP(TERecalcUPP) { }
    inline void InvokeTERecalcUPP(TEPtr pTE, unsigned short changeLength, unsigned short *lineStart, unsigned short *firstChar, unsigned short *lastChar, TERecalcUPP userUPP) { (*userUPP)(pTE, changeLength, lineStart, firstChar, lastChar); }
#else
    #define NewTERecalcUPP(userRoutine) ((TERecalcUPP)userRoutine)
    #define DisposeTERecalcUPP(userUPP)
    #define InvokeTERecalcUPP(pTE, changeLength, lineStart, firstChar, lastChar, userUPP) (*userUPP)(pTE, changeLength, lineStart, firstChar, lastChar)
#endif

/// Inline and macro forms of the TE do text UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TEDoTextUPP NewTEDoTextUPP(TEDoTextProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTEDoTextUPP(TEDoTextUPP) { }
    inline void InvokeTEDoTextUPP(TEPtr pTE, unsigned short firstChar, unsigned short lastChar, short selector, GrafPtr *currentGrafPort, short *charPosition, TEDoTextUPP userUPP) { (*userUPP)(pTE, firstChar, lastChar, selector, currentGrafPort, charPosition); }
#else
    #define NewTEDoTextUPP(userRoutine) ((TEDoTextUPP)userRoutine)
    #define DisposeTEDoTextUPP(userUPP)
    #define InvokeTEDoTextUPP(pTE, firstChar, lastChar, selector, currentGrafPort, charPosition, userUPP) (*userUPP)(pTE, firstChar, lastChar, selector, currentGrafPort, charPosition)
#endif

/// Inline and macro forms of the TE click loop UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TEClickLoopUPP NewTEClickLoopUPP(TEClickLoopProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTEClickLoopUPP(TEClickLoopUPP) { }
    inline Boolean InvokeTEClickLoopUPP(TEPtr pTE, TEClickLoopUPP userUPP) { return (*userUPP)(pTE); }
#else
    #define NewTEClickLoopUPP(userRoutine) ((TEClickLoopUPP)userRoutine)
    #define DisposeTEClickLoopUPP(userUPP)
    #define InvokeTEClickLoopUPP(pTE, userUPP) (*userUPP)(pTE)
#endif

/// Constants.
enum {
    /// Te f use text services.
    teFUseTextServices = 4
};

#if !__LP64__

// TextEdit's monostyled records.

/// Makes a monostyled record in the current port, in the port's font.
extern TEHandle TENew(const Rect *destRect, const Rect *viewRect);

/// Disposes of a record and its text.
extern void TEDispose(TEHandle hTE);

/// Gives a record a copy of some text, the insertion point at its end.
extern void TESetText(const void *text, long length, TEHandle hTE);

/// The handle holding a record's text.
extern CharsHandle TEGetText(TEHandle hTE);

/// Breaks a record's lines again.
extern void TECalText(TEHandle hTE);

/// Inserts text before the selection.
extern void TEInsert(const void *text, long length, TEHandle hTE);

/// Removes the selection.
extern void TEDelete(TEHandle hTE);

/// Sets the selection.
extern void TESetSelect(long selStart, long selEnd, TEHandle hTE);

/// Types a character, Backspace or an arrow.
extern void TEKey(CharParameter key, TEHandle hTE);

/// Copies the selection to the private scrap.
extern void TECopy(TEHandle hTE);

/// Moves the selection to the private scrap.
extern void TECut(TEHandle hTE);

/// Replaces the selection with the private scrap.
extern void TEPaste(TEHandle hTE);

/// The private scrap.
extern Handle TEScrapHandle(void);

/// The private scrap.
extern Handle TEGetScrapHandle(void);

/// Makes a handle the private scrap.
extern void TESetScrapHandle(Handle value);

/// The private scrap's length.
extern long TEGetScrapLength(void);

/// Changes the private scrap's length.
extern void TESetScrapLength(long length);

/// Follows a click in the text until the button comes up.
extern void TEClick(Point pt, Boolean fExtend, TEHandle h);

/// Shows the selection, or a caret at the insertion point.
extern void TEActivate(TEHandle hTE);

/// Hides the selection and the caret.
extern void TEDeactivate(TEHandle hTE);

/// Blinks the caret.
extern void TEIdle(TEHandle hTE);

/// Draws the text in a rectangle of the view.
extern void TEUpdate(const Rect *rUpdate, TEHandle hTE);

/// Draws text once in a rectangle, broken into lines and aligned.
extern void TETextBox(const void *text, long length, const Rect *box, short just);

/// Scrolls the text by a distance.
extern void TEScroll(short dh, short dv, TEHandle hTE);

/// Scrolls the text, not past its first or last line.
extern void TEPinScroll(short dh, short dv, TEHandle hTE);

/// Scrolls the selection's start into view.
extern void TESelView(TEHandle hTE);

/// Turns automatic scrolling on or off.
extern void TEAutoView(Boolean fAuto, TEHandle hTE);

/// Turns a feature on or off, or asks about it.
extern short TEFeatureFlag(short feature, short action, TEHandle hTE);

/// Changes how a record's lines are aligned.
extern void TESetAlignment(short just, TEHandle hTE);

/// The offset nearest a point.
extern short TEGetOffset(Point pt, TEHandle hTE);

/// Where an offset's character is, at the bottom of its line.
extern Point TEGetPoint(short offset, TEHandle hTE);

/// The height of a range of lines.
extern long TEGetHeight(long endLine, long startLine, TEHandle hTE);

/// The region the selection's highlighting covers.
extern OSErr TEGetHiliteRgn(RgnHandle region, TEHandle hTE);

/// Sets the procedure TEClick calls while the button is down.
extern void TESetClickLoop(TEClickLoopUPP clikProc, TEHandle hTE);

/// Swaps one of a record's hooks.
extern void TECustomHook(TEIntHook which, UniversalProcPtr *addr, TEHandle hTE);

/// The text-drawing hook.
extern TEDoTextUPP TEGetDoTextHook(void);

/// Sets the text-drawing hook.
extern void TESetDoTextHook(TEDoTextUPP value);

/// The word-finding hook.
extern TEFindWordUPP TEGetFindWordHook(void);

/// Sets the word-finding hook.
extern void TESetFindWordHook(TEFindWordUPP value);

/// The line-breaking hook.
extern TERecalcUPP TEGetRecalcHook(void);

/// Sets the line-breaking hook.
extern void TESetRecalcHook(TERecalcUPP value);

#endif /* !__LP64__ */

#if !__LP64__

// TextEdit private scrap and the clipboard.

/// Puts the private scrap on the clipboard's scrap.
extern OSErr TEToScrap(void);

/// Copies the clipboard's text into the private scrap.
extern OSErr TEFromScrap(void);

#endif /* !__LP64__ */

#if !__LP64__

// TextEdit styled records.

/// Makes a styled record in the current port.
extern TEHandle TEStyleNew(const Rect *destRect, const Rect *viewRect);

/// Gives a styled record another style record.
extern void TESetStyleHandle(TEStyleHandle theHandle, TEHandle hTE);

/// A styled record's style record.
extern TEStyleHandle TEGetStyleHandle(TEHandle hTE);

/// The style at an offset, with its line height and ascent.
extern void TEGetStyle(short offset, TextStyle *theStyle, short *lineHeight, short *fontAscent, TEHandle hTE);

/// Pastes the private scrap in the styles it was copied with.
extern void TEStylePaste(TEHandle hTE);

/// Gives the selection, or what is typed next, a style.
extern void TESetStyle(short mode, const TextStyle *newStyle, Boolean fRedraw, TEHandle hTE);

/// Changes the runs in the selection that have a style.
extern void TEReplaceStyle(short mode, const TextStyle *oldStyle, const TextStyle *newStyle, Boolean fRedraw, TEHandle hTE);

/// A style scrap of the selection's styles.
extern StScrpHandle TEGetStyleScrapHandle(TEHandle hTE);

/// Inserts text in the runs a style scrap gives.
extern void TEStyleInsert(const void *text, long length, StScrpHandle hST, TEHandle hTE);

/// Which attributes are the same all through the selection.
extern Boolean TEContinuousStyle(short *mode, TextStyle *aStyle, TEHandle hTE);

/// Gives a range a style scrap's runs.
extern void TEUseStyleScrap(long rangeStart, long rangeEnd, StScrpHandle newStyles, Boolean fRedraw, TEHandle hTE);

/// How many runs a range covers.
extern long TENumStyles(long rangeStart, long rangeEnd, TEHandle hTE);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __TEXTEDIT__ */
