/// HIToolbox's 32-bit-only declarations that our headers do not carry yet,
/// for 32-bit builds without Apple's SDK.
///
/// Written by Scripts/hitoolbox-placeholders.py: do not edit. Declarations
/// leave this file as they move, with comments, into the header they belong to.
#ifndef __HITOOLBOXDECLARED32__
#define __HITOOLBOXDECLARED32__

#if !defined(__APPLE__) && !defined(__LP64__)

#ifdef __cplusplus
extern "C" {
#endif

extern CGFloat (HIGetScaleFactor)(void);
extern void (GetGlobalMouse)(Point *globalMouse);
extern OSStatus (InstallEventLoopIdleTimer)(EventLoopRef inEventLoop, EventTimerInterval inDelay, EventTimerInterval inInterval, EventLoopIdleTimerUPP inTimerProc, void *inTimerData, EventLoopTimerRef *outTimer);
extern OSStatus (InstallStandardEventHandler)(EventTargetRef inTarget);
extern OSStatus (RemoveStandardEventHandler)(EventTargetRef inTarget);
extern OSStatus (HIObjectSetArchivingIgnored)(HIObjectRef inObject, Boolean inIgnored);
extern OSStatus (HIObjectCopyCustomArchiveData)(HIObjectRef inObject, CFDictionaryRef *outCustomData);
extern OSStatus (HIObjectSetCustomArchiveData)(HIObjectRef inObject, CFDictionaryRef inCustomData);
extern CFTypeID (HIArchiveGetTypeID)(void);
extern OSStatus (HIArchiveCreateForEncoding)(HIArchiveRef *outEncoder);
extern OSStatus (HIArchiveEncodeBoolean)(HIArchiveRef inEncoder, CFStringRef inKey, Boolean inBoolean);
extern OSStatus (HIArchiveEncodeNumber)(HIArchiveRef inEncoder, CFStringRef inKey, CFNumberType inNumberType, const void *inNumberValue);
extern OSStatus (HIArchiveEncodeCFType)(HIArchiveRef inEncoder, CFStringRef inKey, CFTypeRef inCFType);
extern OSStatus (HIArchiveCopyEncodedData)(HIArchiveRef inEncoder, CFDataRef *outData);
extern OSStatus (HIArchiveCreateForDecoding)(CFDataRef inData, OptionBits inOptions, HIArchiveRef *outDecoder);
extern OSStatus (HIArchiveDecodeBoolean)(HIArchiveRef inDecoder, CFStringRef inKey, Boolean *outBoolean);
extern OSStatus (HIArchiveDecodeNumber)(HIArchiveRef inDecoder, CFStringRef inKey, CFNumberType inNumberType, void *outNumberValue);
extern OSStatus (HIArchiveCopyDecodedCFType)(HIArchiveRef inDecoder, CFStringRef inKey, CFTypeRef *outCFType);
extern OSStatus (RegisterAppearanceClient)(void);
extern OSStatus (UnregisterAppearanceClient)(void);
extern Boolean (IsAppearanceClient)(const ProcessSerialNumber *process);
extern OSStatus (SetThemePen)(ThemeBrush inBrush, SInt16 inDepth, Boolean inIsColorDevice);
extern OSStatus (SetThemeBackground)(ThemeBrush inBrush, SInt16 inDepth, Boolean inIsColorDevice);
extern OSStatus (SetThemeTextColor)(ThemeTextColor inColor, SInt16 inDepth, Boolean inIsColorDevice);
extern OSStatus (DrawThemeWindowHeader)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemeWindowListViewHeader)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemePlacard)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemeEditTextFrame)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemeListBoxFrame)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemeFocusRect)(const Rect *inRect, Boolean inHasFocus);
extern OSStatus (DrawThemePrimaryGroup)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemeSecondaryGroup)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemeSeparator)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemeModelessDialogFrame)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemeGenericWell)(const Rect *inRect, ThemeDrawState inState, Boolean inFillCenter);
extern OSStatus (DrawThemeFocusRegion)(RgnHandle inRegion, Boolean inHasFocus);
extern Boolean (IsThemeInColor)(SInt16 inDepth, Boolean inIsColorDevice);
extern OSStatus (GetThemeAccentColors)(CTabHandle *outColors);
extern OSStatus (DrawThemeMenuBarBackground)(const Rect *inBounds, ThemeMenuBarState inState, UInt32 inAttributes);
extern OSStatus (DrawThemeMenuTitle)(const Rect *inMenuBarRect, const Rect *inTitleRect, ThemeMenuState inState, UInt32 inAttributes, MenuTitleDrawingUPP inTitleProc, URefCon inTitleData);
extern OSStatus (DrawThemeMenuBackground)(const Rect *inMenuRect, ThemeMenuType inMenuType);
extern OSStatus (GetThemeMenuBackgroundRegion)(const Rect *inMenuRect, ThemeMenuType menuType, RgnHandle region);
extern OSStatus (DrawThemeMenuItem)(const Rect *inMenuRect, const Rect *inItemRect, SInt16 inVirtualMenuTop, SInt16 inVirtualMenuBottom, ThemeMenuState inState, ThemeMenuItemType inItemType, MenuItemDrawingUPP inDrawProc, URefCon inUserData);
extern OSStatus (DrawThemeMenuSeparator)(const Rect *inItemRect);
extern OSStatus (GetTheme)(Collection ioCollection);
extern OSStatus (SetTheme)(Collection ioCollection);
extern OSStatus (IterateThemes)(ThemeIteratorUPP inProc, PRefCon inUserData);
extern OSStatus (DrawThemeTabPane)(const Rect *inRect, ThemeDrawState inState);
extern OSStatus (DrawThemeTab)(const Rect *inRect, ThemeTabStyle inStyle, ThemeTabDirection inDirection, ThemeTabTitleDrawUPP labelProc, URefCon userData);
extern OSStatus (GetThemeTabRegion)(const Rect *inRect, ThemeTabStyle inStyle, ThemeTabDirection inDirection, RgnHandle ioRgn);
extern OSStatus (SetThemeCursor)(ThemeCursor inCursor);
extern OSStatus (SetAnimatedThemeCursor)(ThemeCursor inCursor, UInt32 inAnimationStep);
extern OSStatus (GetThemeScrollBarThumbStyle)(ThemeScrollBarThumbStyle *outStyle);
extern OSStatus (GetThemeScrollBarArrowStyle)(ThemeScrollBarArrowStyle *outStyle);
extern OSStatus (GetThemeCheckBoxStyle)(ThemeCheckBoxStyle *outStyle);
extern OSStatus (UseThemeFont)(ThemeFontID inFontID, ScriptCode inScript);
extern OSStatus (GetThemeFont)(ThemeFontID inFontID, ScriptCode inScript, Str255 outFontName, SInt16 *outFontSize, Style *outStyle);
extern OSStatus (DrawThemeTextBox)(CFStringRef inString, ThemeFontID inFontID, ThemeDrawState inState, Boolean inWrapToWidth, const Rect *inBoundingBox, SInt16 inJust, CGContextRef inContext);
extern OSStatus (TruncateThemeText)(CFMutableStringRef inString, ThemeFontID inFontID, ThemeDrawState inState, SInt16 inPixelWidthLimit, TruncCode inTruncWhere, Boolean *outTruncated);
extern OSStatus (GetThemeTextDimensions)(CFStringRef inString, ThemeFontID inFontID, ThemeDrawState inState, Boolean inWrapToWidth, Point *ioBounds, SInt16 *outBaseline);
extern OSStatus (GetThemeTextShadowOutset)(ThemeFontID inFontID, ThemeDrawState inState, Rect *outOutset);
extern OSStatus (DrawThemeTrack)(const ThemeTrackDrawInfo *drawInfo, RgnHandle rgnGhost, ThemeEraseUPP eraseProc, URefCon eraseData);
extern Boolean (HitTestThemeTrack)(const ThemeTrackDrawInfo *drawInfo, Point mousePoint, AppearancePartCode *partHit);
extern OSStatus (GetThemeTrackBounds)(const ThemeTrackDrawInfo *drawInfo, Rect *bounds);
extern OSStatus (GetThemeTrackThumbRgn)(const ThemeTrackDrawInfo *drawInfo, RgnHandle thumbRgn);
extern OSStatus (GetThemeTrackDragRect)(const ThemeTrackDrawInfo *drawInfo, Rect *dragRect);
extern OSStatus (DrawThemeTrackTickMarks)(const ThemeTrackDrawInfo *drawInfo, ItemCount numTicks, ThemeEraseUPP eraseProc, URefCon eraseData);
extern OSStatus (GetThemeTrackThumbPositionFromOffset)(const ThemeTrackDrawInfo *drawInfo, Point thumbOffset, SInt32 *relativePosition);
extern OSStatus (GetThemeTrackThumbPositionFromRegion)(const ThemeTrackDrawInfo *drawInfo, RgnHandle thumbRgn, SInt32 *relativePosition);
extern OSStatus (GetThemeTrackLiveValue)(const ThemeTrackDrawInfo *drawInfo, SInt32 relativePosition, SInt32 *value);
extern OSStatus (DrawThemeScrollBarArrows)(const Rect *bounds, ThemeTrackEnableState enableState, ThemeTrackPressState pressState, Boolean isHoriz, Rect *trackBounds);
extern OSStatus (GetThemeScrollBarTrackRect)(const Rect *bounds, ThemeTrackEnableState enableState, ThemeTrackPressState pressState, Boolean isHoriz, Rect *trackBounds);
extern Boolean (HitTestThemeScrollBarArrows)(const Rect *scrollBarBounds, ThemeTrackEnableState enableState, ThemeTrackPressState pressState, Boolean isHoriz, Point ptHit, Rect *trackBounds, AppearancePartCode *partcode);
extern OSStatus (GetThemeWindowRegion)(ThemeWindowType flavor, const Rect *contRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes attributes, AppearanceRegionCode winRegion, RgnHandle rgn);
extern OSStatus (DrawThemeWindowFrame)(ThemeWindowType flavor, const Rect *contRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes attributes, WindowTitleDrawingUPP titleProc, URefCon titleData);
extern OSStatus (DrawThemeTitleBarWidget)(ThemeWindowType flavor, const Rect *contRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes attributes, ThemeTitleBarWidget widget);
extern Boolean (GetThemeWindowRegionHit)(ThemeWindowType flavor, const Rect *inContRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes inAttributes, Point inPoint, AppearanceRegionCode *outRegionHit);
extern OSStatus (DrawThemeScrollBarDelimiters)(ThemeWindowType flavor, const Rect *inContRect, ThemeDrawState state, ThemeWindowAttributes attributes);
extern OSStatus (DrawThemeButton)(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inNewInfo, const ThemeButtonDrawInfo *inPrevInfo, ThemeEraseUPP inEraseProc, ThemeButtonDrawUPP inLabelProc, URefCon inUserData);
extern OSStatus (GetThemeButtonRegion)(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inNewInfo, RgnHandle outRegion);
extern OSStatus (GetThemeButtonContentBounds)(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inDrawInfo, Rect *outBounds);
extern OSStatus (GetThemeButtonBackgroundBounds)(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inDrawInfo, Rect *outBounds);
extern OSStatus (PlayThemeSound)(ThemeSoundKind kind);
extern OSStatus (BeginThemeDragSound)(ThemeDragSoundKind kind);
extern OSStatus (EndThemeDragSound)(void);
extern OSStatus (DrawThemeTickMark)(const Rect *bounds, ThemeDrawState state);
extern OSStatus (DrawThemeChasingArrows)(const Rect *bounds, UInt32 theIndex, ThemeDrawState state, ThemeEraseUPP eraseProc, URefCon eraseData);
extern OSStatus (DrawThemePopupArrow)(const Rect *bounds, ThemeArrowOrientation orientation, ThemePopupArrowSize size, ThemeDrawState state, ThemeEraseUPP eraseProc, URefCon eraseData);
extern OSStatus (DrawThemeStandaloneGrowBox)(Point origin, ThemeGrowDirection growDirection, Boolean isSmall, ThemeDrawState state);
extern OSStatus (DrawThemeStandaloneNoGrowBox)(Point origin, ThemeGrowDirection growDirection, Boolean isSmall, ThemeDrawState state);
extern OSStatus (GetThemeStandaloneGrowBoxBounds)(Point origin, ThemeGrowDirection growDirection, Boolean isSmall, Rect *bounds);
extern OSStatus (NormalizeThemeDrawingState)(void);
extern OSStatus (GetThemeDrawingState)(ThemeDrawingState *outState);
extern OSStatus (SetThemeDrawingState)(ThemeDrawingState inState, Boolean inDisposeNow);
extern OSStatus (DisposeThemeDrawingState)(ThemeDrawingState inState);
extern OSStatus (ApplyThemeBackground)(ThemeBackgroundKind inKind, const Rect *bounds, ThemeDrawState inState, SInt16 inDepth, Boolean inColorDev);
extern Boolean (IsValidAppearanceFileType)(OSType fileType);
extern OSStatus (GetThemeBrushAsColor)(ThemeBrush inBrush, SInt16 inDepth, Boolean inColorDev, RGBColor *outColor);
extern OSStatus (GetThemeTextColor)(ThemeTextColor inColor, SInt16 inDepth, Boolean inColorDev, RGBColor *outColor);
extern void (GetMouse)(Point *mouseLoc);
extern Boolean (StillDown)(void);
extern Boolean (WaitMouseUp)(void);
extern UInt32 (KeyTranslate)(const void *transData, UInt16 keycode, UInt32 *state);
extern UInt32 (GetCaretTime)(void);
extern UInt32 (GetDblTime)(void);
extern void (SetEventMask)(EventMask value);
extern Boolean (GetNextEvent)(EventMask eventMask, EventRecord *theEvent);
extern Boolean (WaitNextEvent)(EventMask eventMask, EventRecord *theEvent, UInt32 sleep, RgnHandle mouseRgn);
extern Boolean (EventAvail)(EventMask eventMask, EventRecord *theEvent);
extern OSErr (PostEvent)(EventKind eventNum, UInt32 eventMsg);
extern void (KeyScript)(short code);
extern void (LMSetKeyThresh)(SInt16 value);
extern void (LMSetKeyRepThresh)(SInt16 value);
extern void (LMSetKbdLast)(UInt8 value);
extern void (LMSetKbdType)(UInt8 value);
typedef void (*MenuDefProcPtr)(short, MenuRef, Rect *, Point, short *);
extern MenuDefUPP (NewMenuDefUPP)(MenuDefProcPtr userRoutine);
extern void (DisposeMenuDefUPP)(MenuDefUPP userUPP);
extern void (InvokeMenuDefUPP)(short message, MenuRef theMenu, Rect *menuRect, Point hitPt, short *whichItem, MenuDefUPP userUPP);
extern OSStatus (HIMenuGetContentView)(MenuRef inMenu, ThemeMenuType inMenuType, HIViewRef *outView);
extern OSStatus (HIMenuSetFont)(MenuRef inMenu, MenuItemIndex inItem, CTFontRef inFont);
extern OSStatus (HIMenuCopyFont)(MenuRef inMenu, MenuItemIndex inItem, CTFontRef *outFont);
extern OSStatus (HIMenuSetSelection)(MenuRef inMenu, ThemeMenuType inMenuType, MenuItemIndex inItem);
extern OSStatus (HIMenuCopyParents)(MenuRef inMenu, CFArrayRef *outParents);
extern OSStatus (HIMenuSetAttributedItemText)(MenuRef inMenu, MenuItemIndex inItem, CFAttributedStringRef inText);
extern OSStatus (HIMenuCopyAttributedItemText)(MenuRef inMenu, MenuItemIndex inItem, CFAttributedStringRef *outText);
extern OSStatus (HIMenuSetItemViewClass)(MenuRef inMenu, MenuItemIndex inItem, CFStringRef inClassID, EventRef inInitEvent);
extern OSStatus (HIMenuCopyItemViewClass)(MenuRef inMenu, MenuItemIndex inItem, CFStringRef *outClassID, EventRef *outInitEvent);
extern OSStatus (HIMenuGetItemView)(MenuRef inMenu, MenuItemIndex inItem, ThemeMenuType inMenuType, HIViewRef *outView);
extern Boolean (HIMenuItemViewGetEnclosingMenuItem)(HIViewRef inItemView, MenuRef *outMenu, MenuItemIndex *outItem);
extern OSStatus (HIMenuItemViewCancelMenuTracking)(HIViewRef inItemView, Boolean inImmediate, UInt32 inDismissalReason);
extern OSStatus (CopyMenuItemData)(MenuRef inMenu, MenuItemID inItem, Boolean inIsCommandID, MenuItemDataPtr ioData);
extern OSStatus (SetMenuItemData)(MenuRef inMenu, MenuItemID inItem, Boolean inIsCommandID, const MenuItemDataRec *inData);
extern OSStatus (CreateStandardFontMenu)(MenuRef menu, MenuItemIndex afterItem, MenuID firstHierMenuID, OptionBits options, ItemCount *outHierMenuCount);
extern OSStatus (UpdateStandardFontMenu)(MenuRef menu, ItemCount *outHierMenuCount);
extern OSStatus (GetFontFamilyFromMenuSelection)(MenuRef menu, MenuItemIndex item, FMFontFamily *outFontFamily, FMFontStyle *outStyle);
extern void (DeleteMCEntries)(MenuID menuID, short menuItem);
extern MCTableHandle (GetMCInfo)(void);
extern void (SetMCInfo)(MCTableHandle menuCTbl);
extern void (DisposeMCInfo)(MCTableHandle menuCTbl);
extern void (SetMCEntries)(short numEntries, MCTablePtr menuCEntries);
extern OSStatus (EraseMenuBackground)(MenuRef inMenu, const Rect *inEraseRect, CGContextRef inContext);
extern OSStatus (ScrollMenuImage)(MenuRef inMenu, const Rect *inScrollRect, int inHScroll, int inVScroll, CGContextRef inContext);
extern OSStatus (HIToolbarCreate)(CFStringRef inIdentifier, OptionBits inAttributes, HIToolbarRef *outToolbar);
extern OSStatus (HIToolbarGetAttributes)(HIToolbarRef inToolbar, OptionBits *outAttributes);
extern OSStatus (HIToolbarChangeAttributes)(HIToolbarRef inToolbar, OptionBits inAttrsToSet, OptionBits inAttrsToClear);
extern OSStatus (HIToolbarGetDisplayMode)(HIToolbarRef inToolbar, HIToolbarDisplayMode *outDisplayMode);
extern OSStatus (HIToolbarSetDisplayMode)(HIToolbarRef inToolbar, HIToolbarDisplayMode inDisplayMode);
extern OSStatus (HIToolbarGetDisplaySize)(HIToolbarRef inToolbar, HIToolbarDisplaySize *outSize);
extern OSStatus (HIToolbarSetDisplaySize)(HIToolbarRef inToolbar, HIToolbarDisplaySize inSize);
extern OSStatus (HIToolbarCopyIdentifier)(HIToolbarRef inToolbar, CFStringRef *outIdentifier);
extern OSStatus (HIToolbarSetItemsWithIdentifiers)(HIToolbarRef inToolbar, CFArrayRef inArray);
extern OSStatus (HIToolbarCopyItems)(HIToolbarRef inToolbar, CFArrayRef *outItems);
extern OSStatus (HIToolbarCreateItemWithIdentifier)(HIToolbarRef inToolbar, CFStringRef inIdentifier, CFTypeRef inConfigData, HIToolbarItemRef *outItem);
extern OSStatus (HIToolbarInsertItemAtIndex)(HIToolbarRef inToolbar, HIToolbarItemRef inItem, CFIndex inIndex);
extern OSStatus (HIToolbarAppendItem)(HIToolbarRef inToolbar, HIToolbarItemRef inItem);
extern OSStatus (HIToolbarRemoveItemAtIndex)(HIToolbarRef inToolbar, CFIndex inIndex);
extern OSStatus (HIToolbarSetDelegate)(HIToolbarRef inToolbar, HIObjectRef inDelegate);
extern HIObjectRef (HIToolbarGetDelegate)(HIToolbarRef inToolbar);
extern OSStatus (HIToolbarItemCreate)(CFStringRef inIdentifier, OptionBits inOptions, HIToolbarItemRef *outItem);
extern OSStatus (HIToolbarItemCopyIdentifier)(HIToolbarItemRef inItem, CFStringRef *outIdentifier);
extern OSStatus (HIToolbarItemGetAttributes)(HIToolbarItemRef inItem, OptionBits *outAttributes);
extern OSStatus (HIToolbarItemChangeAttributes)(HIToolbarItemRef inItem, OptionBits inAttrsToSet, OptionBits inAttrsToClear);
extern OSStatus (HIToolbarItemGetAttributesInWindow)(HIToolbarItemRef inItem, WindowRef inWindow, OptionBits *outOverriddenAttributes, OptionBits *outCombinedAttributes);
extern OSStatus (HIToolbarItemChangeAttributesInWindow)(HIToolbarItemRef inItem, WindowRef inWindow, OptionBits inAttrsToSet, OptionBits inAttrsToClear, OptionBits inAttrsToNoLongerOverride);
extern OSStatus (HIToolbarGetSelectedItemInWindow)(HIToolbarRef inToolbar, WindowRef inWindow, HIToolbarItemRef *outItem);
extern OSStatus (HIToolbarItemSetLabel)(HIToolbarItemRef inItem, CFStringRef inLabel);
extern OSStatus (HIToolbarItemCopyLabel)(HIToolbarItemRef inItem, CFStringRef *outLabel);
extern OSStatus (HIToolbarItemSetHelpText)(HIToolbarItemRef inItem, CFStringRef inShortText, CFStringRef inLongText);
extern OSStatus (HIToolbarItemCopyHelpText)(HIToolbarItemRef inItem, CFStringRef *outShortText, CFStringRef *outLongText);
extern OSStatus (HIToolbarItemSetCommandID)(HIToolbarItemRef inItem, MenuCommand inCommandID);
extern OSStatus (HIToolbarItemGetCommandID)(HIToolbarItemRef inItem, MenuCommand *outCommandID);
extern OSStatus (HIToolbarItemSetIconRef)(HIToolbarItemRef inItem, IconRef inIcon);
extern OSStatus (HIToolbarItemCopyIconRef)(HIToolbarItemRef inItem, IconRef *outIcon);
extern OSStatus (HIToolbarItemSetImage)(HIToolbarItemRef inItem, CGImageRef inImage);
extern OSStatus (HIToolbarItemCopyImage)(HIToolbarItemRef inItem, CGImageRef *outImage);
extern OSStatus (HIToolbarItemSetMenu)(HIToolbarItemRef inItem, MenuRef inMenu);
extern OSStatus (HIToolbarItemCopyMenu)(HIToolbarItemRef inItem, MenuRef *outMenu);
extern HIToolbarRef (HIToolbarItemGetToolbar)(HIToolbarItemRef inItem);
extern Boolean (HIToolbarItemIsEnabled)(HIToolbarItemRef inItem);
extern OSStatus (HIToolbarItemSetEnabled)(HIToolbarItemRef inItem, Boolean inEnabled);
extern OSStatus (HIToolbarItemConfigDataChanged)(HIToolbarItemRef inItem);
extern Handle (TEScrapHandle)(void);
extern long (TEGetScrapLength)(void);
extern TEHandle (TENew)(const Rect *destRect, const Rect *viewRect);
extern void (TEDispose)(TEHandle hTE);
extern void (TESetText)(const void *text, long length, TEHandle hTE);
extern CharsHandle (TEGetText)(TEHandle hTE);
extern void (TEIdle)(TEHandle hTE);
extern void (TESetSelect)(long selStart, long selEnd, TEHandle hTE);
extern void (TEActivate)(TEHandle hTE);
extern void (TEDeactivate)(TEHandle hTE);
extern void (TEKey)(CharParameter key, TEHandle hTE);
extern void (TECut)(TEHandle hTE);
extern void (TECopy)(TEHandle hTE);
extern void (TEPaste)(TEHandle hTE);
extern void (TEDelete)(TEHandle hTE);
extern void (TEInsert)(const void *text, long length, TEHandle hTE);
extern void (TESetAlignment)(short just, TEHandle hTE);
extern void (TEUpdate)(const Rect *rUpdate, TEHandle hTE);
extern void (TETextBox)(const void *text, long length, const Rect *box, short just);
extern void (TEScroll)(short dh, short dv, TEHandle hTE);
extern void (TESelView)(TEHandle hTE);
extern void (TEPinScroll)(short dh, short dv, TEHandle hTE);
extern void (TEAutoView)(Boolean fAuto, TEHandle hTE);
extern void (TECalText)(TEHandle hTE);
extern short (TEGetOffset)(Point pt, TEHandle hTE);
extern Point (TEGetPoint)(short offset, TEHandle hTE);
extern void (TEClick)(Point pt, Boolean fExtend, TEHandle h);
extern TEHandle (TEStyleNew)(const Rect *destRect, const Rect *viewRect);
extern void (TESetStyleHandle)(TEStyleHandle theHandle, TEHandle hTE);
extern TEStyleHandle (TEGetStyleHandle)(TEHandle hTE);
extern void (TEGetStyle)(short offset, TextStyle *theStyle, short *lineHeight, short *fontAscent, TEHandle hTE);
extern void (TEStylePaste)(TEHandle hTE);
extern void (TESetStyle)(short mode, const TextStyle *newStyle, Boolean fRedraw, TEHandle hTE);
extern void (TEReplaceStyle)(short mode, const TextStyle *oldStyle, const TextStyle *newStyle, Boolean fRedraw, TEHandle hTE);
extern StScrpHandle (TEGetStyleScrapHandle)(TEHandle hTE);
extern void (TEStyleInsert)(const void *text, long length, StScrpHandle hST, TEHandle hTE);
extern long (TEGetHeight)(long endLine, long startLine, TEHandle hTE);
extern Boolean (TEContinuousStyle)(short *mode, TextStyle *aStyle, TEHandle hTE);
extern void (TEUseStyleScrap)(long rangeStart, long rangeEnd, StScrpHandle newStyles, Boolean fRedraw, TEHandle hTE);
extern void (TECustomHook)(TEIntHook which, UniversalProcPtr *addr, TEHandle hTE);
extern long (TENumStyles)(long rangeStart, long rangeEnd, TEHandle hTE);
extern short (TEFeatureFlag)(short feature, short action, TEHandle hTE);
extern OSErr (TEGetHiliteRgn)(RgnHandle region, TEHandle hTE);
extern void (TESetScrapLength)(long length);
extern OSErr (TEFromScrap)(void);
extern OSErr (TEToScrap)(void);
extern void (TESetClickLoop)(TEClickLoopUPP clikProc, TEHandle hTE);
extern TEDoTextUPP (TEGetDoTextHook)(void);
extern void (TESetDoTextHook)(TEDoTextUPP value);
extern TERecalcUPP (TEGetRecalcHook)(void);
extern void (TESetRecalcHook)(TERecalcUPP value);
extern TEFindWordUPP (TEGetFindWordHook)(void);
extern void (TESetFindWordHook)(TEFindWordUPP value);
extern Handle (TEGetScrapHandle)(void);
extern void (TESetScrapHandle)(Handle value);
extern UInt8 (LMGetWordRedraw)(void);
extern void (LMSetWordRedraw)(UInt8 value);
extern OSErr (SetDragInputProc)(DragRef theDrag, DragInputUPP inputProc, void *dragInputRefCon);
extern OSErr (NewDrag)(DragRef *theDrag);
extern OSErr (DisposeDrag)(DragRef theDrag);
extern OSStatus (NewDragWithPasteboard)(PasteboardRef inPasteboard, DragRef *outDrag);
extern OSStatus (GetDragPasteboard)(DragRef inDrag, PasteboardRef *outPasteboard);
extern OSStatus (SetDragImageWithCGImage)(DragRef inDrag, CGImageRef inCGImage, const HIPoint *inImageOffsetPt, DragImageFlags inImageFlags);
extern OSErr (ChangeDragBehaviors)(DragRef theDrag, DragBehaviors inBehaviorsToSet, DragBehaviors inBehaviorsToClear);
extern OSErr (TrackDrag)(DragRef theDrag, const EventRecord *theEvent, RgnHandle theRegion);
extern OSErr (GetDragAttributes)(DragRef theDrag, DragAttributes *flags);
extern OSErr (GetDragMouse)(DragRef theDrag, Point *mouse, Point *globalPinnedMouse);
extern OSErr (SetDragMouse)(DragRef theDrag, Point globalPinnedMouse);
extern OSErr (GetDragOrigin)(DragRef theDrag, Point *globalInitialMouse);
extern OSErr (GetDragModifiers)(DragRef theDrag, SInt16 *modifiers, SInt16 *mouseDownModifiers, SInt16 *mouseUpModifiers);
extern OSErr (GetDragItemBounds)(DragRef theDrag, DragItemRef theItemRef, Rect *itemBounds);
extern OSErr (SetDragItemBounds)(DragRef theDrag, DragItemRef theItemRef, const Rect *itemBounds);
extern OSStatus (GetDragAllowableActions)(DragRef theDrag, DragActions *outActions);
extern OSStatus (SetDragAllowableActions)(DragRef theDrag, DragActions inActions, Boolean isLocal);
extern OSStatus (GetDragDropAction)(DragRef theDrag, DragActions *outAction);
extern OSStatus (SetDragDropAction)(DragRef theDrag, DragActions inAction);
extern Boolean (WaitMouseMoved)(Point initialGlobalMouse);
extern OSStatus (GetStandardDropLocation)(DragRef theDrag, StandardDropLocation *outDropLocation);
extern OSStatus (SetStandardDropLocation)(DragRef theDrag, StandardDropLocation dropLocation);
extern OSErr (ZoomRects)(const Rect *fromRect, const Rect *toRect, SInt16 zoomSteps, ZoomAcceleration acceleration);
extern OSErr (ZoomRegion)(RgnHandle region, Point zoomDistance, SInt16 zoomSteps, ZoomAcceleration acceleration);
extern OSErr (SetDragImage)(DragRef inDrag, PixMapHandle inImagePixMap, RgnHandle inImageRgn, Point inImageOffsetPt, DragImageFlags inImageFlags);
extern OSErr (AddDragItemFlavor)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, const void *dataPtr, Size dataSize, FlavorFlags theFlags);
extern OSErr (SetDragItemFlavorData)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, const void *dataPtr, Size dataSize, UInt32 dataOffset);
extern OSErr (InstallTrackingHandler)(DragTrackingHandlerUPP trackingHandler, WindowRef theWindow, void *handlerRefCon);
extern OSErr (InstallReceiveHandler)(DragReceiveHandlerUPP receiveHandler, WindowRef theWindow, void *handlerRefCon);
extern OSErr (RemoveTrackingHandler)(DragTrackingHandlerUPP trackingHandler, WindowRef theWindow);
extern OSErr (RemoveReceiveHandler)(DragReceiveHandlerUPP receiveHandler, WindowRef theWindow);
extern OSErr (SetDragSendProc)(DragRef theDrag, DragSendDataUPP sendProc, void *dragSendRefCon);
extern OSErr (SetDragDrawingProc)(DragRef theDrag, DragDrawingUPP drawingProc, void *dragDrawingRefCon);
extern OSErr (CountDragItems)(DragRef theDrag, UInt16 *numItems);
extern OSErr (GetDragItemReferenceNumber)(DragRef theDrag, UInt16 theIndex, DragItemRef *theItemRef);
extern OSErr (CountDragItemFlavors)(DragRef theDrag, DragItemRef theItemRef, UInt16 *numFlavors);
extern OSErr (GetFlavorType)(DragRef theDrag, DragItemRef theItemRef, UInt16 theIndex, FlavorType *theType);
extern OSErr (GetFlavorFlags)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, FlavorFlags *theFlags);
extern OSErr (GetFlavorDataSize)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, Size *dataSize);
extern OSErr (GetFlavorData)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, void *dataPtr, Size *dataSize, UInt32 dataOffset);
extern OSErr (GetDropLocation)(DragRef theDrag, AEDesc *dropLocation);
extern OSErr (SetDropLocation)(DragRef theDrag, const AEDesc *dropLocation);
extern OSErr (ShowDragHilite)(DragRef theDrag, RgnHandle hiliteFrame, Boolean inside);
extern OSErr (HideDragHilite)(DragRef theDrag);
extern OSErr (DragPreScroll)(DragRef theDrag, SInt16 dH, SInt16 dV);
extern OSErr (DragPostScroll)(DragRef theDrag);
extern OSErr (UpdateDragHilite)(DragRef theDrag, RgnHandle updateRgn);
extern OSErr (GetDragHiliteColor)(WindowRef window, RGBColor *color);
enum {
    drawCntl = 0,
    testCntl = 1,
    calcCRgns = 2,
    initCntl = 3,
    dispCntl = 4,
    posCntl = 5,
    thumbCntl = 6,
    dragCntl = 7,
    autoTrack = 8,
    calcCntlRgn = 10,
    calcThumbRgn = 11,
    drawThumbOutline = 12,
    kControlMsgDrawGhost = 13,
    kControlMsgCalcBestRect = 14,
    kControlMsgHandleTracking = 15,
    kControlMsgFocus = 16,
    kControlMsgKeyDown = 17,
    kControlMsgIdle = 18,
    kControlMsgGetFeatures = 19,
    kControlMsgSetData = 20,
    kControlMsgGetData = 21,
    kControlMsgActivate = 22,
    kControlMsgSetUpBackground = 23,
    kControlMsgCalcValueFromPos = 26,
    kControlMsgTestNewMsgSupport = 27,
    kControlMsgSubValueChanged = 25,
    kControlMsgSubControlAdded = 28,
    kControlMsgSubControlRemoved = 29,
    kControlMsgApplyTextColor = 30,
    kControlMsgGetRegion = 31,
    kControlMsgFlatten = 32,
    kControlMsgSetCursor = 33,
    kControlMsgDragEnter = 38,
    kControlMsgDragLeave = 39,
    kControlMsgDragWithin = 40,
    kControlMsgDragReceive = 41,
    kControlMsgDisplayDebugInfo = 46,
    kControlMsgContextualMenuClick = 47,
    kControlMsgGetClickActivation = 48,
};
typedef SInt16 ControlDefProcMessage;
enum {
    kDragControlEntireControl = 0,
    kDragControlIndicator = 1,
};
enum {
    kControlSupportsNewMessages = ' ok ',
};
#pragma pack(push, 2)
struct ControlTrackingRec {
    Point startPt;
    EventModifiers modifiers;
    ControlActionUPP action;
};
#pragma pack(pop)
typedef struct ControlTrackingRec ControlTrackingRec;
typedef ControlTrackingRec *ControlTrackingPtr;
struct ControlKeyDownRec {
    EventModifiers modifiers;
    SInt16 keyCode;
    SInt16 charCode;
};
typedef struct ControlKeyDownRec ControlKeyDownRec;
typedef ControlKeyDownRec *ControlKeyDownPtr;
#pragma pack(push, 2)
struct ControlDataAccessRec {
    ResType tag;
    ResType part;
    Size size;
    Ptr dataPtr;
};
#pragma pack(pop)
typedef struct ControlDataAccessRec ControlDataAccessRec;
typedef ControlDataAccessRec *ControlDataAccessPtr;
struct ControlCalcSizeRec {
    SInt16 height;
    SInt16 width;
    SInt16 baseLine;
};
typedef struct ControlCalcSizeRec ControlCalcSizeRec;
typedef ControlCalcSizeRec *ControlCalcSizePtr;
struct ControlBackgroundRec {
    SInt16 depth;
    Boolean colorDevice;
};
typedef struct ControlBackgroundRec ControlBackgroundRec;
typedef ControlBackgroundRec *ControlBackgroundPtr;
struct ControlApplyTextColorRec {
    SInt16 depth;
    Boolean colorDevice;
    Boolean active;
};
typedef struct ControlApplyTextColorRec ControlApplyTextColorRec;
typedef ControlApplyTextColorRec *ControlApplyTextColorPtr;
#pragma pack(push, 2)
struct ControlGetRegionRec {
    RgnHandle region;
    ControlPartCode part;
};
#pragma pack(pop)
typedef struct ControlGetRegionRec ControlGetRegionRec;
typedef ControlGetRegionRec *ControlGetRegionPtr;
struct ControlSetCursorRec {
    Point localPoint;
    EventModifiers modifiers;
    Boolean cursorWasSet;
};
typedef struct ControlSetCursorRec ControlSetCursorRec;
typedef ControlSetCursorRec *ControlSetCursorPtr;
struct ControlContextualMenuClickRec {
    Point localPoint;
    Boolean menuDisplayed;
};
typedef struct ControlContextualMenuClickRec ControlContextualMenuClickRec;
typedef ControlContextualMenuClickRec *ControlContextualMenuClickPtr;
#pragma pack(push, 2)
struct ControlClickActivationRec {
    Point localPoint;
    EventModifiers modifiers;
    ClickActivationResult result;
};
#pragma pack(pop)
typedef struct ControlClickActivationRec ControlClickActivationRec;
typedef ControlClickActivationRec *ControlClickActivationPtr;
typedef SInt32 (*ControlDefProcPtr)(SInt16, ControlRef, ControlDefProcMessage, SInt32);
typedef ControlDefProcPtr ControlDefUPP;
extern ControlDefUPP (NewControlDefUPP)(ControlDefProcPtr userRoutine);
extern void (DisposeControlDefUPP)(ControlDefUPP userUPP);
extern SInt32 (InvokeControlDefUPP)(SInt16 varCode, ControlRef theControl, ControlDefProcMessage message, SInt32 param, ControlDefUPP userUPP);
enum {
    kControlDefProcPtr = 0,
    kControlDefObjectClass = 1,
};
typedef UInt32 ControlDefType;
#pragma pack(push, 2)
struct ControlDefSpec {
    ControlDefType defType;
    union {
        ControlDefUPP defProc;
        void *classRef;
    } u;
};
#pragma pack(pop)
typedef struct ControlDefSpec ControlDefSpec;
extern OSStatus (CreateCustomControl)(WindowRef owningWindow, const Rect *contBounds, const ControlDefSpec *def, Collection initData, ControlRef *outControl);
extern ControlRef (NewControl)(WindowRef owningWindow, const Rect *boundsRect, ConstStr255Param controlTitle, Boolean initiallyVisible, SInt16 initialValue, SInt16 minimumValue, SInt16 maximumValue, SInt16 procID, SRefCon controlReference);
extern ControlRef (GetNewControl)(SInt16 resourceID, WindowRef owningWindow);
extern void (DisposeControl)(ControlRef theControl);
extern void (KillControls)(WindowRef theWindow);
typedef OSStatus (*ControlCNTLToCollectionProcPtr)(const Rect *, SInt16, Boolean, SInt16, SInt16, SInt16, SRefCon, ConstStr255Param, Collection);
typedef ControlCNTLToCollectionProcPtr ControlCNTLToCollectionUPP;
extern ControlCNTLToCollectionUPP (NewControlCNTLToCollectionUPP)(ControlCNTLToCollectionProcPtr userRoutine);
extern void (DisposeControlCNTLToCollectionUPP)(ControlCNTLToCollectionUPP userUPP);
extern OSStatus (InvokeControlCNTLToCollectionUPP)(const Rect *bounds, SInt16 value, Boolean visible, SInt16 max, SInt16 min, SInt16 procID, SRefCon refCon, ConstStr255Param title, Collection collection, ControlCNTLToCollectionUPP userUPP);
extern OSStatus (RegisterControlDefinition)(SInt16 inCDEFResID, const ControlDefSpec *inControlDef, ControlCNTLToCollectionUPP inConversionProc);
extern void (HiliteControl)(ControlRef theControl, ControlPartCode hiliteState);
extern void (ShowControl)(ControlRef theControl);
extern void (HideControl)(ControlRef theControl);
extern Boolean (IsControlActive)(ControlRef inControl);
extern Boolean (IsControlVisible)(ControlRef inControl);
extern OSErr (ActivateControl)(ControlRef inControl);
extern OSErr (DeactivateControl)(ControlRef inControl);
extern OSErr (SetControlVisibility)(ControlRef inControl, Boolean inIsVisible, Boolean inDoDraw);
extern Boolean (IsControlEnabled)(ControlRef inControl);
extern OSStatus (EnableControl)(ControlRef inControl);
extern OSStatus (DisableControl)(ControlRef inControl);
extern void (DrawControls)(WindowRef theWindow);
extern void (Draw1Control)(ControlRef theControl);
extern void (UpdateControls)(WindowRef inWindow, RgnHandle inUpdateRegion);
extern OSErr (GetBestControlRect)(ControlRef inControl, Rect *outRect, SInt16 *outBaseLineOffset);
extern OSErr (SetControlFontStyle)(ControlRef inControl, const ControlFontStyleRec *inStyle);
extern void (DrawControlInCurrentPort)(ControlRef inControl);
extern OSErr (SetUpControlBackground)(ControlRef inControl, SInt16 inDepth, Boolean inIsColorDevice);
extern OSErr (SetUpControlTextColor)(ControlRef inControl, SInt16 inDepth, Boolean inIsColorDevice);
typedef OSStatus (*ControlColorProcPtr)(ControlRef, SInt16, SInt16, Boolean);
typedef ControlColorProcPtr ControlColorUPP;
extern ControlColorUPP (NewControlColorUPP)(ControlColorProcPtr userRoutine);
extern void (DisposeControlColorUPP)(ControlColorUPP userUPP);
extern OSStatus (InvokeControlColorUPP)(ControlRef inControl, SInt16 inMessage, SInt16 inDrawDepth, Boolean inDrawInColor, ControlColorUPP userUPP);
extern OSStatus (SetControlColorProc)(ControlRef inControl, ControlColorUPP inProc);
extern ControlPartCode (TrackControl)(ControlRef theControl, Point startPoint, ControlActionUPP actionProc);
extern void (DragControl)(ControlRef theControl, Point startPoint, const Rect *limitRect, const Rect *slopRect, DragConstraint axis);
extern ControlPartCode (TestControl)(ControlRef theControl, Point testPoint);
extern ControlPartCode (FindControl)(Point testPoint, WindowRef theWindow, ControlRef *theControl);
extern ControlRef (FindControlUnderMouse)(Point inWhere, WindowRef inWindow, ControlPartCode *outPart);
extern ControlPartCode (HandleControlClick)(ControlRef inControl, Point inWhere, EventModifiers inModifiers, ControlActionUPP inAction);
extern OSStatus (HandleControlContextualMenuClick)(ControlRef inControl, Point inWhere, Boolean *menuDisplayed);
extern OSStatus (GetControlClickActivation)(ControlRef inControl, Point inWhere, EventModifiers inModifiers, ClickActivationResult *outResult);
extern ControlPartCode (HandleControlKey)(ControlRef inControl, SInt16 inKeyCode, SInt16 inCharCode, EventModifiers inModifiers);
extern OSStatus (HandleControlSetCursor)(ControlRef control, Point localPoint, EventModifiers modifiers, Boolean *cursorWasSet);
extern void (MoveControl)(ControlRef theControl, SInt16 h, SInt16 v);
extern void (SizeControl)(ControlRef theControl, SInt16 w, SInt16 h);
extern void (SetControlTitle)(ControlRef theControl, ConstStr255Param title);
extern void (GetControlTitle)(ControlRef theControl, Str255 title);
extern OSStatus (SetControlTitleWithCFString)(ControlRef inControl, CFStringRef inString);
extern OSStatus (CopyControlTitleAsCFString)(ControlRef inControl, CFStringRef *outString);
extern SInt16 (GetControlValue)(ControlRef theControl);
extern void (SetControlValue)(ControlRef theControl, SInt16 newValue);
extern SInt16 (GetControlMinimum)(ControlRef theControl);
extern void (SetControlMinimum)(ControlRef theControl, SInt16 newMinimum);
extern SInt16 (GetControlMaximum)(ControlRef theControl);
extern void (SetControlMaximum)(ControlRef theControl, SInt16 newMaximum);
extern SInt32 (GetControlViewSize)(ControlRef theControl);
extern void (SetControlViewSize)(ControlRef theControl, SInt32 newViewSize);
extern SInt32 (GetControl32BitValue)(ControlRef theControl);
extern void (SetControl32BitValue)(ControlRef theControl, SInt32 newValue);
extern SInt32 (GetControl32BitMaximum)(ControlRef theControl);
extern void (SetControl32BitMaximum)(ControlRef theControl, SInt32 newMaximum);
extern SInt32 (GetControl32BitMinimum)(ControlRef theControl);
extern void (SetControl32BitMinimum)(ControlRef theControl, SInt32 newMinimum);
extern Boolean (IsValidControlHandle)(ControlRef theControl);
extern OSStatus (SetControlID)(ControlRef inControl, const ControlID *inID);
extern OSStatus (GetControlID)(ControlRef inControl, ControlID *outID);
extern OSStatus (GetControlByID)(WindowRef inWindow, const ControlID *inID, ControlRef *outControl);
extern OSStatus (SetControlCommandID)(ControlRef inControl, UInt32 inCommandID);
extern OSStatus (GetControlCommandID)(ControlRef inControl, UInt32 *outCommandID);
extern OSStatus (GetControlKind)(ControlRef inControl, ControlKind *outControlKind);
extern OSStatus (GetControlProperty)(ControlRef control, OSType propertyCreator, OSType propertyTag, ByteCount bufferSize, ByteCount *actualSize, void *propertyBuffer);
extern OSStatus (GetControlPropertySize)(ControlRef control, OSType propertyCreator, OSType propertyTag, ByteCount *size);
extern OSStatus (SetControlProperty)(ControlRef control, OSType propertyCreator, OSType propertyTag, ByteCount propertySize, const void *propertyData);
extern OSStatus (RemoveControlProperty)(ControlRef control, OSType propertyCreator, OSType propertyTag);
extern OSStatus (GetControlPropertyAttributes)(ControlRef control, OSType propertyCreator, OSType propertyTag, OptionBits *attributes);
extern OSStatus (ChangeControlPropertyAttributes)(ControlRef control, OSType propertyCreator, OSType propertyTag, OptionBits attributesToSet, OptionBits attributesToClear);
extern OSStatus (GetControlRegion)(ControlRef inControl, ControlPartCode inPart, RgnHandle outRegion);
extern ControlVariant (GetControlVariant)(ControlRef theControl);
extern void (SetControlAction)(ControlRef theControl, ControlActionUPP actionProc);
extern ControlActionUPP (GetControlAction)(ControlRef theControl);
extern void (SetControlReference)(ControlRef theControl, SRefCon data);
extern SRefCon (GetControlReference)(ControlRef theControl);
extern SInt32 (SendControlMessage)(ControlRef inControl, SInt16 inMessage, void *inParam);
extern OSErr (CreateRootControl)(WindowRef inWindow, ControlRef *outControl);
extern OSErr (GetRootControl)(WindowRef inWindow, ControlRef *outControl);
extern OSErr (EmbedControl)(ControlRef inControl, ControlRef inContainer);
extern OSErr (AutoEmbedControl)(ControlRef inControl, WindowRef inWindow);
extern OSErr (GetSuperControl)(ControlRef inControl, ControlRef *outParent);
extern OSErr (CountSubControls)(ControlRef inControl, UInt16 *outNumChildren);
extern OSErr (GetIndexedSubControl)(ControlRef inControl, UInt16 inIndex, ControlRef *outSubControl);
extern OSErr (SetControlSupervisor)(ControlRef inControl, ControlRef inBoss);
extern OSErr (GetKeyboardFocus)(WindowRef inWindow, ControlRef *outControl);
extern OSErr (SetKeyboardFocus)(WindowRef inWindow, ControlRef inControl, ControlFocusPart inPart);
extern OSErr (AdvanceKeyboardFocus)(WindowRef inWindow);
extern OSErr (ReverseKeyboardFocus)(WindowRef inWindow);
extern OSErr (ClearKeyboardFocus)(WindowRef inWindow);
extern OSErr (GetControlFeatures)(ControlRef inControl, UInt32 *outFeatures);
extern OSErr (SetControlData)(ControlRef inControl, ControlPartCode inPart, ResType inTagName, Size inSize, const void *inData);
extern OSErr (GetControlData)(ControlRef inControl, ControlPartCode inPart, ResType inTagName, Size inBufferSize, void *inBuffer, Size *outActualSize);
extern OSErr (GetControlDataSize)(ControlRef inControl, ControlPartCode inPart, ResType inTagName, Size *outMaxSize);
extern OSStatus (HandleControlDragTracking)(ControlRef inControl, DragTrackingMessage inMessage, DragReference inDrag, Boolean *outLikesDrag);
extern OSStatus (HandleControlDragReceive)(ControlRef inControl, DragReference inDrag);
extern OSStatus (SetControlDragTrackingEnabled)(ControlRef inControl, Boolean inTracks);
extern OSStatus (IsControlDragTrackingEnabled)(ControlRef inControl, Boolean *outTracks);
extern OSStatus (SetAutomaticControlDragTrackingEnabledForWindow)(WindowRef inWindow, Boolean inTracks);
extern OSStatus (IsAutomaticControlDragTrackingEnabledForWindow)(WindowRef inWindow, Boolean *outTracks);
extern Rect *(GetControlBounds)(ControlRef control, Rect *bounds);
extern Boolean (IsControlHilited)(ControlRef control);
extern UInt16 (GetControlHilite)(ControlRef control);
extern WindowRef (GetControlOwner)(ControlRef control);
extern Handle (GetControlDataHandle)(ControlRef control);
extern MenuRef (GetControlPopupMenuHandle)(ControlRef control);
extern short (GetControlPopupMenuID)(ControlRef control);
extern void (SetControlDataHandle)(ControlRef control, Handle dataHandle);
extern void (SetControlBounds)(ControlRef control, const Rect *bounds);
extern void (SetControlPopupMenuHandle)(ControlRef control, MenuRef popupMenu);
extern void (SetControlPopupMenuID)(ControlRef control, short menuID);
extern void (IdleControls)(WindowRef inWindow);
typedef long (*WindowDefProcPtr)(short, WindowRef, short, long);
extern WindowDefUPP (NewWindowDefUPP)(WindowDefProcPtr userRoutine);
extern void (DisposeWindowDefUPP)(WindowDefUPP userUPP);
extern long (InvokeWindowDefUPP)(short varCode, WindowRef window, short message, long param, WindowDefUPP userUPP);
extern OSStatus (HIWindowCreate)(WindowClass inClass, const int *inAttributes, const WindowDefSpec *inDefSpec, HICoordinateSpace inSpace, const HIRect *inBounds, WindowRef *outWindow);
extern OSStatus (CreateNewWindow)(WindowClass windowClass, WindowAttributes attributes, const Rect *contentBounds, WindowRef *outWindow);
extern void (DisposeWindow)(WindowRef window);
extern OSStatus (CreateCustomWindow)(const WindowDefSpec *def, WindowClass windowClass, WindowAttributes attributes, const Rect *contentBounds, WindowRef *outWindow);
extern OSStatus (ReshapeCustomWindow)(WindowRef window);
extern OSStatus (RegisterWindowDefinition)(SInt16 inResID, const WindowDefSpec *inDefSpec);
extern OSStatus (GetWindowWidgetHilite)(WindowRef inWindow, WindowDefPartCode *outHilite);
extern Boolean (IsValidWindowClass)(WindowClass inClass);
extern Boolean (HIWindowTestAttribute)(WindowRef inWindow, int inAttr);
extern OSStatus (HIWindowChangeAttributes)(WindowRef inWindow, const int *inAttrToSet, const int *inAttrToClear);
extern Boolean (HIWindowIsAttributeAvailable)(WindowClass inClass, int inAttr);
extern WindowAttributes (GetAvailableWindowAttributes)(WindowClass inClass);
extern OSStatus (GetWindowClass)(WindowRef window, WindowClass *outClass);
extern OSStatus (GetWindowAttributes)(WindowRef window, WindowAttributes *outAttributes);
extern OSStatus (ChangeWindowAttributes)(WindowRef window, WindowAttributes setTheseAttributes, WindowAttributes clearTheseAttributes);
extern OSStatus (HIWindowChangeClass)(WindowRef inWindow, WindowClass inWindowClass);
extern CGWindowID (HIWindowGetCGWindowID)(WindowRef inWindow);
extern WindowRef (HIWindowFromCGWindowID)(CGWindowID inWindowID);
extern OSStatus (HIWindowFlush)(WindowRef inWindow);
extern OSStatus (HIWindowSetBackingLocation)(WindowRef inWindow, HIWindowBackingLocation inLocation);
extern HIWindowBackingLocation (HIWindowGetBackingLocation)(WindowRef inWindow, HIWindowBackingLocation *outPreferredLocation);
extern OSStatus (HIWindowSetSharingType)(WindowRef inWindow, HIWindowSharingType inType);
extern HIWindowSharingType (HIWindowGetSharingType)(WindowRef inWindow);
extern OSStatus (SetWindowModality)(WindowRef inWindow, WindowModality inModalKind, WindowRef inUnavailableWindow);
extern OSStatus (GetWindowModality)(WindowRef inWindow, WindowModality *outModalKind, WindowRef *outUnavailableWindow);
extern Boolean (HIWindowIsDocumentModalTarget)(WindowRef inWindow, WindowRef *outOwner);
extern OSStatus (ShowFloatingWindows)(void);
extern OSStatus (HideFloatingWindows)(void);
extern Boolean (AreFloatingWindowsVisible)(void);
extern OSStatus (CreateWindowGroup)(WindowGroupAttributes inAttributes, WindowGroupRef *outGroup);
extern OSStatus (RetainWindowGroup)(WindowGroupRef inGroup);
extern OSStatus (ReleaseWindowGroup)(WindowGroupRef inGroup);
extern ItemCount (GetWindowGroupRetainCount)(WindowGroupRef inGroup);
extern WindowGroupRef (GetWindowGroupOfClass)(WindowClass windowClass);
extern OSStatus (SetWindowGroupName)(WindowGroupRef inGroup, CFStringRef inName);
extern OSStatus (CopyWindowGroupName)(WindowGroupRef inGroup, CFStringRef *outName);
extern OSStatus (GetWindowGroupAttributes)(WindowGroupRef inGroup, WindowGroupAttributes *outAttributes);
extern OSStatus (ChangeWindowGroupAttributes)(WindowGroupRef inGroup, WindowGroupAttributes setTheseAttributes, WindowGroupAttributes clearTheseAttributes);
extern OSStatus (SetWindowGroupLevel)(WindowGroupRef inGroup, SInt32 inLevel);
extern OSStatus (GetWindowGroupLevel)(WindowGroupRef inGroup, SInt32 *outLevel);
extern OSStatus (SetWindowGroupLevelOfType)(WindowGroupRef inGroup, UInt32 inLevelType, CGWindowLevel inLevel);
extern OSStatus (GetWindowGroupLevelOfType)(WindowGroupRef inGroup, UInt32 inLevelType, CGWindowLevel *outLevel);
extern OSStatus (SendWindowGroupBehind)(WindowGroupRef inGroup, WindowGroupRef behindGroup);
extern WindowGroupRef (GetWindowGroup)(WindowRef inWindow);
extern OSStatus (SetWindowGroup)(WindowRef inWindow, WindowGroupRef inNewGroup);
extern Boolean (IsWindowContainedInGroup)(WindowRef inWindow, WindowGroupRef inGroup);
extern WindowGroupRef (GetWindowGroupParent)(WindowGroupRef inGroup);
extern OSStatus (SetWindowGroupParent)(WindowGroupRef inGroup, WindowGroupRef inNewGroup);
extern WindowGroupRef (GetWindowGroupSibling)(WindowGroupRef inGroup, Boolean inNextGroup);
extern WindowRef (GetWindowGroupOwner)(WindowGroupRef inGroup);
extern OSStatus (SetWindowGroupOwner)(WindowGroupRef inGroup, WindowRef inWindow);
extern ItemCount (CountWindowGroupContents)(WindowGroupRef inGroup, WindowGroupContentOptions inOptions);
extern OSStatus (GetWindowGroupContents)(WindowGroupRef inGroup, WindowGroupContentOptions inOptions, ItemCount inAllowedItems, ItemCount *outNumItems, void **outItems);
extern OSStatus (GetIndexedWindow)(WindowGroupRef inGroup, ItemCount inIndex, WindowGroupContentOptions inOptions, WindowRef *outWindow);
extern OSStatus (GetWindowIndex)(WindowRef inWindow, WindowGroupRef inStartGroup, WindowGroupContentOptions inOptions, ItemCount *outIndex);
extern WindowRef (ActiveNonFloatingWindow)(void);
extern Boolean (IsWindowActive)(WindowRef inWindow);
extern OSStatus (ActivateWindow)(WindowRef inWindow, Boolean inActivate);
extern OSStatus (GetWindowActivationScope)(WindowRef inWindow, WindowActivationScope *outScope);
extern OSStatus (SetWindowActivationScope)(WindowRef inWindow, WindowActivationScope inScope);
extern OSStatus (SetUserFocusWindow)(WindowRef inWindow);
extern WindowRef (GetUserFocusWindow)(void);
extern Boolean (HIWindowShowsFocus)(WindowRef inWindow);
extern OSStatus (SetWindowDefaultButton)(WindowRef inWindow, ControlRef inControl);
extern OSStatus (SetWindowCancelButton)(WindowRef inWindow, ControlRef inControl);
extern OSStatus (GetWindowDefaultButton)(WindowRef inWindow, ControlRef *outControl);
extern OSStatus (GetWindowCancelButton)(WindowRef inWindow, ControlRef *outControl);
extern OSStatus (SetThemeWindowBackground)(WindowRef inWindow, ThemeBrush inBrush, Boolean inUpdate);
extern OSStatus (HIWindowGetThemeBackground)(WindowRef inWindow, ThemeBrush *outThemeBrush);
extern OSStatus (SetThemeTextColorForWindow)(WindowRef inWindow, Boolean inActive, SInt16 inDepth, Boolean inColorDev);
extern OSStatus (SetWindowContentColor)(WindowRef window, const RGBColor *color);
extern OSStatus (GetWindowContentColor)(WindowRef window, RGBColor *color);
extern OSStatus (GetWindowContentPattern)(WindowRef window, PixPatHandle outPixPat);
extern OSStatus (SetWindowContentPattern)(WindowRef window, PixPatHandle pixPat);
extern OSStatus (HIWindowSetColorSpace)(WindowRef inWindow, CGColorSpaceRef inColorSpace);
extern CGColorSpaceRef (HIWindowCopyColorSpace)(WindowRef inWindow);
extern OSStatus (HIWindowSetDepth)(WindowRef inWindow, HIWindowDepth inDepth);
extern HIWindowDepth (HIWindowGetDepth)(WindowRef inWindow);
extern OSStatus (ScrollWindowRect)(WindowRef inWindow, const Rect *inScrollRect, SInt16 inHPixels, SInt16 inVPixels, ScrollWindowOptions inOptions, RgnHandle outExposedRgn);
extern OSStatus (ScrollWindowRegion)(WindowRef inWindow, RgnHandle inScrollRgn, SInt16 inHPixels, SInt16 inVPixels, ScrollWindowOptions inOptions, RgnHandle outExposedRgn);
extern OSStatus (HIWindowFindAtLocation)(const HIPoint *inLocation, HICoordinateSpace inSpace, WindowRef inStartWindow, OptionBits inOptions, WindowRef *outWindow, WindowPartCode *outWindowPart, HIPoint *outWindowLocation);
extern WindowPartCode (FindWindow)(Point thePoint, WindowRef *window);
extern void (BringToFront)(WindowRef window);
extern void (SendBehind)(WindowRef window, WindowRef behindWindow);
extern void (SelectWindow)(WindowRef window);
extern WindowRef (FrontNonFloatingWindow)(void);
extern WindowRef (GetNextWindowOfClass)(WindowRef inWindow, WindowClass inWindowClass, Boolean mustBeVisible);
extern WindowRef (GetFrontWindowOfClass)(WindowClass inWindowClass, Boolean mustBeVisible);
extern OSStatus (FindWindowOfClass)(const Point *where, WindowClass inWindowClass, WindowRef *outWindow, WindowPartCode *outWindowPart);
extern OSStatus (CreateStandardWindowMenu)(OptionBits inOptions, MenuRef *outMenu);
extern OSStatus (SetWindowAlternateTitle)(WindowRef inWindow, CFStringRef inTitle);
extern OSStatus (CopyWindowAlternateTitle)(WindowRef inWindow, CFStringRef *outTitle);
extern Boolean (IsValidWindowPtr)(WindowRef possibleWindow);
extern void (HiliteWindow)(WindowRef window, Boolean fHilite);
extern void (SetWRefCon)(WindowRef window, SRefCon data);
extern SRefCon (GetWRefCon)(WindowRef window);
extern OSStatus (GetWindowFeatures)(WindowRef window, UInt32 *outFeatures);
extern OSStatus (HIWindowCopyShape)(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, HIShapeRef *outShape);
extern OSStatus (GetWindowRegion)(WindowRef window, WindowRegionCode inRegionCode, RgnHandle ioWinRgn);
extern OSStatus (GetWindowStructureWidths)(WindowRef inWindow, Rect *outRect);
extern OSStatus (HIWindowChangeFeatures)(WindowRef inWindow, UInt64 inSetThese, UInt64 inClearThese);
extern void (BeginUpdate)(WindowRef window);
extern void (EndUpdate)(WindowRef window);
extern OSStatus (InvalWindowRgn)(WindowRef window, RgnHandle region);
extern OSStatus (InvalWindowRect)(WindowRef window, const Rect *bounds);
extern OSStatus (ValidWindowRgn)(WindowRef window, RgnHandle region);
extern OSStatus (ValidWindowRect)(WindowRef window, const Rect *bounds);
extern OSStatus (SetWindowTitleWithCFString)(WindowRef inWindow, CFStringRef inString);
extern OSStatus (CopyWindowTitleAsCFString)(WindowRef inWindow, CFStringRef *outString);
extern OSStatus (HIWindowSetProxyFSRef)(WindowRef window, const FSRef *inRef);
extern OSStatus (HIWindowGetProxyFSRef)(WindowRef window, FSRef *outRef);
extern OSStatus (SetWindowProxyAlias)(WindowRef inWindow, AliasHandle inAlias);
extern OSStatus (GetWindowProxyAlias)(WindowRef window, AliasHandle *alias);
extern OSStatus (SetWindowProxyCreatorAndType)(WindowRef window, OSType fileCreator, OSType fileType, SInt16 vRefNum);
extern OSStatus (GetWindowProxyIcon)(WindowRef window, IconRef *outIcon);
extern OSStatus (SetWindowProxyIcon)(WindowRef window, IconRef icon);
extern OSStatus (RemoveWindowProxy)(WindowRef window);
extern OSStatus (BeginWindowProxyDrag)(WindowRef window, DragRef *outNewDrag, RgnHandle outDragOutlineRgn);
extern OSStatus (EndWindowProxyDrag)(WindowRef window, DragRef theDrag);
extern OSStatus (HIWindowTrackProxyDrag)(WindowRef inWindow, EventRef inEvent, DragRef inDrag);
extern OSStatus (TrackWindowProxyFromExistingDrag)(WindowRef window, Point startPt, DragRef drag, RgnHandle inDragOutlineRgn);
extern OSStatus (TrackWindowProxyDrag)(WindowRef window, Point startPt);
extern Boolean (IsWindowModified)(WindowRef window);
extern OSStatus (SetWindowModified)(WindowRef window, Boolean modified);
extern Boolean (IsWindowPathSelectEvent)(WindowRef window, EventRef inEvent);
extern OSStatus (WindowPathSelect)(WindowRef window, MenuRef menu, SInt32 *outMenuResult);
extern OSStatus (HiliteWindowFrameForDrag)(WindowRef window, Boolean hilited);
extern OSStatus (TransitionWindow)(WindowRef inWindow, WindowTransitionEffect inEffect, WindowTransitionAction inAction, const Rect *inRect);
extern OSStatus (TransitionWindowAndParent)(WindowRef inWindow, WindowRef inParentWindow, WindowTransitionEffect inEffect, WindowTransitionAction inAction, const Rect *inRect);
extern OSStatus (TransitionWindowWithOptions)(WindowRef inWindow, WindowTransitionEffect inEffect, WindowTransitionAction inAction, const HIRect *inBounds, Boolean inAsync, const TransitionWindowOptions *inOptions);
extern void (MoveWindow)(WindowRef window, short hGlobal, short vGlobal, Boolean front);
extern void (SizeWindow)(WindowRef window, short w, short h, Boolean fUpdate);
extern Boolean (ResizeWindow)(WindowRef inWindow, Point inStartPoint, const Rect *inSizeConstraints, Rect *outNewContentRect);
extern void (DragWindow)(WindowRef window, Point startPt, const Rect *boundsRect);
extern void (ZoomWindow)(WindowRef window, WindowPartCode partCode, Boolean front);
extern Boolean (IsWindowCollapsable)(WindowRef window);
extern Boolean (IsWindowCollapsed)(WindowRef window);
extern OSStatus (CollapseWindow)(WindowRef window, Boolean collapse);
extern OSStatus (CollapseAllWindows)(Boolean collapse);
extern OSStatus (HIWindowCreateCollapsedDockTileContext)(WindowRef inWindow, CGContextRef *outContext, HISize *outContextSize);
extern OSStatus (HIWindowReleaseCollapsedDockTileContext)(WindowRef inWindow, CGContextRef inContext);
extern OSStatus (CreateQDContextForCollapsedWindowDockTile)(WindowRef inWindow, CGrafPtr *outContext);
extern OSStatus (ReleaseQDContextForCollapsedWindowDockTile)(WindowRef inWindow, CGrafPtr inContext);
extern OSStatus (UpdateCollapsedWindowDockTile)(WindowRef inWindow);
extern OSStatus (SetWindowDockTileMenu)(WindowRef inWindow, MenuRef inMenu);
extern MenuRef (GetWindowDockTileMenu)(WindowRef inWindow);
extern OSStatus (HIWindowGetBounds)(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, HIRect *outBounds);
extern OSStatus (HIWindowSetBounds)(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, const HIRect *inBounds);
extern OSStatus (GetWindowBounds)(WindowRef window, WindowRegionCode regionCode, Rect *globalBounds);
extern OSStatus (SetWindowResizeLimits)(WindowRef inWindow, const HISize *inMinLimits, const HISize *inMaxLimits);
extern OSStatus (GetWindowResizeLimits)(WindowRef inWindow, HISize *outMinLimits, HISize *outMaxLimits);
extern OSStatus (SetWindowBounds)(WindowRef window, WindowRegionCode regionCode, const Rect *globalBounds);
extern OSStatus (RepositionWindow)(WindowRef window, WindowRef parentWindow, WindowPositionMethod method);
extern OSStatus (MoveWindowStructure)(WindowRef window, short hGlobal, short vGlobal);
extern Boolean (HIWindowIsInStandardState)(WindowRef inWindow, const HISize *inIdealSize, HICoordinateSpace inSpace, HIRect *outIdealStandardState);
extern Boolean (IsWindowInStandardState)(WindowRef inWindow, const Point *inIdealSize, Rect *outIdealStandardState);
extern OSStatus (ZoomWindowIdeal)(WindowRef inWindow, WindowPartCode inPartCode, Point *ioIdealSize);
extern OSStatus (HIWindowGetIdealUserState)(WindowRef inWindow, HICoordinateSpace inSpace, HIRect *outUserState);
extern OSStatus (HIWindowSetIdealUserState)(WindowRef inWindow, HICoordinateSpace inSpace, const HIRect *inUserState);
extern OSStatus (GetWindowIdealUserState)(WindowRef inWindow, Rect *outUserState);
extern OSStatus (SetWindowIdealUserState)(WindowRef inWindow, const Rect *inUserState);
extern OSStatus (GetWindowGreatestAreaDevice)(WindowRef inWindow, WindowRegionCode inRegion, GDHandle *outGreatestDevice, Rect *outGreatestDeviceRect);
extern OSStatus (HIWindowGetGreatestAreaDisplay)(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, CGDirectDisplayID *outGreatestDisplay, HIRect *outGreatestDisplayRect);
extern OSStatus (HIWindowConstrain)(WindowRef inWindow, WindowRegionCode inRegionCode, WindowConstrainOptions inOptions, HICoordinateSpace inSpace, const HIRect *inScreenBounds, const HISize *inMinimumSize, HIRect *ioBounds);
extern OSStatus (ConstrainWindowToScreen)(WindowRef inWindowRef, WindowRegionCode inRegionCode, WindowConstrainOptions inOptions, const Rect *inScreenRect, Rect *outStructure);
extern OSStatus (GetAvailableWindowPositioningBounds)(GDHandle inDevice, Rect *outAvailableRect);
extern OSStatus (GetAvailableWindowPositioningRegion)(GDHandle inDevice, RgnHandle ioRgn);
extern OSStatus (HIWindowGetAvailablePositioningBounds)(CGDirectDisplayID inDisplay, HICoordinateSpace inSpace, HIRect *outAvailableRect);
extern OSStatus (HIWindowCopyAvailablePositioningShape)(CGDirectDisplayID inDisplay, HICoordinateSpace inSpace, HIShapeRef *outShape);
extern void (HideWindow)(WindowRef window);
extern void (ShowWindow)(WindowRef window);
extern void (ShowHide)(WindowRef window, Boolean showFlag);
extern Boolean (IsWindowVisible)(WindowRef window);
extern Boolean (HIWindowIsOnActiveSpace)(WindowRef inWindow);
extern Boolean (IsWindowLatentVisible)(WindowRef inWindow, WindowLatentVisibility *outLatentVisible);
extern OSStatus (HIWindowGetAvailability)(WindowRef inWindow, HIWindowAvailability *outAvailability);
extern OSStatus (HIWindowChangeAvailability)(WindowRef inWindow, HIWindowAvailability inSetAvailability, HIWindowAvailability inClearAvailability);
extern OSStatus (ShowSheetWindow)(WindowRef inSheet, WindowRef inParentWindow);
extern OSStatus (HideSheetWindow)(WindowRef inSheet);
extern OSStatus (DetachSheetWindow)(WindowRef inSheet);
extern OSStatus (GetSheetWindowParent)(WindowRef inSheet, WindowRef *outParentWindow);
extern OptionBits (GetDrawerPreferredEdge)(WindowRef inDrawerWindow);
extern OSStatus (SetDrawerPreferredEdge)(WindowRef inDrawerWindow, OptionBits inEdge);
extern OptionBits (GetDrawerCurrentEdge)(WindowRef inDrawerWindow);
extern WindowDrawerState (GetDrawerState)(WindowRef inDrawerWindow);
extern WindowRef (GetDrawerParent)(WindowRef inDrawerWindow);
extern OSStatus (SetDrawerParent)(WindowRef inDrawerWindow, WindowRef inParent);
extern OSStatus (SetDrawerOffsets)(WindowRef inDrawerWindow, CGFloat inLeadingOffset, CGFloat inTrailingOffset);
extern OSStatus (GetDrawerOffsets)(WindowRef inDrawerWindow, CGFloat *outLeadingOffset, CGFloat *outTrailingOffset);
extern OSStatus (ToggleDrawer)(WindowRef inDrawerWindow);
extern OSStatus (OpenDrawer)(WindowRef inDrawerWindow, OptionBits inEdge, Boolean inAsync);
extern OSStatus (CloseDrawer)(WindowRef inDrawerWindow, Boolean inAsync);
extern OSStatus (HIWindowCopyDrawers)(WindowRef inWindow, CFArrayRef *outDrawers);
extern OSStatus (DisableScreenUpdates)(void);
extern OSStatus (EnableScreenUpdates)(void);
extern OSStatus (SetWindowToolbar)(WindowRef inWindow, HIToolbarRef inToolbar);
extern OSStatus (GetWindowToolbar)(WindowRef inWindow, HIToolbarRef *outToolbar);
extern OSStatus (ShowHideWindowToolbar)(WindowRef inWindow, Boolean inShow, Boolean inAnimate);
extern Boolean (IsWindowToolbarVisible)(WindowRef inWindow);
extern OSStatus (HIWindowSetToolbarView)(WindowRef inWindow, HIViewRef inView);
extern OSStatus (SetWindowAlpha)(WindowRef inWindow, CGFloat inAlpha);
extern OSStatus (GetWindowAlpha)(WindowRef inWindow, CGFloat *outAlpha);
extern OSStatus (HIWindowInvalidateShadow)(WindowRef inWindow);
extern CGFloat (HIWindowGetBackingScaleFactor)(WindowRef inWindow);
extern OSStatus (HIWindowGetScaleMode)(WindowRef inWindow, HIWindowScaleMode *outMode, CGFloat *outScaleFactor);
extern OSStatus (HIWindowToggleFullScreen)(WindowRef inWindow);
extern Boolean (HIWindowIsFullScreen)(WindowRef inWindow);
extern OSStatus (HIWindowSetContentBorderThickness)(HIWindowRef inWindow, const HIContentBorderMetrics *inBorderThickness);
extern HIContentBorderMetrics (HIWindowGetContentBorderThickness)(HIWindowRef inWindow);
extern OSStatus (GetWindowProperty)(WindowRef window, PropertyCreator propertyCreator, PropertyTag propertyTag, ByteCount bufferSize, ByteCount *actualSize, void *propertyBuffer);
extern OSStatus (GetWindowPropertySize)(WindowRef window, PropertyCreator creator, PropertyTag tag, ByteCount *size);
extern OSStatus (SetWindowProperty)(WindowRef window, PropertyCreator propertyCreator, PropertyTag propertyTag, ByteCount propertySize, const void *propertyBuffer);
extern OSStatus (RemoveWindowProperty)(WindowRef window, PropertyCreator propertyCreator, PropertyTag propertyTag);
extern OSStatus (GetWindowPropertyAttributes)(WindowRef window, OSType propertyCreator, OSType propertyTag, OptionBits *attributes);
extern OSStatus (ChangeWindowPropertyAttributes)(WindowRef window, OSType propertyCreator, OSType propertyTag, OptionBits attributesToSet, OptionBits attributesToClear);
extern long (PinRect)(const Rect *theRect, Point thePt);
extern Boolean (TrackBox)(WindowRef window, Point thePt, WindowPartCode partCode);
extern Boolean (TrackGoAway)(WindowRef window, Point thePt);
extern WindowRef (GetWindowList)(void);
extern CGrafPtr (GetWindowPort)(WindowRef window);
extern CGrafPtr (GetWindowStructurePort)(WindowRef inWindow);
extern short (GetWindowKind)(WindowRef window);
extern Boolean (IsWindowHilited)(WindowRef window);
extern Boolean (IsWindowUpdatePending)(WindowRef window);
extern WindowRef (GetNextWindow)(WindowRef window);
extern WindowRef (GetPreviousWindow)(WindowRef inWindow);
extern Rect *(GetWindowStandardState)(WindowRef window, Rect *rect);
extern Rect *(GetWindowUserState)(WindowRef window, Rect *rect);
extern void (SetWindowKind)(WindowRef window, short kind);
extern void (SetWindowStandardState)(WindowRef window, const Rect *rect);
extern void (SetWindowUserState)(WindowRef window, const Rect *rect);
extern void (SetPortWindowPort)(WindowRef window);
extern Rect *(GetWindowPortBounds)(WindowRef window, Rect *bounds);
extern WindowRef (GetWindowFromPort)(CGrafPtr port);
extern WindowRef (NewWindow)(void *wStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, short theProc, WindowRef behind, Boolean goAwayFlag, SRefCon refCon);
extern WindowRef (NewCWindow)(void *wStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, short procID, WindowRef behind, Boolean goAwayFlag, SRefCon refCon);
extern WindowRef (GetNewCWindow)(short windowID, void *wStorage, WindowRef behind);
extern WindowRef (GetNewWindow)(short windowID, void *wStorage, WindowRef behind);
extern OSStatus (CreateWindowFromResource)(SInt16 resID, WindowRef *outWindow);
extern OSStatus (StoreWindowIntoCollection)(WindowRef window, Collection collection);
extern OSStatus (CreateWindowFromCollection)(Collection collection, WindowRef *outWindow);
extern OSStatus (GetWindowOwnerCount)(WindowRef window, ItemCount *outCount);
extern OSStatus (CloneWindow)(WindowRef window);
extern ItemCount (GetWindowRetainCount)(WindowRef inWindow);
extern OSStatus (RetainWindow)(WindowRef inWindow);
extern OSStatus (ReleaseWindow)(WindowRef inWindow);
extern short (GetWVariant)(WindowRef window);
extern OSStatus (SetWindowClass)(WindowRef inWindow, WindowClass inWindowClass);
extern OSStatus (InstallWindowContentPaintProc)(WindowRef window, WindowPaintUPP paintProc, WindowPaintProcOptions options, void *refCon);
extern void (ClipAbove)(WindowRef window);
extern void (PaintOne)(WindowRef window, RgnHandle clobberedRgn);
extern void (PaintBehind)(WindowRef startWindow, RgnHandle clobberedRgn);
extern void (CalcVis)(WindowRef window);
extern void (CalcVisBehind)(WindowRef startWindow, RgnHandle clobberedRgn);
extern Boolean (CheckUpdate)(EventRecord *theEvent);
extern WindowRef (FrontWindow)(void);
extern void (SetWindowPic)(WindowRef window, PicHandle pic);
extern PicHandle (GetWindowPic)(WindowRef window);
extern OSStatus (SetWindowProxyFSSpec)(WindowRef window, const FSSpec *inFile);
extern OSStatus (GetWindowProxyFSSpec)(WindowRef window, FSSpec *outFile);
extern Boolean (IsWindowPathSelectClick)(WindowRef window, const EventRecord *event);
extern void (SetWTitle)(WindowRef window, ConstStr255Param title);
extern void (GetWTitle)(WindowRef window, Str255 title);
extern void (DrawGrowIcon)(WindowRef window);
extern long (GrowWindow)(WindowRef window, Point startPt, const Rect *bBox);
extern RgnHandle (GetGrayRgn)(void);
extern long (DragGrayRgn)(RgnHandle theRgn, Point startPt, const Rect *limitRect, const Rect *slopRect, short axis, DragGrayRgnUPP actionProc);
extern long (DragTheRgn)(RgnHandle theRgn, Point startPt, const Rect *limitRect, const Rect *slopRect, short axis, DragGrayRgnUPP actionProc);
extern OSStatus (TrackMouseLocation)(GrafPtr inPort, Point *outPt, MouseTrackingResult *outResult);
extern OSStatus (TrackMouseLocationWithOptions)(GrafPtr inPort, OptionBits inOptions, EventTimeout inTimeout, Point *outPt, UInt32 *outModifiers, MouseTrackingResult *outResult);
extern OSStatus (TrackMouseRegion)(GrafPtr inPort, RgnHandle inRegion, Boolean *ioWasInRgn, MouseTrackingResult *outResult);
extern Boolean (ConvertEventRefToEventRecord)(EventRef inEvent, EventRecord *outEvent);
extern Boolean (IsEventInMask)(EventRef inEvent, EventMask inMask);
extern EventTime (GetLastUserEventTime)(void);
extern Boolean (IsMouseCoalescingEnabled)(void);
extern OSStatus (SetMouseCoalescingEnabled)(Boolean inNewState, Boolean *outOldState);
enum {
    kEventWindowUpdate = 1,
};
enum {
    kEventWindowDrawContent = 2,
};
enum {
    kEventWindowClickDragRgn = 32,
};
enum {
    kEventWindowClickResizeRgn = 33,
};
enum {
    kEventWindowClickCollapseRgn = 34,
};
enum {
    kEventWindowClickCloseRgn = 35,
};
enum {
    kEventWindowClickZoomRgn = 36,
};
enum {
    kEventWindowClickContentRgn = 37,
};
enum {
    kEventWindowClickProxyIconRgn = 38,
};
enum {
    kEventWindowClickToolbarButtonRgn = 41,
};
enum {
    kEventWindowClickStructureRgn = 42,
};
enum {
    kEventWindowHandleContentClick = 85,
};
enum {
    kEventControlApplyBackground = 5,
};
enum {
    kEventControlArbitraryMessage = 201,
};
extern CFStringRef (CreateTypeStringWithOSType)(OSType inType);
extern OSStatus (CopyServicesMenuCommandKeys)(CFArrayRef *outCommandKeyArray);
extern EventTargetRef (GetWindowEventTarget)(WindowRef inWindow);
extern EventTargetRef (GetControlEventTarget)(ControlRef inControl);
extern EventTargetRef (GetUserFocusEventTarget)(void);
extern void (RunApplicationEventLoop)(void);
extern void (QuitApplicationEventLoop)(void);
extern OSStatus (RunAppModalLoopForWindow)(WindowRef inWindow);
extern OSStatus (QuitAppModalLoopForWindow)(WindowRef inWindow);
extern OSStatus (BeginAppModalStateForWindow)(WindowRef inWindow);
extern OSStatus (EndAppModalStateForWindow)(WindowRef inWindow);
struct OpaqueMouseTrackingRef;
typedef struct OpaqueMouseTrackingRef *MouseTrackingRef;
typedef UInt32 MouseTrackingOptions;
enum {
    kMouseTrackingOptionsLocalClip = 0,
    kMouseTrackingOptionsGlobalClip = 1,
    kMouseTrackingOptionsStandard = 0,
};
#pragma pack(push, 2)
struct MouseTrackingRegionID {
    OSType signature;
    SInt32 id;
};
#pragma pack(pop)
typedef struct MouseTrackingRegionID MouseTrackingRegionID;
extern OSStatus (CreateMouseTrackingRegion)(WindowRef inWindow, RgnHandle inRegion, RgnHandle inClip, MouseTrackingOptions inOptions, MouseTrackingRegionID inID, void *inRefCon, EventTargetRef inTargetToNotify, MouseTrackingRef *outTrackingRef);
extern OSStatus (RetainMouseTrackingRegion)(MouseTrackingRef inMouseRef);
extern OSStatus (ReleaseMouseTrackingRegion)(MouseTrackingRef inMouseRef);
extern OSStatus (ChangeMouseTrackingRegion)(MouseTrackingRef inMouseRef, RgnHandle inRegion, RgnHandle inClip);
extern OSStatus (ClipMouseTrackingRegion)(MouseTrackingRef inMouseRef, RgnHandle inRegion);
extern OSStatus (GetMouseTrackingRegionID)(MouseTrackingRef inMouseRef, MouseTrackingRegionID *outID);
extern OSStatus (GetMouseTrackingRegionRefCon)(MouseTrackingRef inMouseRef, void **outRefCon);
extern OSStatus (MoveMouseTrackingRegion)(MouseTrackingRef inMouseRef, SInt16 deltaH, SInt16 deltaV, RgnHandle inClip);
extern OSStatus (SetMouseTrackingRegionEnabled)(MouseTrackingRef inMouseRef, Boolean inEnabled);
extern OSStatus (ClipWindowMouseTrackingRegions)(WindowRef inWindow, OSType inSignature, RgnHandle inClip);
extern OSStatus (MoveWindowMouseTrackingRegions)(WindowRef inWindow, OSType inSignature, SInt16 deltaH, SInt16 deltaV, RgnHandle inClip);
extern OSStatus (SetWindowMouseTrackingRegionsEnabled)(WindowRef inWindow, OSType inSignature, Boolean inEnabled);
extern OSStatus (ReleaseWindowMouseTrackingRegions)(WindowRef inWindow, OSType inSignature);
extern OSStatus (RegisterToolboxObjectClass)(CFStringRef inClassID, ToolboxObjectClassRef inBaseClass, ItemCount inNumEvents, const EventTypeSpec *inEventList, EventHandlerUPP inEventHandler, void *inEventHandlerData, ToolboxObjectClassRef *outClassRef);
extern OSStatus (UnregisterToolboxObjectClass)(ToolboxObjectClassRef inClassRef);
extern HIViewRef (HIViewGetRoot)(WindowRef inWindow);
extern OSStatus (HIViewAddSubview)(HIViewRef inParent, HIViewRef inNewChild);
extern OSStatus (HIViewRemoveFromSuperview)(HIViewRef inView);
extern HIViewRef (HIViewGetSuperview)(HIViewRef inView);
extern HIViewRef (HIViewGetFirstSubview)(HIViewRef inView);
extern HIViewRef (HIViewGetLastSubview)(HIViewRef inView);
extern HIViewRef (HIViewGetNextView)(HIViewRef inView);
extern HIViewRef (HIViewGetPreviousView)(HIViewRef inView);
extern CFIndex (HIViewCountSubviews)(HIViewRef inView);
extern OSStatus (HIViewGetIndexedSubview)(HIViewRef inView, CFIndex inSubviewIndex, HIViewRef *outSubview);
extern OSStatus (HIViewSetZOrder)(HIViewRef inView, HIViewZOrderOp inOp, HIViewRef inOther);
extern OSStatus (HIViewSetVisible)(HIViewRef inView, Boolean inVisible);
extern Boolean (HIViewIsVisible)(HIViewRef inView);
extern Boolean (HIViewIsLatentlyVisible)(HIViewRef inView);
extern OSStatus (HIViewSetHilite)(HIViewRef inView, HIViewPartCode inHilitePart);
extern Boolean (HIViewIsActive)(HIViewRef inView, Boolean *outIsLatentActive);
extern OSStatus (HIViewSetActivated)(HIViewRef inView, Boolean inSetActivated);
extern Boolean (HIViewIsEnabled)(HIViewRef inView, Boolean *outIsLatentEnabled);
extern OSStatus (HIViewSetEnabled)(HIViewRef inView, Boolean inSetEnabled);
extern Boolean (HIViewIsCompositingEnabled)(HIViewRef inView);
extern OSStatus (HIViewSetText)(HIViewRef inView, CFStringRef inText);
extern CFStringRef (HIViewCopyText)(HIViewRef inView);
extern SInt32 (HIViewGetValue)(HIViewRef inView);
extern OSStatus (HIViewSetValue)(HIViewRef inView, SInt32 inValue);
extern SInt32 (HIViewGetMinimum)(HIViewRef inView);
extern OSStatus (HIViewSetMinimum)(HIViewRef inView, SInt32 inMinimum);
extern SInt32 (HIViewGetMaximum)(HIViewRef inView);
extern OSStatus (HIViewSetMaximum)(HIViewRef inView, SInt32 inMaximum);
extern SInt32 (HIViewGetViewSize)(HIViewRef inView);
extern OSStatus (HIViewSetViewSize)(HIViewRef inView, SInt32 inViewSize);
extern Boolean (HIViewIsValid)(HIViewRef inView);
extern OSStatus (HIViewSetID)(HIViewRef inView, HIViewID inID);
extern OSStatus (HIViewGetID)(HIViewRef inView, HIViewID *outID);
extern OSStatus (HIViewSetCommandID)(HIViewRef inView, UInt32 inCommandID);
extern OSStatus (HIViewGetCommandID)(HIViewRef inView, UInt32 *outCommandID);
extern OSStatus (HIViewGetKind)(HIViewRef inView, HIViewKind *outViewKind);
extern OSStatus (HIViewGetBounds)(HIViewRef inView, HIRect *outRect);
extern OSStatus (HIViewGetFrame)(HIViewRef inView, HIRect *outRect);
extern OSStatus (HIViewSetFrame)(HIViewRef inView, const HIRect *inRect);
extern OSStatus (HIViewMoveBy)(HIViewRef inView, CGFloat inDX, CGFloat inDY);
extern OSStatus (HIViewPlaceInSuperviewAt)(HIViewRef inView, CGFloat inX, CGFloat inY);
extern OSStatus (HIViewReshapeStructure)(HIViewRef inView);
extern OSStatus (HIViewRegionChanged)(HIViewRef inView, HIViewPartCode inRegionCode);
extern OSStatus (HIViewCopyShape)(HIViewRef inView, HIViewPartCode inPart, HIShapeRef *outShape);
extern OSStatus (HIViewGetOptimalBounds)(HIViewRef inView, HIRect *outBounds, CGFloat *outBaseLineOffset);
extern OSStatus (HIViewSetTextFont)(HIViewRef inView, HIViewPartCode inPart, CTFontRef inFont);
extern OSStatus (HIViewSetTextHorizontalFlush)(HIViewRef inView, HIViewPartCode inPart, HIThemeTextHorizontalFlush inHFlush);
extern OSStatus (HIViewSetTextVerticalFlush)(HIViewRef inView, HIViewPartCode inPart, HIThemeTextVerticalFlush inVFlush);
extern OSStatus (HIViewSetTextTruncation)(HIViewRef inView, HIViewPartCode inPart, HIThemeTextTruncation inTrunc);
extern OSStatus (HIViewGetThemeTextInfo)(HIViewRef inView, HIViewPartCode inPart, UInt32 inVersion, HIThemeTextInfo *outTextInfo);
extern OSStatus (HIViewGetViewForMouseEvent)(HIViewRef inView, EventRef inEvent, HIViewRef *outView);
extern OSStatus (HIViewClick)(HIViewRef inView, EventRef inEvent);
extern OSStatus (HIViewSimulateClick)(HIViewRef inView, HIViewPartCode inPartToClick, UInt32 inModifiers, HIViewPartCode *outPartClicked);
extern OSStatus (HIViewGetPartHit)(HIViewRef inView, const HIPoint *inPoint, HIViewPartCode *outPart);
extern OSStatus (HIViewGetSubviewHit)(HIViewRef inView, const HIPoint *inPoint, Boolean inDeep, HIViewRef *outView);
extern OSStatus (HIViewTrackMouseLocation)(HIViewRef inView, OptionBits inOptions, EventTimeout inTimeout, ItemCount inClientEventCount, EventTypeSpec *inClientEventList, HIPoint *outWhere, UInt32 *outModifiers, EventRef *outEvent, MouseTrackingResult *outResult);
extern OSStatus (HIViewTrackMouseShape)(HIViewRef inView, HIShapeRef inShape, Boolean *ioWasInShape, OptionBits inOptions, EventTimeout inTimeout, ItemCount inClientEventCount, EventTypeSpec *inClientEventList, UInt32 *outModifiers, EventRef *outEvent, MouseTrackingResult *outResult);
extern OSStatus (HIViewNewTrackingArea)(HIViewRef inView, HIShapeRef inShape, HIViewTrackingAreaID inID, HIViewTrackingAreaRef *outRef);
extern OSStatus (HIViewChangeTrackingArea)(HIViewTrackingAreaRef inArea, HIShapeRef inShape);
extern OSStatus (HIViewGetTrackingAreaID)(HIViewTrackingAreaRef inArea, HIViewTrackingAreaID *outID);
extern OSStatus (HIViewDisposeTrackingArea)(HIViewTrackingAreaRef inArea);
extern Boolean (HIViewGetNeedsDisplay)(HIViewRef inView);
extern OSStatus (HIViewSetNeedsDisplay)(HIViewRef inView, Boolean inNeedsDisplay);
extern OSStatus (HIViewSetNeedsDisplayInRect)(HIViewRef inView, const HIRect *inRect, Boolean inNeedsDisplay);
extern OSStatus (HIViewSetNeedsDisplayInShape)(HIViewRef inView, HIShapeRef inArea, Boolean inNeedsDisplay);
extern OSStatus (HIViewSetNeedsDisplayInRegion)(HIViewRef inView, RgnHandle inRgn, Boolean inNeedsDisplay);
extern OSStatus (HIViewSetSubviewsNeedDisplayInShape)(HIViewRef inView, HIShapeRef inArea, Boolean inNeedsDisplay);
extern OSStatus (HIViewRender)(HIViewRef inView);
extern OSStatus (HIViewGetSizeConstraints)(HIViewRef inView, HISize *outMinSize, HISize *outMaxSize);
extern OSStatus (HIViewConvertPoint)(HIPoint *ioPoint, HIViewRef inSourceView, HIViewRef inDestView);
extern OSStatus (HIViewConvertRect)(HIRect *ioRect, HIViewRef inSourceView, HIViewRef inDestView);
extern OSStatus (HIViewConvertRegion)(RgnHandle ioRgn, HIViewRef inSourceView, HIViewRef inDestView);
extern OSStatus (HIViewSetDrawingEnabled)(HIViewRef inView, Boolean inEnabled);
extern Boolean (HIViewIsDrawingEnabled)(HIViewRef inView);
extern OSStatus (HIViewScrollRect)(HIViewRef inView, const HIRect *inRect, CGFloat inDX, CGFloat inDY);
extern OSStatus (HIViewSetBoundsOrigin)(HIViewRef inView, CGFloat inX, CGFloat inY);
extern OSStatus (HIViewAdvanceFocus)(HIViewRef inRootForFocus, EventModifiers inModifiers);
extern OSStatus (HIViewAdvanceFocusWithOptions)(HIViewRef inRootForFocus, UInt32 inModifiers, OptionBits inOptions);
extern OSStatus (HIViewGetFocusPart)(HIViewRef inView, HIViewPartCode *outFocusPart);
extern Boolean (HIViewSubtreeContainsFocus)(HIViewRef inSubtreeStart);
extern OSStatus (HIViewSetNextFocus)(HIViewRef inView, HIViewRef inNextFocus);
extern OSStatus (HIViewSetFirstSubViewFocus)(HIViewRef inParent, HIViewRef inSubView);
extern OSStatus (HIViewSetFocus)(HIViewRef inView, HIViewPartCode inPart, OptionBits inOptions);
extern OSStatus (HIViewGetFocus)(WindowRef inWindow, HIViewRef *outView, HIViewPartCode *outPart);
extern Boolean (HIViewShowsFocus)(HIViewRef inView, HIViewPartCode inPart);
extern OSStatus (HIViewGetLayoutInfo)(HIViewRef inView, HILayoutInfo *outLayoutInfo);
extern OSStatus (HIViewSetLayoutInfo)(HIViewRef inView, const HILayoutInfo *inLayoutInfo);
extern OSStatus (HIViewSuspendLayout)(HIViewRef inView);
extern OSStatus (HIViewResumeLayout)(HIViewRef inView);
extern Boolean (HIViewIsLayoutActive)(HIViewRef inView);
extern Boolean (HIViewIsLayoutLatentlyActive)(HIViewRef inView);
extern OSStatus (HIViewApplyLayout)(HIViewRef inView);
extern OSStatus (HIViewSetImageContent)(HIViewRef inView, HIViewPartCode inPart, const HIViewContentInfo *inContent);
extern OSStatus (HIViewCopyImageContentWithSize)(HIViewRef inView, HIViewPartCode inPart, ByteCount inContentSize, HIViewContentInfo *outContent);
extern void (HIViewRetainImageContent)(const HIViewContentInfo *inContent);
extern void (HIViewReleaseImageContent)(HIViewContentInfo *ioContent);
extern WindowRef (HIViewGetWindow)(HIViewRef inView);
extern OSStatus (HIViewFindByID)(HIViewRef inStartView, HIViewID inID, HIViewRef *outView);
extern OSStatus (HIViewGetAttributes)(HIViewRef inView, OptionBits *outAttrs);
extern OSStatus (HIViewChangeAttributes)(HIViewRef inView, OptionBits inAttrsToSet, OptionBits inAttrsToClear);
extern OSStatus (HIViewCreateOffscreenImage)(HIViewRef inView, OptionBits inOptions, HIRect *outFrame, CGImageRef *outImage);
extern OSStatus (HIViewDrawCGImage)(CGContextRef inContext, const HIRect *inBounds, CGImageRef inImage);
extern OSStatus (HIViewGetFeatures)(HIViewRef inView, HIViewFeatures *outFeatures);
extern OSStatus (HIViewChangeFeatures)(HIViewRef inView, HIViewFeatures inFeaturesToSet, HIViewFeatures inFeaturesToClear);
extern OSStatus (HICreateTransformedCGImage)(CGImageRef inImage, OptionBits inTransform, CGImageRef *outImage);
extern EventTargetRef (HIViewGetEventTarget)(HIViewRef inView);
extern OSStatus (HIViewSetUpTextColor)(HIViewRef inView, CGContextRef inContext);
extern OSStatus (GetTextAndEncodingFromCFString)(CFStringRef inString, BytePtr outText, ByteCount inTextMaxLength, ByteCount *outTextLength, TextEncoding *outEncoding);
extern AXUIElementRef (AXUIElementCreateWithHIObjectAndIdentifier)(HIObjectRef inHIObject, UInt64 inIdentifier);
extern HIObjectRef (AXUIElementGetHIObject)(AXUIElementRef inUIElement);
extern void (AXUIElementGetIdentifier)(AXUIElementRef inUIElement, UInt64 *outIdentifier);
extern void (AXNotificationHIObjectNotify)(CFStringRef inNotification, HIObjectRef inHIObject, UInt64 inIdentifier);
extern CFStringRef (HICopyAccessibilityRoleDescription)(CFStringRef inRole, CFStringRef inSubrole);
extern CFStringRef (HICopyAccessibilityActionDescription)(CFStringRef inAction);
extern Boolean (HIObjectIsAccessibilityIgnored)(HIObjectRef inObject);
extern OSStatus (HIObjectSetAccessibilityIgnored)(HIObjectRef inObject, Boolean inIgnored);
extern OSStatus (HIObjectSetAuxiliaryAccessibilityAttribute)(HIObjectRef inHIObject, UInt64 inIdentifier, CFStringRef inAttributeName, CFTypeRef inAttributeData);
extern OSStatus (HIObjectOverrideAccessibilityContainment)(HIObjectRef inHIObject, AXUIElementRef inDesiredParent, AXUIElementRef inDesiredWindow, AXUIElementRef inDesiredTopLevelUIElement);
extern OSErr (NMInstall)(NMRecPtr nmReqPtr);
extern OSErr (NMRemove)(NMRecPtr nmReqPtr);
extern DialogRef (NewDialog)(void *dStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, SInt16 procID, WindowRef behind, Boolean goAwayFlag, SRefCon refCon, Handle items);
extern DialogRef (GetNewDialog)(SInt16 dialogID, void *dStorage, WindowRef behind);
extern DialogRef (NewColorDialog)(void *dStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, SInt16 procID, WindowRef behind, Boolean goAwayFlag, SRefCon refCon, Handle items);
extern void (DisposeDialog)(DialogRef theDialog);
extern void (ModalDialog)(ModalFilterUPP modalFilter, DialogItemIndex *itemHit);
extern Boolean (IsDialogEvent)(const EventRecord *theEvent);
extern Boolean (DialogSelect)(const EventRecord *theEvent, DialogRef *theDialog, DialogItemIndex *itemHit);
extern void (DrawDialog)(DialogRef theDialog);
extern void (UpdateDialog)(DialogRef theDialog, RgnHandle updateRgn);
extern void (HideDialogItem)(DialogRef theDialog, DialogItemIndex itemNo);
extern void (ShowDialogItem)(DialogRef theDialog, DialogItemIndex itemNo);
extern DialogItemIndexZeroBased (FindDialogItem)(DialogRef theDialog, Point thePt);
extern void (DialogCut)(DialogRef theDialog);
extern void (DialogPaste)(DialogRef theDialog);
extern void (DialogCopy)(DialogRef theDialog);
extern void (DialogDelete)(DialogRef theDialog);
extern DialogItemIndex (Alert)(SInt16 alertID, ModalFilterUPP modalFilter);
extern DialogItemIndex (StopAlert)(SInt16 alertID, ModalFilterUPP modalFilter);
extern DialogItemIndex (NoteAlert)(SInt16 alertID, ModalFilterUPP modalFilter);
extern DialogItemIndex (CautionAlert)(SInt16 alertID, ModalFilterUPP modalFilter);
extern void (GetDialogItem)(DialogRef theDialog, DialogItemIndex itemNo, DialogItemType *itemType, Handle *item, Rect *box);
extern void (SetDialogItem)(DialogRef theDialog, DialogItemIndex itemNo, DialogItemType itemType, Handle item, const Rect *box);
extern void (ParamText)(ConstStr255Param param0, ConstStr255Param param1, ConstStr255Param param2, ConstStr255Param param3);
extern void (SelectDialogItemText)(DialogRef theDialog, DialogItemIndex itemNo, SInt16 strtSel, SInt16 endSel);
extern void (GetDialogItemText)(Handle item, Str255 text);
extern void (SetDialogItemText)(Handle item, ConstStr255Param text);
extern SInt16 (GetAlertStage)(void);
extern void (SetDialogFont)(SInt16 fontNum);
extern void (ResetAlertStage)(void);
extern void (GetParamText)(StringPtr param0, StringPtr param1, StringPtr param2, StringPtr param3);
extern void (AppendDITL)(DialogRef theDialog, Handle theHandle, DITLMethod method);
extern DialogItemIndex (CountDITL)(DialogRef theDialog);
extern void (ShortenDITL)(DialogRef theDialog, DialogItemIndex numberItems);
extern OSStatus (InsertDialogItem)(DialogRef theDialog, DialogItemIndex afterItem, DialogItemType itemType, Handle itemHandle, const Rect *box);
extern OSStatus (RemoveDialogItems)(DialogRef theDialog, DialogItemIndex itemNo, DialogItemIndex amountToRemove, Boolean disposeItemData);
extern Boolean (StdFilterProc)(DialogRef theDialog, EventRecord *event, DialogItemIndex *itemHit);
extern OSErr (GetStdFilterProc)(ModalFilterUPP *theProc);
extern OSErr (SetDialogDefaultItem)(DialogRef theDialog, DialogItemIndex newItem);
extern OSErr (SetDialogCancelItem)(DialogRef theDialog, DialogItemIndex newItem);
extern OSErr (SetDialogTracksCursor)(DialogRef theDialog, Boolean tracks);
extern DialogRef (NewFeaturesDialog)(void *inStorage, const Rect *inBoundsRect, ConstStr255Param inTitle, Boolean inIsVisible, SInt16 inProcID, WindowRef inBehind, Boolean inGoAwayFlag, SRefCon inRefCon, Handle inItemListHandle, UInt32 inFlags);
extern OSErr (AutoSizeDialog)(DialogRef inDialog);
extern OSErr (StandardAlert)(AlertType inAlertType, ConstStr255Param inError, ConstStr255Param inExplanation, const AlertStdAlertParamRec *inAlertParam, SInt16 *outItemHit);
extern OSStatus (GetStandardAlertDefaultParams)(AlertStdCFStringAlertParamPtr param, UInt32 version);
extern OSStatus (CreateStandardAlert)(AlertType alertType, CFStringRef error, CFStringRef explanation, const AlertStdCFStringAlertParamRec *param, DialogRef *outAlert);
extern OSStatus (RunStandardAlert)(DialogRef inAlert, ModalFilterUPP filterProc, DialogItemIndex *outItemHit);
extern OSStatus (CreateStandardSheet)(AlertType alertType, CFStringRef error, CFStringRef explanation, const AlertStdCFStringAlertParamRec *param, EventTargetRef notifyTarget, DialogRef *outSheet);
extern OSStatus (CloseStandardSheet)(DialogRef inSheet, UInt32 inResultCommand);
extern OSErr (GetDialogItemAsControl)(DialogRef inDialog, DialogItemIndex inItemNo, ControlRef *outControl);
extern OSErr (MoveDialogItem)(DialogRef inDialog, DialogItemIndex inItemNo, SInt16 inHoriz, SInt16 inVert);
extern OSErr (SizeDialogItem)(DialogRef inDialog, DialogItemIndex inItemNo, SInt16 inWidth, SInt16 inHeight);
extern OSErr (AppendDialogItemList)(DialogRef dialog, SInt16 ditlID, DITLMethod method);
extern OSStatus (SetDialogTimeout)(DialogRef inDialog, DialogItemIndex inButtonToPress, UInt32 inSecondsToWait);
extern OSStatus (GetDialogTimeout)(DialogRef inDialog, DialogItemIndex *outButtonToPress, UInt32 *outSecondsToWait, UInt32 *outSecondsRemaining);
extern OSStatus (SetModalDialogEventMask)(DialogRef inDialog, EventMask inMask);
extern OSStatus (GetModalDialogEventMask)(DialogRef inDialog, EventMask *outMask);
extern WindowRef (GetDialogWindow)(DialogRef dialog);
extern TEHandle (GetDialogTextEditHandle)(DialogRef dialog);
extern SInt16 (GetDialogDefaultItem)(DialogRef dialog);
extern SInt16 (GetDialogCancelItem)(DialogRef dialog);
extern SInt16 (GetDialogKeyboardFocusItem)(DialogRef dialog);
extern void (SetPortDialogPort)(DialogRef dialog);
extern CGrafPtr (GetDialogPort)(DialogRef dialog);
extern DialogRef (GetDialogFromWindow)(WindowRef window);
extern OSErr (NewTSMDocument)(SInt16 numOfInterface, InterfaceTypeList supportedInterfaceTypes, TSMDocumentID *idocID, SRefCon refcon);
extern OSErr (DeleteTSMDocument)(TSMDocumentID idocID);
extern OSErr (ActivateTSMDocument)(TSMDocumentID idocID);
extern OSErr (DeactivateTSMDocument)(TSMDocumentID idocID);
extern OSErr (FixTSMDocument)(TSMDocumentID idocID);
extern OSErr (GetServiceList)(SInt16 numOfInterface, const OSType *supportedInterfaceTypes, TextServiceListHandle *serviceInfo, SInt32 *seedValue);
extern OSErr (OpenTextService)(TSMDocumentID idocID, Component aComponent, ComponentInstance *aComponentInstance);
extern OSErr (CloseTextService)(TSMDocumentID idocID, ComponentInstance aComponentInstance);
extern OSErr (SendAEFromTSMComponent)(const AppleEvent *theAppleEvent, AppleEvent *reply, AESendMode sendMode, AESendPriority sendPriority, SInt32 timeOutInTicks, AEIdleUPP idleProc, AEFilterUPP filterProc);
extern OSStatus (SendTextInputEvent)(EventRef inEvent);
extern OSErr (SetDefaultInputMethod)(Component ts, ScriptLanguageRecord *slRecordPtr);
extern OSErr (GetDefaultInputMethod)(Component *ts, ScriptLanguageRecord *slRecordPtr);
extern OSErr (SetTextServiceLanguage)(ScriptLanguageRecord *slRecordPtr);
extern OSErr (GetTextServiceLanguage)(ScriptLanguageRecord *slRecordPtr);
extern OSErr (UseInputWindow)(TSMDocumentID idocID, Boolean useWindow);
extern OSStatus (TSMSetInlineInputRegion)(TSMDocumentID inTSMDocument, WindowRef inWindow, RgnHandle inRegion);
extern ComponentResult (GetScriptLanguageSupport)(ComponentInstance ts, ScriptLanguageSupportHandle *scriptHdl);
extern ComponentResult (InitiateTextService)(ComponentInstance ts);
extern ComponentResult (TerminateTextService)(ComponentInstance ts);
extern ComponentResult (ActivateTextService)(ComponentInstance ts);
extern ComponentResult (DeactivateTextService)(ComponentInstance ts);
extern ComponentResult (GetTextServiceMenu)(ComponentInstance ts, MenuRef *serviceMenu);
extern ComponentResult (TextServiceEventRef)(ComponentInstance ts, EventRef event);
extern ComponentResult (FixTextService)(ComponentInstance ts);
extern ComponentResult (HidePaletteWindows)(ComponentInstance ts);
extern ComponentResult (GetTextServiceProperty)(ComponentInstance ts, TextServicePropertyTag inPropertyTag, TextServicePropertyValue *outPropertyValue);
extern ComponentResult (SetTextServiceProperty)(ComponentInstance ts, TextServicePropertyTag inPropertyTag, TextServicePropertyValue inPropertyValue);
extern ComponentResult (CopyTextServiceInputModeList)(ComponentInstance ts, CFDictionaryRef *outInputModes);
extern Boolean (TSMCopyInputMethodEnabledInputModes)(Component inComponent, CFArrayRef *outInputModeArray);
extern OSStatus (TSMSelectInputMode)(Component inComponent, CFStringRef inInputMode);
extern OSStatus (GetDefaultInputMethodOfClass)(Component *aComp, ScriptLanguageRecord *slRecPtr, TextServiceClass tsClass);
extern OSStatus (SetDefaultInputMethodOfClass)(Component aComp, ScriptLanguageRecord *slRecPtr, TextServiceClass tsClass);
extern OSStatus (SelectTextService)(Component aComp);
extern OSStatus (DeselectTextService)(Component aComp);
extern Boolean (IsTextServiceSelected)(Component aComp);
extern void (TSMInputModePaletteLoadButtons)(CFArrayRef paletteButtonsArray);
extern void (TSMInputModePaletteUpdateButtons)(CFArrayRef paletteButtonsArray);
extern ComponentResult (InputModePaletteItemHit)(ComponentInstance inInstance, UInt32 inItemID, UInt32 inItemState);
extern ComponentResult (GetInputModePaletteMenu)(ComponentInstance inInstance, UInt32 inItemID, CFArrayRef *outMenuItemsArray);
extern OSStatus (LoadScrap)(void);
extern OSStatus (UnloadScrap)(void);
extern OSStatus (GetScrapByName)(CFStringRef name, OptionBits options, ScrapRef *scrap);
extern OSStatus (GetCurrentScrap)(ScrapRef *scrap);
extern OSStatus (GetScrapFlavorFlags)(ScrapRef scrap, ScrapFlavorType flavorType, ScrapFlavorFlags *flavorFlags);
extern OSStatus (GetScrapFlavorSize)(ScrapRef scrap, ScrapFlavorType flavorType, Size *byteCount);
extern OSStatus (GetScrapFlavorData)(ScrapRef scrap, ScrapFlavorType flavorType, Size *byteCount, void *destination);
extern OSStatus (ClearCurrentScrap)(void);
extern OSStatus (ClearScrap)(ScrapRef *inOutScrap);
extern OSStatus (PutScrapFlavor)(ScrapRef scrap, ScrapFlavorType flavorType, ScrapFlavorFlags flavorFlags, Size flavorSize, const void *flavorData);
extern OSStatus (SetScrapPromiseKeeper)(ScrapRef scrap, ScrapPromiseKeeperUPP upp, const void *userData);
extern OSStatus (GetScrapFlavorCount)(ScrapRef scrap, UInt32 *infoCount);
extern OSStatus (GetScrapFlavorInfoList)(ScrapRef scrap, UInt32 *infoCount, ScrapFlavorInfo info[]);
extern OSStatus (CallInScrapPromises)(void);
enum {
    kTXNWantMoviesBit = 0,
    kTXNWantSoundBit = 1,
    kTXNWantGraphicsBit = 2,
    kTXNAlwaysUseQuickDrawTextBit = 3,
    kTXNUseTemporaryMemoryBit = 4,
};
typedef OptionBits TXNInitOptions;
enum {
    kTXNWantMoviesMask = 1,
    kTXNWantSoundMask = 2,
    kTXNWantGraphicsMask = 4,
    kTXNAlwaysUseQuickDrawTextMask = 8,
    kTXNUseTemporaryMemoryMask = 16,
};
enum {
    kTXNDefaultFontSize = 786432,
};
enum {
    kTXNDefaultFontStyle = 0,
};
enum {
    kTXNSetFlushnessBit = 0,
    kTXNSetJustificationBit = 1,
    kTXNUseFontFallBackBit = 2,
    kTXNRotateTextBit = 3,
    kTXNUseVerticalTextBit = 4,
    kTXNDontUpdateBoxRectBit = 5,
    kTXNDontDrawTextBit = 6,
    kTXNUseCGContextRefBit = 7,
    kTXNDontWrapTextBit = 9,
};
typedef OptionBits TXNTextBoxOptions;
enum {
    kTXNSetFlushnessMask = 1,
    kTXNSetJustificationMask = 2,
    kTXNUseFontFallBackMask = 4,
    kTXNRotateTextMask = 8,
    kTXNUseVerticalTextMask = 16,
    kTXNDontUpdateBoxRectMask = 32,
    kTXNDontDrawTextMask = 64,
    kTXNUseCGContextRefMask = 128,
    kTXNDontWrapTextMask = 512,
};
#pragma pack(push, 2)
struct TXNTextBoxOptionsData {
    TXNTextBoxOptions optionTags;
    Fract flushness;
    Fract justification;
    Fixed rotation;
    void *options;
};
#pragma pack(pop)
typedef struct TXNTextBoxOptionsData TXNTextBoxOptionsData;
enum {
    kTXNPictureFile = 'PICT',
    kTXNMovieFile = 'MooV',
    kTXNSoundFile = 'sfil',
};
enum {
    kTXNPictureData = 'PICT',
    kTXNMovieData = 'moov',
    kTXNSoundData = 'snd ',
    kTXNTextAndMultimediaData = 'txtn',
};
#pragma pack(push, 2)
struct TXNMacOSPreferredFontDescription {
    UInt32 fontID;
    Fixed pointSize;
    TextEncoding encoding;
    Style fontStyle;
};
#pragma pack(pop)
typedef struct TXNMacOSPreferredFontDescription TXNMacOSPreferredFontDescription;
extern OSStatus (TXNCreateObject)(const HIRect *iFrameRect, TXNFrameOptions iFrameOptions, TXNObject *oTXNObject);
extern void (TXNDeleteObject)(TXNObject iTXNObject);
extern OSStatus (TXNInitTextension)(const TXNMacOSPreferredFontDescription iDefaultFonts[], ItemCount iCountDefaultFonts, TXNInitOptions iUsageFlags);
extern TXNVersionValue (TXNVersionInformation)(TXNFeatureBits *oFeatureFlags);
extern OSStatus (TXNAttachObjectToWindowRef)(TXNObject iTXNObject, WindowRef iWindowRef);
extern WindowRef (TXNGetWindowRef)(TXNObject iTXNObject);
extern void (TXNKeyDown)(TXNObject iTXNObject, const EventRecord *iEvent);
extern void (TXNAdjustCursor)(TXNObject iTXNObject, RgnHandle ioCursorRgn);
extern void (TXNClick)(TXNObject iTXNObject, const EventRecord *iEvent);
extern void (TXNSelectAll)(TXNObject iTXNObject);
extern void (TXNFocus)(TXNObject iTXNObject, Boolean iBecomingFocused);
extern void (TXNUpdate)(TXNObject iTXNObject);
extern OSStatus (TXNDrawObject)(TXNObject iTXNObject, const HIRect *iClipRect, TXNDrawItems iDrawItems);
extern void (TXNForceUpdate)(TXNObject iTXNObject);
extern UInt32 (TXNGetSleepTicks)(TXNObject iTXNObject);
extern void (TXNIdle)(TXNObject iTXNObject);
extern void (TXNGrowWindow)(TXNObject iTXNObject, const EventRecord *iEvent);
extern void (TXNZoomWindow)(TXNObject iTXNObject, SInt16 iPart);
extern OSStatus (TXNBeginActionGroup)(TXNObject iTXNObject, CFStringRef iActionGroupName);
extern OSStatus (TXNEndActionGroup)(TXNObject iTXNObject);
extern Boolean (TXNCanUndoAction)(TXNObject iTXNObject, CFStringRef *oActionName);
extern Boolean (TXNCanRedoAction)(TXNObject iTXNObject, CFStringRef *oActionName);
extern OSStatus (TXNSetActionNameMapper)(TXNObject iTXNObject, TXNActionNameMapperUPP iStringForKeyProc, const void *iUserData);
extern void (TXNUndo)(TXNObject iTXNObject);
extern void (TXNRedo)(TXNObject iTXNObject);
extern OSStatus (TXNClearUndo)(TXNObject iTXNObject);
extern OSStatus (TXNCut)(TXNObject iTXNObject);
extern OSStatus (TXNCopy)(TXNObject iTXNObject);
extern OSStatus (TXNPaste)(TXNObject iTXNObject);
extern OSStatus (TXNClear)(TXNObject iTXNObject);
extern Boolean (TXNIsScrapPastable)(void);
extern void (TXNGetSelection)(TXNObject iTXNObject, TXNOffset *oStartOffset, TXNOffset *oEndOffset);
extern void (TXNShowSelection)(TXNObject iTXNObject, Boolean iShowEnd);
extern void (TXNShowOffset)(TXNObject iTXNObject, TXNOffset inOffset);
extern Boolean (TXNIsSelectionEmpty)(TXNObject iTXNObject);
extern OSStatus (TXNSetSelection)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset);
extern OSStatus (TXNGetContinuousTypeAttributes)(TXNObject iTXNObject, TXNContinuousFlags *oContinuousFlags, ItemCount iCount, TXNTypeAttributes ioTypeAttributes[]);
extern OSStatus (TXNSetTypeAttributes)(TXNObject iTXNObject, ItemCount iAttrCount, const TXNTypeAttributes iAttributes[], TXNOffset iStartOffset, TXNOffset iEndOffset);
extern OSStatus (TXNSetTXNObjectControls)(TXNObject iTXNObject, Boolean iClearAll, ItemCount iControlCount, const TXNControlTag iControlTags[], const TXNControlData iControlData[]);
extern OSStatus (TXNGetTXNObjectControls)(TXNObject iTXNObject, ItemCount iControlCount, const TXNControlTag iControlTags[], TXNControlData oControlData[]);
extern OSStatus (TXNSetBackground)(TXNObject iTXNObject, const TXNBackground *iBackgroundInfo);
extern OSStatus (TXNEchoMode)(TXNObject iTXNObject, UniChar iEchoCharacter, TextEncoding iEncoding, Boolean iOn);
extern OSStatus (TXNCountRunsInRange)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, ItemCount *oRunCount);
extern OSStatus (TXNGetIndexedRunInfoFromRange)(TXNObject iTXNObject, ItemCount iIndex, TXNOffset iStartOffset, TXNOffset iEndOffset, TXNOffset *oRunStartOffset, TXNOffset *oRunEndOffset, TXNDataType *oRunDataType, ItemCount iTypeAttributeCount, TXNTypeAttributes *ioTypeAttributes);
extern ByteCount (TXNDataSize)(TXNObject iTXNObject);
extern OSStatus (TXNWriteRangeToCFURL)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, CFDictionaryRef iDataOptions, CFDictionaryRef iDocumentAttributes, CFURLRef iFileURL);
extern OSStatus (TXNReadFromCFURL)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, CFDictionaryRef iDataOptions, CFURLRef iFileURL, CFDictionaryRef *oDocumentAttributes);
extern OSStatus (TXNCopyTypeIdentifiersForRange)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, CFArrayRef *oTypeIdentifiersForRange);
extern OSStatus (TXNGetData)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, Handle *oDataHandle);
extern OSStatus (TXNGetDataEncoded)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, Handle *oDataHandle, TXNDataType iEncoding);
extern OSStatus (TXNSetData)(TXNObject iTXNObject, TXNDataType iDataType, const void *iDataPtr, ByteCount iDataSize, TXNOffset iStartOffset, TXNOffset iEndOffset);
extern OSStatus (TXNFlattenObjectToCFDataRef)(TXNObject iTXNObject, TXNDataType iTXNDataType, CFDataRef *oDataRef);
extern OSStatus (TXNRevert)(TXNObject iTXNObject);
extern OSStatus (TXNPageSetup)(TXNObject iTXNObject);
extern OSStatus (TXNPrint)(TXNObject iTXNObject);
extern OSStatus (TXNFind)(TXNObject iTXNObject, const TXNMatchTextRecord *iMatchTextDataPtr, TXNDataType iDataType, TXNMatchOptions iMatchOptions, TXNOffset iStartSearchOffset, TXNOffset iEndSearchOffset, TXNFindUPP iFindProc, SRefCon iRefCon, TXNOffset *oStartMatchOffset, TXNOffset *oEndMatchOffset);
extern OSStatus (TXNDrawUnicodeTextBox)(const UniChar iText[], UniCharCount iLen, Rect *ioBox, ATSUStyle iStyle, const TXNTextBoxOptionsData *iOptions);
extern OSStatus (TXNDrawCFStringTextBox)(CFStringRef iText, Rect *ioBox, ATSUStyle iStyle, const TXNTextBoxOptionsData *iOptions);
extern OSStatus (TXNGetLineCount)(TXNObject iTXNObject, ItemCount *oLineTotal);
extern OSStatus (TXNGetLineMetrics)(TXNObject iTXNObject, unsigned long iLineNumber, Fixed *oLineWidth, Fixed *oLineHeight);
extern ItemCount (TXNGetChangeCount)(TXNObject iTXNObject);
extern OSStatus (TXNGetCountForActionType)(TXNObject iTXNObject, CFStringRef iActionTypeName, ItemCount *oCount);
extern OSStatus (TXNClearCountForActionType)(TXNObject iTXNObject, CFStringRef iActionTypeName);
extern void (TXNSetHIRectBounds)(TXNObject iTXNObject, const HIRect *iViewRect, const HIRect *iDestinationRect, Boolean iUpdate);
extern OSStatus (TXNGetHIRect)(TXNObject iTXNObject, TXNRectKey iTXNRectKey, HIRect *oRectangle);
extern void (TXNResizeFrame)(TXNObject iTXNObject, UInt32 iWidth, UInt32 iHeight, TXNFrameID iTXNFrameID);
extern void (TXNSetFrameBounds)(TXNObject iTXNObject, SInt32 iTop, SInt32 iLeft, SInt32 iBottom, SInt32 iRight, TXNFrameID iTXNFrameID);
extern void (TXNGetViewRect)(TXNObject iTXNObject, Rect *oViewRect);
extern void (TXNRecalcTextLayout)(TXNObject iTXNObject);
extern OSStatus (TXNScroll)(TXNObject iTXNObject, TXNScrollUnit iVerticalScrollUnit, TXNScrollUnit iHorizontalScrollUnit, long *ioVerticalDelta, long *ioHorizontalDelta);
extern void (TXNRegisterScrollInfoProc)(TXNObject iTXNObject, TXNScrollInfoUPP iTXNScrollInfoUPP, SRefCon iRefCon);
extern OSStatus (TXNSetScrollbarState)(TXNObject iTXNObject, TXNScrollBarState iActiveState);
extern OSStatus (TXNHIPointToOffset)(TXNObject iTXNObject, const HIPoint *iHIPoint, TXNOffset *oOffset);
extern OSStatus (TXNOffsetToHIPoint)(TXNObject iTXNObject, TXNOffset iOffset, HIPoint *oHIPoint);
extern OSErr (TXNDragTracker)(TXNObject iTXNObject, TXNFrameID iTXNFrameID, DragTrackingMessage iMessage, WindowRef iWindow, DragReference iDragReference, Boolean iDifferentObjectSameWindow);
extern OSErr (TXNDragReceiver)(TXNObject iTXNObject, TXNFrameID iTXNFrameID, WindowRef iWindow, DragReference iDragReference, Boolean iDifferentObjectSameWindow);
extern OSStatus (TXNSetCommandEventSupport)(TXNObject iTXNObject, TXNCommandEventSupportOptions iOptions);
extern OSStatus (TXNGetCommandEventSupport)(TXNObject iTXNObject, TXNCommandEventSupportOptions *oOptions);
extern OSStatus (TXNSetSpellCheckAsYouType)(TXNObject iTXNObject, Boolean iActivate);
extern Boolean (TXNGetSpellCheckAsYouType)(TXNObject iTXNObject);
extern OSStatus (TXNSetEventTarget)(TXNObject iTXNObject, HIObjectRef iEventTarget);
extern OSStatus (TXNGetEventTarget)(TXNObject iTXNObject, HIObjectRef *oEventTarget);
extern OSStatus (TXNSetContextualMenuSetup)(TXNObject iTXNObject, TXNContextualMenuSetupUPP iMenuSetupProc, const void *iUserData);
extern OSStatus (TXNGetAccessibilityHIObject)(TXNObject iTXNObject, HIObjectRef *oHIObjectRef);
struct OpaqueTXNFontMenuObject;
typedef struct OpaqueTXNFontMenuObject *TXNFontMenuObject;
enum {
    kTXNKeyboardSyncStateTag = 'kbsy',
};
enum {
    kTXNSyncKeyboard = 0,
    kTXNNoSyncKeyboard = 1,
};
enum {
    kTXNNoKeyboardSyncBit = 6,
};
enum {
    kTXNNoKeyboardSyncMask = 64,
};
extern void (TXNSetViewRect)(TXNObject iTXNObject, const Rect *iViewRect);
extern OSStatus (TXNNewObject)(const FSSpec *iFileSpec, WindowRef iWindow, const Rect *iFrame, TXNFrameOptions iFrameOptions, TXNFrameType iFrameType, TXNFileType iFileType, TXNPermanentTextEncodingType iPermanentEncoding, TXNObject *oTXNObject, TXNFrameID *oTXNFrameID, TXNObjectRefcon iRefCon);
extern void (TXNTerminateTextension)(void);
extern OSStatus (TXNSetDataFromFile)(TXNObject iTXNObject, SInt16 iFileRefNum, OSType iFileType, ByteCount iFileLength, TXNOffset iStartOffset, TXNOffset iEndOffset);
extern OSStatus (TXNConvertToPublicScrap)(void);
extern OSStatus (TXNConvertFromPublicScrap)(void);
extern void (TXNDraw)(TXNObject iTXNObject, GWorldPtr iDrawPort);
extern OSStatus (TXNAttachObjectToWindow)(TXNObject iTXNObject, GWorldPtr iWindow, Boolean iIsActualWindow);
extern Boolean (TXNIsObjectAttachedToWindow)(TXNObject iTXNObject);
extern OSStatus (TXNIsObjectAttachedToSpecificWindow)(TXNObject iTXNObject, WindowRef iWindow, Boolean *oAttached);
extern void (TXNSetRectBounds)(TXNObject iTXNObject, const Rect *iViewRect, const TXNLongRect *iDestinationRect, Boolean iUpdate);
extern OSStatus (TXNGetRectBounds)(TXNObject iTXNObject, Rect *oViewRect, TXNLongRect *oDestinationRect, TXNLongRect *oTextRect);
extern OSStatus (TXNActivate)(TXNObject iTXNObject, TXNFrameID iTXNFrameID, TXNScrollBarState iActiveState);
extern OSStatus (TXNPointToOffset)(TXNObject iTXNObject, Point iPoint, TXNOffset *oOffset);
extern OSStatus (TXNOffsetToPoint)(TXNObject iTXNObject, TXNOffset iOffset, Point *oPoint);
extern Boolean (TXNCanUndo)(TXNObject iTXNObject, TXNActionKey *oTXNActionKey);
extern Boolean (TXNCanRedo)(TXNObject iTXNObject, TXNActionKey *oTXNActionKey);
extern OSStatus (TXNGetActionChangeCount)(TXNObject iTXNObject, TXNCountOptions iOptions, ItemCount *oCount);
extern OSStatus (TXNClearActionChangeCount)(TXNObject iTXNObject, TXNCountOptions iOptions);
extern OSStatus (TXNSetDataFromCFURLRef)(TXNObject iTXNObject, CFURLRef iURL, TXNOffset iStartOffset, TXNOffset iEndOffset);
extern OSStatus (TXNSave)(TXNObject iTXNObject, TXNFileType iType, OSType iResType, TXNPermanentTextEncodingType iPermanentEncoding, const FSSpec *iFileSpecification, SInt16 iDataReference, SInt16 iResourceReference);
extern OSStatus (TXNNewFontMenuObject)(MenuRef iFontMenuHandle, SInt16 iMenuID, SInt16 iStartHierMenuID, TXNFontMenuObject *oTXNFontMenuObject);
extern OSStatus (TXNGetFontMenuHandle)(TXNFontMenuObject iTXNFontMenuObject, MenuRef *oFontMenuHandle);
extern OSStatus (TXNDisposeFontMenuObject)(TXNFontMenuObject iTXNFontMenuObject);
extern OSStatus (TXNDoFontMenuSelection)(TXNObject iTXNObject, TXNFontMenuObject iTXNFontMenuObject, SInt16 iMenuID, SInt16 iMenuItem);
extern OSStatus (TXNPrepareFontMenu)(TXNObject iTXNObject, TXNFontMenuObject iTXNFontMenuObject);
extern OSStatus (TXNSetFontDefaults)(TXNObject iTXNObject, ItemCount iCount, const TXNMacOSPreferredFontDescription iFontDefaults[]);
extern OSStatus (TXNGetFontDefaults)(TXNObject iTXNObject, ItemCount *ioCount, TXNMacOSPreferredFontDescription oFontDefaults[]);
extern OSStatus (HMGetHelpMenu)(MenuRef *outHelpMenu, MenuItemIndex *outFirstCustomItemIndex);
extern OSStatus (HMSetControlHelpContent)(ControlRef inControl, const HMHelpContentRec *inContent);
extern OSStatus (HMGetControlHelpContent)(ControlRef inControl, HMHelpContentRec *outContent);
extern OSStatus (HMSetWindowHelpContent)(WindowRef inWindow, const HMHelpContentRec *inContent);
extern OSStatus (HMGetWindowHelpContent)(WindowRef inWindow, HMHelpContentRec *outContent);
extern OSStatus (HMSetMenuItemHelpContent)(MenuRef inMenu, MenuItemIndex inItem, const HMHelpContentRec *inContent);
extern OSStatus (HMGetMenuItemHelpContent)(MenuRef inMenu, MenuItemIndex inItem, HMHelpContentRec *outContent);
extern OSStatus (HMInstallControlContentCallback)(ControlRef inControl, HMControlContentUPP inContentUPP);
extern OSStatus (HMInstallWindowContentCallback)(WindowRef inWindow, HMWindowContentUPP inContentUPP);
extern OSStatus (HMInstallMenuTitleContentCallback)(MenuRef inMenu, HMMenuTitleContentUPP inContentUPP);
extern OSStatus (HMInstallMenuItemContentCallback)(MenuRef inMenu, HMMenuItemContentUPP inContentUPP);
extern OSStatus (HMGetControlContentCallback)(ControlRef inControl, HMControlContentUPP *outContentUPP);
extern OSStatus (HMGetWindowContentCallback)(WindowRef inWindow, HMWindowContentUPP *outContentUPP);
extern OSStatus (HMGetMenuTitleContentCallback)(MenuRef inMenu, HMMenuTitleContentUPP *outContentUPP);
extern OSStatus (HMGetMenuItemContentCallback)(MenuRef inMenu, HMMenuItemContentUPP *outContentUPP);
extern Boolean (HMAreHelpTagsDisplayed)(void);
extern OSStatus (HMSetHelpTagsDisplayed)(Boolean inDisplayTags);
extern OSStatus (HMSetTagDelay)(Duration inDelay);
extern OSStatus (HMGetTagDelay)(Duration *outDelay);
extern OSStatus (HMDisplayTag)(const HMHelpContentRec *inContent);
extern OSStatus (HMHideTag)(void);
extern OSStatus (HMHideTagWithOptions)(OptionBits inOptions);
extern OSStatus (HMSetMenuHelpFromBalloonRsrc)(MenuRef inMenu, SInt16 inHmnuRsrcID);
extern OSStatus (HMSetDialogHelpFromBalloonRsrc)(DialogRef inDialog, SInt16 inHdlgRsrcID, SInt16 inItemStart);
extern OSStatus (CreatePushButtonControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, ControlRef *outControl);
extern OSStatus (CreatePushButtonWithIconControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, ControlButtonContentInfo *icon, ControlPushButtonIconAlignment iconAlignment, ControlRef *outControl);
extern OSStatus (CreateCheckBoxControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, SInt32 initialValue, Boolean autoToggle, ControlRef *outControl);
extern OSStatus (CreateRadioButtonControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, SInt32 initialValue, Boolean autoToggle, ControlRef *outControl);
extern OSStatus (CreateRadioGroupControl)(WindowRef window, const Rect *boundsRect, ControlRef *outControl);
extern OSStatus (CreateBevelButtonControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, ControlBevelThickness thickness, ControlBevelButtonBehavior behavior, ControlButtonContentInfoPtr info, MenuID menuID, ControlBevelButtonMenuBehavior menuBehavior, ControlBevelButtonMenuPlacement menuPlacement, ControlRef *outControl);
extern OSErr (GetBevelButtonMenuValue)(ControlRef inButton, MenuItemIndex *outValue);
extern OSErr (SetBevelButtonMenuValue)(ControlRef inButton, MenuItemIndex inValue);
extern OSErr (GetBevelButtonMenuHandle)(ControlRef inButton, MenuHandle *outHandle);
extern OSErr (GetBevelButtonContentInfo)(ControlRef inButton, ControlButtonContentInfoPtr outContent);
extern OSErr (SetBevelButtonContentInfo)(ControlRef inButton, ControlButtonContentInfoPtr inContent);
extern OSErr (SetBevelButtonTransform)(ControlRef inButton, IconTransformType transform);
extern OSErr (SetBevelButtonGraphicAlignment)(ControlRef inButton, ControlButtonGraphicAlignment inAlign, SInt16 inHOffset, SInt16 inVOffset);
extern OSErr (SetBevelButtonTextAlignment)(ControlRef inButton, ControlButtonTextAlignment inAlign, SInt16 inHOffset);
extern OSErr (SetBevelButtonTextPlacement)(ControlRef inButton, ControlButtonTextPlacement inWhere);
extern OSStatus (CreateRoundButtonControl)(WindowRef inWindow, const Rect *inBoundsRect, ControlRoundButtonSize inSize, ControlButtonContentInfo *inContent, ControlRef *outControl);
extern OSStatus (CreateClockControl)(WindowRef window, const Rect *boundsRect, ControlClockType clockType, ControlClockFlags clockFlags, ControlRef *outControl);
extern OSStatus (HIComboBoxCreate)(const HIRect *boundsRect, CFStringRef text, const ControlFontStyleRec *style, CFArrayRef list, OptionBits inAttributes, HIViewRef *outComboBox);
extern ItemCount (HIComboBoxGetItemCount)(HIViewRef inComboBox);
extern OSStatus (HIComboBoxInsertTextItemAtIndex)(HIViewRef inComboBox, CFIndex inIndex, CFStringRef inText);
extern OSStatus (HIComboBoxAppendTextItem)(HIViewRef inComboBox, CFStringRef inText, CFIndex *outIndex);
extern OSStatus (HIComboBoxCopyTextItemAtIndex)(HIViewRef inComboBox, CFIndex inIndex, CFStringRef *outString);
extern OSStatus (HIComboBoxRemoveItemAtIndex)(HIViewRef inComboBox, CFIndex inIndex);
extern OSStatus (HIComboBoxChangeAttributes)(HIViewRef inComboBox, OptionBits inAttributesToSet, OptionBits inAttributesToClear);
extern OSStatus (HIComboBoxGetAttributes)(HIViewRef inComboBox, OptionBits *outAttributes);
extern Boolean (HIComboBoxIsListVisible)(HIViewRef inComboBox);
extern OSStatus (HIComboBoxSetListVisible)(HIViewRef inComboBox, Boolean inVisible);
extern OSStatus (CreateGroupBoxControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, Boolean primary, ControlRef *outControl);
extern OSStatus (CreateCheckGroupBoxControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, SInt32 initialValue, Boolean primary, Boolean autoToggle, ControlRef *outControl);
extern OSStatus (CreatePopupGroupBoxControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, Boolean primary, MenuID menuID, Boolean variableWidth, SInt16 titleWidth, SInt16 titleJustification, Style titleStyle, ControlRef *outControl);
extern OSStatus (CreatePlacardControl)(WindowRef window, const Rect *boundsRect, ControlRef *outControl);
extern OSStatus (CreateWindowHeaderControl)(WindowRef window, const Rect *boundsRect, Boolean isListHeader, ControlRef *outControl);
extern OSStatus (CreateUserPaneControl)(WindowRef window, const Rect *boundsRect, UInt32 features, ControlRef *outControl);
typedef void (*ControlUserPaneBackgroundProcPtr)(ControlRef, ControlBackgroundPtr);
typedef ControlUserPaneBackgroundProcPtr ControlUserPaneBackgroundUPP;
extern ControlUserPaneBackgroundUPP (NewControlUserPaneBackgroundUPP)(ControlUserPaneBackgroundProcPtr userRoutine);
extern void (DisposeControlUserPaneBackgroundUPP)(ControlUserPaneBackgroundUPP userUPP);
extern void (InvokeControlUserPaneBackgroundUPP)(ControlRef control, ControlBackgroundPtr info, ControlUserPaneBackgroundUPP userUPP);
extern OSStatus (CreateDataBrowserControl)(WindowRef window, const Rect *boundsRect, DataBrowserViewStyle style, ControlRef *outControl);
extern OSStatus (GetDataBrowserViewStyle)(ControlRef browser, DataBrowserViewStyle *style);
extern OSStatus (SetDataBrowserViewStyle)(ControlRef browser, DataBrowserViewStyle style);
extern OSStatus (DataBrowserChangeAttributes)(ControlRef inDataBrowser, OptionBits inAttributesToSet, OptionBits inAttributesToClear);
extern OSStatus (DataBrowserGetAttributes)(ControlRef inDataBrowser, OptionBits *outAttributes);
extern OSStatus (DataBrowserSetMetric)(ControlRef inDataBrowser, DataBrowserMetric inMetric, Boolean inUseDefaultValue, CGFloat inValue);
extern OSStatus (DataBrowserGetMetric)(ControlRef inDataBrowser, DataBrowserMetric inMetric, Boolean *outUsingDefaultValue, CGFloat *outValue);
extern OSStatus (AddDataBrowserItems)(ControlRef browser, DataBrowserItemID container, ItemCount numItems, const DataBrowserItemID *items, DataBrowserPropertyID preSortProperty);
extern OSStatus (RemoveDataBrowserItems)(ControlRef browser, DataBrowserItemID container, ItemCount numItems, const DataBrowserItemID *items, DataBrowserPropertyID preSortProperty);
extern OSStatus (UpdateDataBrowserItems)(ControlRef browser, DataBrowserItemID container, ItemCount numItems, const DataBrowserItemID *items, DataBrowserPropertyID preSortProperty, DataBrowserPropertyID propertyID);
extern Boolean (EnableDataBrowserEditCommand)(ControlRef browser, DataBrowserEditCommand command);
extern OSStatus (ExecuteDataBrowserEditCommand)(ControlRef browser, DataBrowserEditCommand command);
extern OSStatus (GetDataBrowserSelectionAnchor)(ControlRef browser, DataBrowserItemID *first, DataBrowserItemID *last);
extern OSStatus (MoveDataBrowserSelectionAnchor)(ControlRef browser, DataBrowserSelectionAnchorDirection direction, Boolean extendSelection);
extern OSStatus (OpenDataBrowserContainer)(ControlRef browser, DataBrowserItemID container);
extern OSStatus (CloseDataBrowserContainer)(ControlRef browser, DataBrowserItemID container);
extern OSStatus (SortDataBrowserContainer)(ControlRef browser, DataBrowserItemID container, Boolean sortChildren);
extern OSStatus (GetDataBrowserItems)(ControlRef browser, DataBrowserItemID container, Boolean recurse, DataBrowserItemState state, Handle items);
extern OSStatus (GetDataBrowserItemCount)(ControlRef browser, DataBrowserItemID container, Boolean recurse, DataBrowserItemState state, ItemCount *numItems);
extern OSStatus (ForEachDataBrowserItem)(ControlRef browser, DataBrowserItemID container, Boolean recurse, DataBrowserItemState state, DataBrowserItemUPP callback, void *clientData);
extern Boolean (IsDataBrowserItemSelected)(ControlRef browser, DataBrowserItemID item);
extern OSStatus (GetDataBrowserItemState)(ControlRef browser, DataBrowserItemID item, DataBrowserItemState *state);
extern OSStatus (RevealDataBrowserItem)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID propertyID, DataBrowserRevealOptions options);
extern OSStatus (SetDataBrowserSelectedItems)(ControlRef browser, ItemCount numItems, const DataBrowserItemID *items, DataBrowserSetOption operation);
extern OSStatus (SetDataBrowserUserState)(ControlRef browser, CFDictionaryRef stateInfo);
extern OSStatus (GetDataBrowserUserState)(ControlRef browser, CFDictionaryRef *stateInfo);
extern OSStatus (SetDataBrowserActiveItems)(ControlRef browser, Boolean active);
extern OSStatus (GetDataBrowserActiveItems)(ControlRef browser, Boolean *active);
extern OSStatus (SetDataBrowserScrollBarInset)(ControlRef browser, Rect *insetRect);
extern OSStatus (GetDataBrowserScrollBarInset)(ControlRef browser, Rect *insetRect);
extern OSStatus (SetDataBrowserTarget)(ControlRef browser, DataBrowserItemID target);
extern OSStatus (GetDataBrowserTarget)(ControlRef browser, DataBrowserItemID *target);
extern OSStatus (SetDataBrowserSortOrder)(ControlRef browser, DataBrowserSortOrder order);
extern OSStatus (GetDataBrowserSortOrder)(ControlRef browser, DataBrowserSortOrder *order);
extern OSStatus (SetDataBrowserScrollPosition)(ControlRef browser, UInt32 top, UInt32 left);
extern OSStatus (GetDataBrowserScrollPosition)(ControlRef browser, UInt32 *top, UInt32 *left);
extern OSStatus (SetDataBrowserHasScrollBars)(ControlRef browser, Boolean horiz, Boolean vert);
extern OSStatus (GetDataBrowserHasScrollBars)(ControlRef browser, Boolean *horiz, Boolean *vert);
extern OSStatus (SetDataBrowserSortProperty)(ControlRef browser, DataBrowserPropertyID property);
extern OSStatus (GetDataBrowserSortProperty)(ControlRef browser, DataBrowserPropertyID *property);
extern OSStatus (SetDataBrowserSelectionFlags)(ControlRef browser, DataBrowserSelectionFlags selectionFlags);
extern OSStatus (GetDataBrowserSelectionFlags)(ControlRef browser, DataBrowserSelectionFlags *selectionFlags);
extern OSStatus (SetDataBrowserPropertyFlags)(ControlRef browser, DataBrowserPropertyID property, DataBrowserPropertyFlags flags);
extern OSStatus (GetDataBrowserPropertyFlags)(ControlRef browser, DataBrowserPropertyID property, DataBrowserPropertyFlags *flags);
extern OSStatus (SetDataBrowserEditText)(ControlRef browser, CFStringRef text);
extern OSStatus (CopyDataBrowserEditText)(ControlRef browser, CFStringRef *text);
extern OSStatus (GetDataBrowserEditText)(ControlRef browser, CFMutableStringRef text);
extern OSStatus (SetDataBrowserEditItem)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property);
extern OSStatus (GetDataBrowserEditItem)(ControlRef browser, DataBrowserItemID *item, DataBrowserPropertyID *property);
extern OSStatus (GetDataBrowserItemPartBounds)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserPropertyPart part, Rect *bounds);
extern OSStatus (SetDataBrowserItemDataIcon)(DataBrowserItemDataRef itemData, IconRef theData);
extern OSStatus (GetDataBrowserItemDataIcon)(DataBrowserItemDataRef itemData, IconRef *theData);
extern OSStatus (SetDataBrowserItemDataText)(DataBrowserItemDataRef itemData, CFStringRef theData);
extern OSStatus (GetDataBrowserItemDataText)(DataBrowserItemDataRef itemData, CFStringRef *theData);
extern OSStatus (SetDataBrowserItemDataValue)(DataBrowserItemDataRef itemData, SInt32 theData);
extern OSStatus (GetDataBrowserItemDataValue)(DataBrowserItemDataRef itemData, SInt32 *theData);
extern OSStatus (SetDataBrowserItemDataMinimum)(DataBrowserItemDataRef itemData, SInt32 theData);
extern OSStatus (GetDataBrowserItemDataMinimum)(DataBrowserItemDataRef itemData, SInt32 *theData);
extern OSStatus (SetDataBrowserItemDataMaximum)(DataBrowserItemDataRef itemData, SInt32 theData);
extern OSStatus (GetDataBrowserItemDataMaximum)(DataBrowserItemDataRef itemData, SInt32 *theData);
extern OSStatus (SetDataBrowserItemDataBooleanValue)(DataBrowserItemDataRef itemData, Boolean theData);
extern OSStatus (GetDataBrowserItemDataBooleanValue)(DataBrowserItemDataRef itemData, Boolean *theData);
extern OSStatus (SetDataBrowserItemDataMenuRef)(DataBrowserItemDataRef itemData, MenuRef theData);
extern OSStatus (GetDataBrowserItemDataMenuRef)(DataBrowserItemDataRef itemData, MenuRef *theData);
extern OSStatus (SetDataBrowserItemDataRGBColor)(DataBrowserItemDataRef itemData, const RGBColor *theData);
extern OSStatus (GetDataBrowserItemDataRGBColor)(DataBrowserItemDataRef itemData, RGBColor *theData);
extern OSStatus (SetDataBrowserItemDataDrawState)(DataBrowserItemDataRef itemData, ThemeDrawState theData);
extern OSStatus (GetDataBrowserItemDataDrawState)(DataBrowserItemDataRef itemData, ThemeDrawState *theData);
extern OSStatus (SetDataBrowserItemDataButtonValue)(DataBrowserItemDataRef itemData, ThemeButtonValue theData);
extern OSStatus (GetDataBrowserItemDataButtonValue)(DataBrowserItemDataRef itemData, ThemeButtonValue *theData);
extern OSStatus (SetDataBrowserItemDataIconTransform)(DataBrowserItemDataRef itemData, IconTransformType theData);
extern OSStatus (GetDataBrowserItemDataIconTransform)(DataBrowserItemDataRef itemData, IconTransformType *theData);
extern OSStatus (SetDataBrowserItemDataDateTime)(DataBrowserItemDataRef itemData, SInt32 theData);
extern OSStatus (GetDataBrowserItemDataDateTime)(DataBrowserItemDataRef itemData, SInt32 *theData);
extern OSStatus (SetDataBrowserItemDataLongDateTime)(DataBrowserItemDataRef itemData, const LongDateTime *theData);
extern OSStatus (GetDataBrowserItemDataLongDateTime)(DataBrowserItemDataRef itemData, LongDateTime *theData);
extern OSStatus (SetDataBrowserItemDataItemID)(DataBrowserItemDataRef itemData, DataBrowserItemID theData);
extern OSStatus (GetDataBrowserItemDataItemID)(DataBrowserItemDataRef itemData, DataBrowserItemID *theData);
extern OSStatus (GetDataBrowserItemDataProperty)(DataBrowserItemDataRef itemData, DataBrowserPropertyID *theData);
extern OSStatus (InitDataBrowserCallbacks)(DataBrowserCallbacks *callbacks);
extern OSStatus (GetDataBrowserCallbacks)(ControlRef browser, DataBrowserCallbacks *callbacks);
extern OSStatus (SetDataBrowserCallbacks)(ControlRef browser, const DataBrowserCallbacks *callbacks);
extern OSStatus (InitDataBrowserCustomCallbacks)(DataBrowserCustomCallbacks *callbacks);
extern OSStatus (GetDataBrowserCustomCallbacks)(ControlRef browser, DataBrowserCustomCallbacks *callbacks);
extern OSStatus (SetDataBrowserCustomCallbacks)(ControlRef browser, const DataBrowserCustomCallbacks *callbacks);
extern OSStatus (RemoveDataBrowserTableViewColumn)(ControlRef browser, DataBrowserTableViewColumnID column);
extern OSStatus (GetDataBrowserTableViewColumnCount)(ControlRef browser, UInt32 *numColumns);
extern OSStatus (SetDataBrowserTableViewHiliteStyle)(ControlRef browser, DataBrowserTableViewHiliteStyle hiliteStyle);
extern OSStatus (GetDataBrowserTableViewHiliteStyle)(ControlRef browser, DataBrowserTableViewHiliteStyle *hiliteStyle);
extern OSStatus (SetDataBrowserTableViewRowHeight)(ControlRef browser, UInt16 height);
extern OSStatus (GetDataBrowserTableViewRowHeight)(ControlRef browser, UInt16 *height);
extern OSStatus (SetDataBrowserTableViewColumnWidth)(ControlRef browser, UInt16 width);
extern OSStatus (GetDataBrowserTableViewColumnWidth)(ControlRef browser, UInt16 *width);
extern OSStatus (SetDataBrowserTableViewItemRowHeight)(ControlRef browser, DataBrowserItemID item, UInt16 height);
extern OSStatus (GetDataBrowserTableViewItemRowHeight)(ControlRef browser, DataBrowserItemID item, UInt16 *height);
extern OSStatus (SetDataBrowserTableViewNamedColumnWidth)(ControlRef browser, DataBrowserTableViewColumnID column, UInt16 width);
extern OSStatus (GetDataBrowserTableViewNamedColumnWidth)(ControlRef browser, DataBrowserTableViewColumnID column, UInt16 *width);
extern OSStatus (SetDataBrowserTableViewGeometry)(ControlRef browser, Boolean variableWidthColumns, Boolean variableHeightRows);
extern OSStatus (GetDataBrowserTableViewGeometry)(ControlRef browser, Boolean *variableWidthColumns, Boolean *variableHeightRows);
extern OSStatus (GetDataBrowserTableViewItemID)(ControlRef browser, DataBrowserTableViewRowIndex row, DataBrowserItemID *item);
extern OSStatus (SetDataBrowserTableViewItemRow)(ControlRef browser, DataBrowserItemID item, DataBrowserTableViewRowIndex row);
extern OSStatus (GetDataBrowserTableViewItemRow)(ControlRef browser, DataBrowserItemID item, DataBrowserTableViewRowIndex *row);
extern OSStatus (SetDataBrowserTableViewColumnPosition)(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserTableViewColumnIndex position);
extern OSStatus (GetDataBrowserTableViewColumnPosition)(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserTableViewColumnIndex *position);
extern OSStatus (GetDataBrowserTableViewColumnProperty)(ControlRef browser, DataBrowserTableViewColumnIndex column, DataBrowserTableViewColumnID *property);
extern OSStatus (AutoSizeDataBrowserListViewColumns)(ControlRef browser);
extern OSStatus (AddDataBrowserListViewColumn)(ControlRef browser, DataBrowserListViewColumnDesc *columnDesc, DataBrowserTableViewColumnIndex position);
extern OSStatus (GetDataBrowserListViewHeaderDesc)(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserListViewHeaderDesc *desc);
extern OSStatus (SetDataBrowserListViewHeaderDesc)(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserListViewHeaderDesc *desc);
extern OSStatus (SetDataBrowserListViewHeaderBtnHeight)(ControlRef browser, UInt16 height);
extern OSStatus (GetDataBrowserListViewHeaderBtnHeight)(ControlRef browser, UInt16 *height);
extern OSStatus (SetDataBrowserListViewUsePlainBackground)(ControlRef browser, Boolean usePlainBackground);
extern OSStatus (GetDataBrowserListViewUsePlainBackground)(ControlRef browser, Boolean *usePlainBackground);
extern OSStatus (SetDataBrowserListViewDisclosureColumn)(ControlRef browser, DataBrowserTableViewColumnID column, Boolean expandableRows);
extern OSStatus (GetDataBrowserListViewDisclosureColumn)(ControlRef browser, DataBrowserTableViewColumnID *column, Boolean *expandableRows);
extern OSStatus (GetDataBrowserColumnViewPath)(ControlRef browser, Handle path);
extern OSStatus (GetDataBrowserColumnViewPathLength)(ControlRef browser, UInt32 *pathLength);
extern OSStatus (SetDataBrowserColumnViewPath)(ControlRef browser, UInt32 length, const DataBrowserItemID *path);
extern OSStatus (SetDataBrowserColumnViewDisplayType)(ControlRef browser, DataBrowserPropertyType propertyType);
extern OSStatus (GetDataBrowserColumnViewDisplayType)(ControlRef browser, DataBrowserPropertyType *propertyType);
extern OSStatus (AXUIElementGetDataBrowserItemInfo)(AXUIElementRef inElement, ControlRef inDataBrowser, UInt32 inDesiredInfoVersion, DataBrowserAccessibilityItemInfo *outInfo);
extern AXUIElementRef (AXUIElementCreateWithDataBrowserAndItemInfo)(ControlRef inDataBrowser, const DataBrowserAccessibilityItemInfo *inInfo);
extern OSStatus (CreateDisclosureButtonControl)(WindowRef inWindow, const Rect *inBoundsRect, SInt32 inValue, Boolean inAutoToggles, ControlRef *outControl);
extern OSStatus (CreateDisclosureTriangleControl)(WindowRef inWindow, const Rect *inBoundsRect, ControlDisclosureTriangleOrientation inOrientation, CFStringRef inTitle, SInt32 inInitialValue, Boolean inDrawTitle, Boolean inAutoToggles, ControlRef *outControl);
extern OSErr (SetDisclosureTriangleLastValue)(HIViewRef inDisclosureTriangle, SInt16 inValue);
extern OSStatus (HIDisclosureTriangleSetDisplaysTitle)(HIViewRef inDisclosureTriangle, Boolean inDisplaysTitle);
extern Boolean (HIDisclosureTriangleGetDisplaysTitle)(HIViewRef inDisclosureTriangle);
extern OSStatus (HIImageViewCreate)(CGImageRef inImage, HIViewRef *outView);
extern OSStatus (HIImageViewSetOpaque)(HIViewRef inView, Boolean inOpaque);
extern Boolean (HIImageViewIsOpaque)(HIViewRef inView);
extern OSStatus (HIImageViewSetAlpha)(HIViewRef inView, CGFloat inAlpha);
extern CGFloat (HIImageViewGetAlpha)(HIViewRef inView);
extern OSStatus (HIImageViewSetScaleToFit)(HIViewRef inView, Boolean inScaleToFit);
extern Boolean (HIImageViewGetScaleToFit)(HIViewRef inView);
extern OSStatus (HIImageViewSetImage)(HIViewRef inView, CGImageRef inImage);
extern CGImageRef (HIImageViewCopyImage)(HIViewRef inView);
extern OSStatus (HIImageViewSetAutoTransform)(HIViewRef inView, HIImageViewAutoTransformOptions inOptions);
extern HIImageViewAutoTransformOptions (HIImageViewGetAutoTransform)(HIViewRef inView);
extern OSStatus (CreateIconControl)(WindowRef inWindow, const Rect *inBoundsRect, const ControlButtonContentInfo *inIconContent, Boolean inDontTrack, ControlRef *outControl);
extern OSStatus (CreateImageWellControl)(WindowRef window, const Rect *boundsRect, const ControlButtonContentInfo *info, ControlRef *outControl);
extern OSErr (GetImageWellContentInfo)(ControlRef inButton, ControlButtonContentInfoPtr outContent);
extern OSErr (SetImageWellContentInfo)(ControlRef inButton, ControlButtonContentInfoPtr inContent);
extern OSErr (SetImageWellTransform)(ControlRef inButton, IconTransformType inTransform);
extern OSStatus (CreateLittleArrowsControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, SInt32 increment, ControlRef *outControl);
extern MenuRef (HIMenuViewGetMenu)(HIViewRef inView);
extern OSStatus (CreatePopupButtonControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, MenuID menuID, Boolean variableWidth, SInt16 titleWidth, SInt16 titleJustification, Style titleStyle, ControlRef *outControl);
extern OSStatus (CreatePopupArrowControl)(WindowRef window, const Rect *boundsRect, ControlPopupArrowOrientation orientation, ControlPopupArrowSize size, ControlRef *outControl);
extern OSStatus (CreateProgressBarControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, Boolean indeterminate, ControlRef *outControl);
extern OSStatus (CreateChasingArrowsControl)(WindowRef window, const Rect *boundsRect, ControlRef *outControl);
extern OSStatus (CreateRelevanceBarControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, ControlRef *outControl);
extern OSStatus (CreateScrollBarControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, SInt32 viewSize, Boolean liveTracking, ControlActionUPP liveTrackingProc, ControlRef *outControl);
extern OSStatus (HIScrollViewCreate)(OptionBits inOptions, HIViewRef *outView);
extern OSStatus (HIScrollViewSetScrollBarAutoHide)(HIViewRef inView, Boolean inAutoHide);
extern Boolean (HIScrollViewGetScrollBarAutoHide)(HIViewRef inView);
extern OSStatus (HIScrollViewNavigate)(HIViewRef inView, HIScrollViewAction inAction);
extern Boolean (HIScrollViewCanNavigate)(HIViewRef inView, HIScrollViewAction inAction);
extern OSStatus (HISearchFieldCreate)(const HIRect *inBounds, OptionBits inAttributes, MenuRef inSearchMenu, CFStringRef inDescriptiveText, HIViewRef *outRef);
extern OSStatus (HISearchFieldSetSearchMenu)(HIViewRef inSearchField, MenuRef inSearchMenu);
extern OSStatus (HISearchFieldGetSearchMenu)(HIViewRef inSearchField, MenuRef *outSearchMenu);
extern OSStatus (HISearchFieldChangeAttributes)(HIViewRef inSearchField, OptionBits inAttributesToSet, OptionBits inAttributesToClear);
extern OSStatus (HISearchFieldGetAttributes)(HIViewRef inSearchField, OptionBits *outAttributes);
extern OSStatus (HISearchFieldSetDescriptiveText)(HIViewRef inSearchField, CFStringRef inDescription);
extern OSStatus (HISearchFieldCopyDescriptiveText)(HIViewRef inSearchField, CFStringRef *outDescription);
extern OSStatus (HISegmentedViewCreate)(const HIRect *inBounds, HIViewRef *outRef);
extern OSStatus (HISegmentedViewSetSegmentCount)(HIViewRef inSegmentedView, UInt32 inSegmentCount);
extern UInt32 (HISegmentedViewGetSegmentCount)(HIViewRef inSegmentedView);
extern OSStatus (HISegmentedViewSetSegmentBehavior)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, HISegmentBehavior inBehavior);
extern HISegmentBehavior (HISegmentedViewGetSegmentBehavior)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);
extern OSStatus (HISegmentedViewChangeSegmentAttributes)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, OptionBits inAttributesToSet, OptionBits inAttributesToClear);
extern OptionBits (HISegmentedViewGetSegmentAttributes)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);
extern OSStatus (HISegmentedViewSetSegmentValue)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, SInt32 inValue);
extern SInt32 (HISegmentedViewGetSegmentValue)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);
extern OSStatus (HISegmentedViewSetSegmentEnabled)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, Boolean inEnabled);
extern Boolean (HISegmentedViewIsSegmentEnabled)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);
extern OSStatus (HISegmentedViewSetSegmentCommand)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, UInt32 inCommand);
extern UInt32 (HISegmentedViewGetSegmentCommand)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);
extern OSStatus (HISegmentedViewSetSegmentLabel)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, CFStringRef inLabel);
extern OSStatus (HISegmentedViewCopySegmentLabel)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, CFStringRef *outLabel);
extern OSStatus (HISegmentedViewSetSegmentContentWidth)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, Boolean inAutoCalculateWidth, CGFloat inWidth);
extern CGFloat (HISegmentedViewGetSegmentContentWidth)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, Boolean *outAutoCalculated);
extern OSStatus (HISegmentedViewSetSegmentImage)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, const HIViewImageContentInfo *inImage);
extern HIViewImageContentType (HISegmentedViewGetSegmentImageContentType)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);
extern OSStatus (HISegmentedViewCopySegmentImage)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, HIViewImageContentInfo *ioImage);
extern OSStatus (CreateSeparatorControl)(WindowRef window, const Rect *boundsRect, ControlRef *outControl);
extern OSStatus (CreateSliderControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, ControlSliderOrientation orientation, UInt16 numTickMarks, Boolean liveTracking, ControlActionUPP liveTrackingProc, ControlRef *outControl);
extern ControlSliderOrientation (HISliderGetThumbOrientation)(HIViewRef inSlider);
extern OSStatus (HISliderSetThumbOrientation)(HIViewRef inSlider, ControlSliderOrientation inOrientation);
extern ItemCount (HISliderGetTickMarkCount)(HIViewRef inSlider);
extern OSStatus (HISliderSetTickMarkCount)(HIViewRef inSlider, ItemCount inNumTicks);
extern OSStatus (CreateTabsControl)(WindowRef window, const Rect *boundsRect, ControlTabSize size, ControlTabDirection direction, UInt16 numTabs, const ControlTabEntry *tabArray, ControlRef *outControl);
extern OSErr (GetTabContentRect)(ControlRef inTabControl, Rect *outContentRect);
extern OSErr (SetTabEnabled)(ControlRef inTabControl, SInt16 inTabToHilite, Boolean inEnabled);
extern OSStatus (CreateStaticTextControl)(WindowRef window, const Rect *boundsRect, CFStringRef text, const ControlFontStyleRec *style, ControlRef *outControl);
extern OSStatus (HITextViewCreate)(const HIRect *inBoundsRect, OptionBits inOptions, TXNFrameOptions inTXNFrameOptions, HIViewRef *outTextView);
extern TXNObject (HITextViewGetTXNObject)(HIViewRef inTextView);
extern OSStatus (HITextViewSetBackgroundColor)(HIViewRef inTextView, CGColorRef inColor);
extern OSStatus (HITextViewCopyBackgroundColor)(HIViewRef inTextView, CGColorRef *outColor);
extern OSStatus (CreateEditUnicodeTextControl)(WindowRef window, const Rect *boundsRect, CFStringRef text, Boolean isPassword, const ControlFontStyleRec *style, ControlRef *outControl);
extern OSStatus (HIGrowBoxViewSetTransparent)(HIViewRef inGrowBoxView, Boolean inTransparent);
extern Boolean (HIGrowBoxViewIsTransparent)(HIViewRef inGrowBoxView);
extern OSStatus (CreateCustomList)(const Rect *rView, const ListBounds *dataBounds, Point cellSize, const ListDefSpec *theSpec, WindowRef theWindow, Boolean drawIt, Boolean hasGrow, Boolean scrollHoriz, Boolean scrollVert, ListHandle *outList);
extern ListHandle (LNew)(const Rect *rView, const ListBounds *dataBounds, Point cSize, short theProc, WindowRef theWindow, Boolean drawIt, Boolean hasGrow, Boolean scrollHoriz, Boolean scrollVert);
extern void (LDispose)(ListHandle lHandle);
extern short (LAddColumn)(short count, short colNum, ListHandle lHandle);
extern short (LAddRow)(short count, short rowNum, ListHandle lHandle);
extern void (LDelColumn)(short count, short colNum, ListHandle lHandle);
extern void (LDelRow)(short count, short rowNum, ListHandle lHandle);
extern Boolean (LGetSelect)(Boolean next, Cell *theCell, ListHandle lHandle);
extern Cell (LLastClick)(ListHandle lHandle);
extern Boolean (LNextCell)(Boolean hNext, Boolean vNext, Cell *theCell, ListHandle lHandle);
extern Boolean (LSearch)(const void *dataPtr, short dataLen, ListSearchUPP searchProc, Cell *theCell, ListHandle lHandle);
extern void (LSize)(short listWidth, short listHeight, ListHandle lHandle);
extern void (LSetDrawingMode)(Boolean drawIt, ListHandle lHandle);
extern void (LScroll)(short dCols, short dRows, ListHandle lHandle);
extern void (LAutoScroll)(ListHandle lHandle);
extern void (LUpdate)(RgnHandle theRgn, ListHandle lHandle);
extern void (LActivate)(Boolean act, ListHandle lHandle);
extern void (LCellSize)(Point cSize, ListHandle lHandle);
extern Boolean (LClick)(Point pt, EventModifiers modifiers, ListHandle lHandle);
extern void (LAddToCell)(const void *dataPtr, short dataLen, Cell theCell, ListHandle lHandle);
extern void (LClrCell)(Cell theCell, ListHandle lHandle);
extern void (LGetCell)(void *dataPtr, short *dataLen, Cell theCell, ListHandle lHandle);
extern void (LRect)(Rect *cellRect, Cell theCell, ListHandle lHandle);
extern void (LSetCell)(const void *dataPtr, short dataLen, Cell theCell, ListHandle lHandle);
extern void (LSetSelect)(Boolean setIt, Cell theCell, ListHandle lHandle);
extern void (LDraw)(Cell theCell, ListHandle lHandle);
extern void (LGetCellDataLocation)(short *offset, short *len, Cell theCell, ListHandle lHandle);
extern OSStatus (RegisterListDefinition)(SInt16 inResID, ListDefSpecPtr inDefSpec);
extern Rect *(GetListViewBounds)(ListHandle list, Rect *view);
extern CGrafPtr (GetListPort)(ListHandle list);
extern Point *(GetListCellIndent)(ListHandle list, Point *indent);
extern Point *(GetListCellSize)(ListHandle list, Point *size);
extern ListBounds *(GetListVisibleCells)(ListHandle list, ListBounds *visible);
extern ControlRef (GetListVerticalScrollBar)(ListHandle list);
extern ControlRef (GetListHorizontalScrollBar)(ListHandle list);
extern Boolean (GetListActive)(ListHandle list);
extern SInt32 (GetListClickTime)(ListHandle list);
extern Point *(GetListClickLocation)(ListHandle list, Point *click);
extern Point *(GetListMouseLocation)(ListHandle list, Point *mouse);
extern ListClickLoopUPP (GetListClickLoop)(ListHandle list);
extern SInt32 (GetListRefCon)(ListHandle list);
extern Handle (GetListDefinition)(ListHandle list);
extern Handle (GetListUserHandle)(ListHandle list);
extern ListBounds *(GetListDataBounds)(ListHandle list, ListBounds *bounds);
extern DataHandle (GetListDataHandle)(ListHandle list);
extern OptionBits (GetListFlags)(ListHandle list);
extern OptionBits (GetListSelectionFlags)(ListHandle list);
extern void (SetListViewBounds)(ListHandle list, const Rect *view);
extern void (SetListPort)(ListHandle list, CGrafPtr port);
extern void (SetListCellIndent)(ListHandle list, Point *indent);
extern void (SetListClickTime)(ListHandle list, SInt32 time);
extern void (SetListClickLoop)(ListHandle list, ListClickLoopUPP clickLoop);
extern void (SetListLastClick)(ListHandle list, Cell *lastClick);
extern void (SetListRefCon)(ListHandle list, SInt32 refCon);
extern void (SetListUserHandle)(ListHandle list, Handle userHandle);
extern void (SetListFlags)(ListHandle list, OptionBits listFlags);
extern void (SetListSelectionFlags)(ListHandle list, OptionBits selectionFlags);
extern OSStatus (CreateEditTextControl)(WindowRef window, const Rect *boundsRect, CFStringRef text, Boolean isPassword, Boolean useInlineInput, const ControlFontStyleRec *style, ControlRef *outControl);
extern OSStatus (CreatePictureControl)(WindowRef window, const Rect *boundsRect, const ControlButtonContentInfo *content, Boolean dontTrack, ControlRef *outControl);
extern OSStatus (CreateListBoxControl)(WindowRef window, const Rect *boundsRect, Boolean autoSize, SInt16 numRows, SInt16 numColumns, Boolean horizScroll, Boolean vertScroll, SInt16 cellHeight, SInt16 cellWidth, Boolean hasGrowSpace, const ListDefSpec *listDef, ControlRef *outControl);
extern OSStatus (CreateScrollingTextBoxControl)(WindowRef window, const Rect *boundsRect, SInt16 contentResID, Boolean autoScroll, UInt32 delayBeforeAutoScroll, UInt32 delayBetweenAutoScroll, UInt16 autoScrollAmount, ControlRef *outControl);
extern OSErr (SetTranslationAdvertisement)(TranslationRefNum refNum, PicHandle advertisement);
extern OSErr (UpdateTranslationProgress)(TranslationRefNum refNum, short percentDone, Boolean *canceled);
extern OSErr (GetFileTypesThatAppCanNativelyOpen)(short appVRefNumHint, OSType appSignature, FileType *nativeTypes);
extern OSErr (ExtendFileTypeList)(const FileType *originalTypeList, short numberOriginalTypes, FileType *extendedTypeList, short *numberExtendedTypes);
extern OSErr (CanDocBeOpened)(const FSSpec *targetDocument, short appVRefNumHint, OSType appSignature, const FileType *nativeTypes, Boolean onlyNative, DocOpenMethod *howToOpen, FileTranslationSpec *howToTranslate);
extern short (GetFileTranslationPaths)(const FSSpec *srcDocument, FileType dstDocType, unsigned short maxResultCount, FileTranslationSpecArrayPtr resultBuffer);
extern OSErr (GetPathFromTranslationDialog)(const FSSpec *theDocument, const FSSpec *theApplication, TypesBlockPtr typeList, DocOpenMethod *howToOpen, FileTranslationSpec *howToTranslate);
extern OSErr (TranslateFile)(const FSSpec *sourceDocument, const FSSpec *destinationDocument, const FileTranslationSpec *howToTranslate);
extern OSErr (GetDocumentKindString)(short docVRefNum, OSType docType, OSType docCreator, Str63 kindString);
extern OSErr (GetTranslationExtensionName)(const FileTranslationSpec *translationMethod, Str31 extensionName);
extern OSErr (TranslateScrap)(GetScrapDataUPP sourceDataGetter, void *sourceDataGetterRefCon, ScrapType destinationFormat, Handle destinationData, short progressDialogID);
typedef Boolean (*IndexToStringProcPtr)(short, ScriptCode *, StringPtr *, void *);
typedef IndexToStringProcPtr IndexToStringUPP;
extern IndexToStringUPP (NewIndexToStringUPP)(IndexToStringProcPtr userRoutine);
extern void (DisposeIndexToStringUPP)(IndexToStringUPP userUPP);
extern Boolean (InvokeIndexToStringUPP)(short item, ScriptCode *itemsScript, StringPtr *itemsStringPtr, void *yourDataPtr, IndexToStringUPP userUPP);
extern void (TypeSelectClear)(TypeSelectRecord *tsr);
extern Boolean (TypeSelectNewKey)(const EventRecord *theEvent, TypeSelectRecord *tsr);
extern short (TypeSelectFindItem)(const TypeSelectRecord *tsr, short listSize, TSCode selectMode, IndexToStringUPP getStringProc, void *yourDataPtr);
extern short (TypeSelectCompare)(const TypeSelectRecord *tsr, ScriptCode testStringScript, StringPtr testStringPtr);
extern HIObjectRef (HIApplicationGetCurrent)(void);
extern WindowRef (HIApplicationGetFocus)(Boolean inConsideringModalFocus);
extern OSStatus (SetApplicationDockTileImage)(CGImageRef inImage);
extern OSStatus (OverlayApplicationDockTileImage)(CGImageRef inImage);
extern OSStatus (RestoreApplicationDockTileImage)(void);
extern CGContextRef (HIApplicationCreateDockTileContext)(HISize *outContextSize);
extern CGContextRef (BeginCGContextForApplicationDockTile)(void);
extern void (EndCGContextForApplicationDockTile)(CGContextRef inContext);
extern CGrafPtr (BeginQDContextForApplicationDockTile)(void);
extern void (EndQDContextForApplicationDockTile)(CGrafPtr inContext);
extern OSStatus (SetApplicationDockTileMenu)(MenuRef inMenu);
extern MenuRef (GetApplicationDockTileMenu)(void);
extern OSStatus (CreateCGImageFromPixMaps)(PixMapHandle inImage, PixMapHandle inMask, CGImageRef *outImage);
extern ScriptCode (GetApplicationScript)(void);
extern OSStatus (HIAboutBox)(CFDictionaryRef inOptions);
extern OSStatus (KLGetKeyboardLayoutCount)(CFIndex *oCount);
extern OSStatus (KLGetKeyboardLayoutAtIndex)(CFIndex iIndex, KeyboardLayoutRef *oKeyboardLayout);
extern OSStatus (KLGetKeyboardLayoutProperty)(KeyboardLayoutRef iKeyboardLayout, KeyboardLayoutPropertyTag iPropertyTag, const void **oValue);
extern OSStatus (KLGetKeyboardLayoutWithIdentifier)(KeyboardLayoutIdentifier iIdentifier, KeyboardLayoutRef *oKeyboardLayout);
extern OSStatus (KLGetKeyboardLayoutWithName)(CFStringRef iName, KeyboardLayoutRef *oKeyboardLayout);
extern OSStatus (KLGetCurrentKeyboardLayout)(KeyboardLayoutRef *oKeyboardLayout);
extern OSStatus (KLSetCurrentKeyboardLayout)(KeyboardLayoutRef iKeyboardLayout);
extern OSStatus (CreateNibReference)(CFStringRef inNibName, IBNibRef *outNibRef);
extern OSStatus (CreateNibReferenceWithCFBundle)(CFBundleRef inBundle, CFStringRef inNibName, IBNibRef *outNibRef);
extern void (DisposeNibReference)(IBNibRef inNibRef);
extern OSStatus (CreateWindowFromNib)(IBNibRef inNibRef, CFStringRef inName, WindowRef *outWindow);
extern OSStatus (CreateMenuFromNib)(IBNibRef inNibRef, CFStringRef inName, MenuRef *outMenuRef);
extern OSStatus (CreateMenuBarFromNib)(IBNibRef inNibRef, CFStringRef inName, Handle *outMenuBar);
extern OSStatus (SetMenuBarFromNib)(IBNibRef inNibRef, CFStringRef inName);
extern void (DebugSetEventTraceEnabled)(Boolean inEnabled);
extern void (DebugTraceEvent)(OSType inEventClass, UInt32 inEventKind, Boolean inTrace);
extern void (DebugTraceEventByName)(const char *eventName, Boolean inTrace);
extern void (DebugPrintTracedEvents)(void);
extern void (DebugPrintEventQueue)(EventQueueRef inQueue);
extern void (DebugPrintControl)(ControlRef inControl);
extern void (DebugPrintControlHierarchy)(WindowRef inWindow);
extern OSErr (DumpControlHierarchy)(WindowRef inWindow, const FSSpec *inDumpFile);
extern void (DebugPrintDialogInfo)(DialogRef inDialog);
extern OSStatus (HIViewFlashDirtyArea)(WindowRef inWindow);
extern void (DebugPrintWindow)(WindowRef windowRef);
extern void (DebugPrintWindowGroup)(WindowGroupRef inGroup);
extern void (DebugPrintAllWindowGroups)(void);
extern void (DebugPrintWindowList)(void);
extern void (DebugFlashWindowVisRgn)(WindowRef windowRef);
extern void (DebugFlashWindowUpdateRgn)(WindowRef inWindow);
extern Boolean (IsTSMTEDialog)(DialogRef dialog);
extern TSMDocumentID (GetTSMTEDialogDocumentID)(DialogRef dialog);
extern TSMTERecHandle (GetTSMTEDialogTSMTERecHandle)(DialogRef dialog);
extern void (SetTSMTEDialogDocumentID)(DialogRef dialog, TSMDocumentID documentID);
extern void (SetTSMTEDialogTSMTERecHandle)(DialogRef dialog, TSMTERecHandle tsmteRecHandle);

#ifdef __cplusplus
}
#endif

#endif
#endif /* __HITOOLBOXDECLARED32__ */
