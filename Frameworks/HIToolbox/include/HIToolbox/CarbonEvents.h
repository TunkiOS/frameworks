/// Event classes, kinds and parameters of the HIToolbox objects, and the routines to target them.
#ifndef __CARBONEVENTS__
#define __CARBONEVENTS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/CarbonEventsCore.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/Menus.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/MacWindows.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Constants.
enum {
    /// Event param post target.
    kEventParamPostTarget = 'ptrg',
    /// Type event target ref.
    typeEventTargetRef = 'etrg',
    /// Event param post options.
    kEventParamPostOptions = 'popt',
    /// Type event target options.
    typeEventTargetOptions = 'etop'
};

/// Constants.
enum {
    /// Event param window ref.
    kEventParamWindowRef = 'wind',
    /// Event param graf port.
    kEventParamGrafPort = 'graf',
    /// Event param menu ref.
    kEventParamMenuRef = 'menu',
    /// Event param event ref.
    kEventParamEventRef = 'evnt',
    /// Event param control ref.
    kEventParamControlRef = 'ctrl',
    /// Event param rgn handle.
    kEventParamRgnHandle = 'rgnh',
    /// Event param enabled.
    kEventParamEnabled = 'enab',
    /// Event param dimensions.
    kEventParamDimensions = 'dims',
    /// Event param bounds.
    kEventParamBounds = 'boun',
    /// Event param available bounds.
    kEventParamAvailableBounds = 'avlb',
    /// Event param AE event ID.
    kEventParamAEEventID = 1702261865,
    /// Event param AE event class.
    kEventParamAEEventClass = 1702257516,
    /// Event param CG context ref.
    kEventParamCGContextRef = 'cntx',
    /// Event param CG image ref.
    kEventParamCGImageRef = 'cgim',
    /// Event param device depth.
    kEventParamDeviceDepth = 'devd',
    /// Event param device color.
    kEventParamDeviceColor = 'devc',
    /// Event param mutable array.
    kEventParamMutableArray = 'marr',
    /// Event param result.
    kEventParamResult = 'ansr',
    /// Event param minimum size.
    kEventParamMinimumSize = 'mnsz',
    /// Event param maximum size.
    kEventParamMaximumSize = 'mxsz',
    /// Event param attributes.
    kEventParamAttributes = 'attr',
    /// Event param reason.
    kEventParamReason = 'why?',
    /// Event param transaction ID.
    kEventParamTransactionID = 'trns',
    /// Event param display device.
    kEventParamDisplayDevice = 'gdev',
    /// Event param g device.
    kEventParamGDevice = kEventParamDisplayDevice,
    /// Event param index.
    kEventParamIndex = 'indx',
    /// Event param user data.
    kEventParamUserData = 'usrd',
    /// Event param shape.
    kEventParamShape = 'shap',
    /// Type window ref.
    typeWindowRef = 'wind',
    /// Type graf ptr.
    typeGrafPtr = 'graf',
    /// Type g world ptr.
    typeGWorldPtr = 'gwld',
    /// Type menu ref.
    typeMenuRef = 'menu',
    /// Type control ref.
    typeControlRef = 'ctrl',
    /// Type collection.
    typeCollection = 'cltn',
    /// Type QD rgn handle.
    typeQDRgnHandle = 'rgnh',
    /// Type OS status.
    typeOSStatus = 'osst',
    /// Type CF index.
    typeCFIndex = 'cfix',
    /// Type CG context ref.
    typeCGContextRef = 'cntx',
    /// Type CG image ref.
    typeCGImageRef = 'cgim',
    /// Type HI point.
    typeHIPoint = 'hipt',
    /// Type HI size.
    typeHISize = 'hisz',
    /// Type HI rect.
    typeHIRect = 'hirc',
    /// Type HI shape ref.
    typeHIShapeRef = 'shap',
    /// Type void ptr.
    typeVoidPtr = 'void',
    /// Type GD handle.
    typeGDHandle = 'gdev',
    /// Type CG display ID.
    typeCGDisplayID = 'cgid',
    /// Type CG float.
    typeCGFloat = 'cgfl',
    /// Type HI point 72 DPI global.
    typeHIPoint72DPIGlobal = 'hipg',
    /// Type HI point screen pixel.
    typeHIPointScreenPixel = 'hips',
    /// Type HI size 72 DPI global.
    typeHISize72DPIGlobal = 'hisg',
    /// Type HI size screen pixel.
    typeHISizeScreenPixel = 'hiss',
    /// Type HI rect 72 DPI global.
    typeHIRect72DPIGlobal = 'hirg',
    /// Type HI rect screen pixel.
    typeHIRectScreenPixel = 'hirs',
    /// Type CG float 72 DPI global.
    typeCGFloat72DPIGlobal = 'hifg',
    /// Type CG float screen pixel.
    typeCGFloatScreenPixel = 'hifs',
    /// Event param display change flags.
    kEventParamDisplayChangeFlags = 'cgdp',
    /// Type CG display change flags.
    typeCGDisplayChangeFlags = 'cgdf'
};

/// Constants.
enum {
    /// Type ref con.
    typeRefCon = typeVoidPtr
};

/// Type values.
enum {
    /// Type: byte count.
    typeByteCount = 1969450861,
    /// Type: byte offset.
    typeByteOffset = 1969450861,
    /// Type: signed byte count.
    typeSignedByteCount = 1668246896,
    /// Type: signed byte offset.
    typeSignedByteOffset = 1668246896
};

/// Constants.
enum {
    /// Event param mouse location.
    kEventParamMouseLocation = 'mloc',
    /// Event param window mouse location.
    kEventParamWindowMouseLocation = 'wmou',
    /// Event param mouse button.
    kEventParamMouseButton = 'mbtn',
    /// Event param click count.
    kEventParamClickCount = 'ccnt',
    /// Event param mouse wheel axis.
    kEventParamMouseWheelAxis = 'mwax',
    /// Event param mouse wheel delta.
    kEventParamMouseWheelDelta = 'mwdl',
    /// Event param mouse wheel smooth vertical delta.
    kEventParamMouseWheelSmoothVerticalDelta = 'saxy',
    /// Event param mouse wheel smooth horizontal delta.
    kEventParamMouseWheelSmoothHorizontalDelta = 'saxx',
    /// Event param direction inverted.
    kEventParamDirectionInverted = 'diri',
    /// Event param mouse delta.
    kEventParamMouseDelta = 'mdta',
    /// Event param mouse chord.
    kEventParamMouseChord = 'chor',
    /// Event param tablet event type.
    kEventParamTabletEventType = 'tblt',
    /// Event param mouse tracking ref.
    kEventParamMouseTrackingRef = 'mtrf',
    /// Type mouse button.
    typeMouseButton = 'mbtn',
    /// Type mouse wheel axis.
    typeMouseWheelAxis = 'mwax',
    /// Type mouse tracking ref.
    typeMouseTrackingRef = 'mtrf'
};

/// Event param values.
enum {
    /// Event param: magnification amount.
    kEventParamMagnificationAmount = 'magn',
    /// Event param: rotation amount.
    kEventParamRotationAmount = 'rota',
    /// Event param: swipe direction.
    kEventParamSwipeDirection = 'swip'
};

/// Constants.
enum {
    /// Event param key code.
    kEventParamKeyCode = 'kcod',
    /// Event param key mac char codes.
    kEventParamKeyMacCharCodes = 'kchr',
    /// Event param key modifiers.
    kEventParamKeyModifiers = 'kmod',
    /// Event param key unicodes.
    kEventParamKeyUnicodes = 'kuni',
    /// Event param keyboard type.
    kEventParamKeyboardType = 'kbdt',
    /// Type event hot key ID.
    typeEventHotKeyID = 'hkid'
};

/// Event param TSM send values.
enum {
    /// Event param TSM send: ref con.
    kEventParamTSMSendRefCon = 'tsrc',
    /// Event param TSM send: component instance.
    kEventParamTSMSendComponentInstance = 'tsci'
};

/// Event param text input values.
enum {
    /// Event param text input: send ref con.
    kEventParamTextInputSendRefCon = kEventParamTSMSendRefCon,
    /// Event param text input: send component instance.
    kEventParamTextInputSendComponentInstance = kEventParamTSMSendComponentInstance,
    /// Event param text input: send SL rec.
    kEventParamTextInputSendSLRec = 'tssl',
    /// Event param text input: reply SL rec.
    kEventParamTextInputReplySLRec = 'trsl',
    /// Event param text input: send text.
    kEventParamTextInputSendText = 'tstx',
    /// Event param text input: reply text.
    kEventParamTextInputReplyText = 'trtx',
    /// Event param text input: send attributed string.
    kEventParamTextInputSendAttributedString = 'tsas',
    /// Event param text input: reply attributed string.
    kEventParamTextInputReplyAttributedString = 'tras',
    /// Event param text input: send update rng.
    kEventParamTextInputSendUpdateRng = 'tsup',
    /// Event param text input: send hilite rng.
    kEventParamTextInputSendHiliteRng = 'tshi',
    /// Event param text input: send clause rng.
    kEventParamTextInputSendClauseRng = 'tscl',
    /// Event param text input: send pin rng.
    kEventParamTextInputSendPinRng = 'tspn',
    /// Event param text input: send fix len.
    kEventParamTextInputSendFixLen = 'tsfx',
    /// Event param text input: send leading edge.
    kEventParamTextInputSendLeadingEdge = 'tsle',
    /// Event param text input: reply leading edge.
    kEventParamTextInputReplyLeadingEdge = 'trle',
    /// Event param text input: send text offset.
    kEventParamTextInputSendTextOffset = 'tsto',
    /// Event param text input: reply text offset.
    kEventParamTextInputReplyTextOffset = 'trto',
    /// Event param text input: reply region class.
    kEventParamTextInputReplyRegionClass = 'trrg',
    /// Event param text input: send current point.
    kEventParamTextInputSendCurrentPoint = 'tscp',
    /// Event param text input: send dragging mode.
    kEventParamTextInputSendDraggingMode = 'tsdm',
    /// Event param text input: reply point.
    kEventParamTextInputReplyPoint = 'trpt',
    /// Event param text input: reply font.
    kEventParamTextInputReplyFont = 'trft',
    /// Event param text input: reply FM font.
    kEventParamTextInputReplyFMFont = 'trfm',
    /// Event param text input: reply point size.
    kEventParamTextInputReplyPointSize = 'trpz',
    /// Event param text input: reply line height.
    kEventParamTextInputReplyLineHeight = 'trlh',
    /// Event param text input: reply line ascent.
    kEventParamTextInputReplyLineAscent = 'trla',
    /// Event param text input: reply CT font ref.
    kEventParamTextInputReplyCTFontRef = 'trcf',
    /// Event param text input: reply ATS font.
    kEventParamTextInputReplyATSFont = 'traf',
    /// Event param text input: reply text angle.
    kEventParamTextInputReplyTextAngle = 'trta',
    /// Event param text input: send show hide.
    kEventParamTextInputSendShowHide = 'tssh',
    /// Event param text input: reply show hide.
    kEventParamTextInputReplyShowHide = 'trsh',
    /// Event param text input: send keyboard event.
    kEventParamTextInputSendKeyboardEvent = 'tske',
    /// Event param text input: send text service encoding.
    kEventParamTextInputSendTextServiceEncoding = 'tsse',
    /// Event param text input: send text service mac encoding.
    kEventParamTextInputSendTextServiceMacEncoding = 'tssm',
    /// Event param text input: reply mac encoding.
    kEventParamTextInputReplyMacEncoding = 'trme',
    /// Event param text input: glyph info array.
    kEventParamTextInputGlyphInfoArray = 'glph',
    /// Event param text input: send glyph info array.
    kEventParamTextInputSendGlyphInfoArray = kEventParamTextInputGlyphInfoArray,
    /// Event param text input: reply glyph info array.
    kEventParamTextInputReplyGlyphInfoArray = 'rgph',
    /// Event param text input: send replace range.
    kEventParamTextInputSendReplaceRange = 'tsrp',
    /// Event param text input: send mouse event.
    kEventParamTextInputSendMouseEvent = 'tsme'
};

/// Constants.
enum {
    /// Event param TSM doc access send ref con.
    kEventParamTSMDocAccessSendRefCon = kEventParamTSMSendRefCon,
    /// Event param TSM doc access send component instance.
    kEventParamTSMDocAccessSendComponentInstance = kEventParamTSMSendComponentInstance,
    /// Event param TSM doc access character count.
    kEventParamTSMDocAccessCharacterCount = 'tdct',
    /// Event param TSM doc access reply character range.
    kEventParamTSMDocAccessReplyCharacterRange = 'tdrr',
    /// Event param TSM doc access reply characters ptr.
    kEventParamTSMDocAccessReplyCharactersPtr = 'tdrp',
    /// Event param TSM doc access send character index.
    kEventParamTSMDocAccessSendCharacterIndex = 'tdsi',
    /// Event param TSM doc access send character range.
    kEventParamTSMDocAccessSendCharacterRange = 'tdsr',
    /// Event param TSM doc access send characters ptr.
    kEventParamTSMDocAccessSendCharactersPtr = 'tdsp',
    /// Event param TSM doc access requested character attributes.
    kEventParamTSMDocAccessRequestedCharacterAttributes = 'tdca',
    /// Event param TSM doc access reply CT font ref.
    kEventParamTSMDocAccessReplyCTFontRef = 'tdcf',
    /// Event param TSM doc access reply ATS font.
    kEventParamTSMDocAccessReplyATSFont = 'tdaf',
    /// Event param TSM doc access reply font size.
    kEventParamTSMDocAccessReplyFontSize = 'tdrs',
    /// Event param TSM doc access effective range.
    kEventParamTSMDocAccessEffectiveRange = 'tder',
    /// Event param TSM doc access reply CT glyph info ref.
    kEventParamTSMDocAccessReplyCTGlyphInfoRef = 'tdri',
    /// Event param TSM doc access reply ATSU glyph selector.
    kEventParamTSMDocAccessReplyATSUGlyphSelector = 'tdrg',
    /// Event param TSM doc access lock count.
    kEventParamTSMDocAccessLockCount = 'tdlc',
    /// Event param TSM doc access line bounds.
    kEventParamTSMDocAccessLineBounds = 'tdlb',
    /// Event param TSM doc access baseline delta.
    kEventParamTSMDocAccessBaselineDelta = 'tdbd',
    /// Type ATS font ref.
    typeATSFontRef = 'atsf',
    /// Type glyph selector.
    typeGlyphSelector = 'glfs'
};

/// Constants.
enum {
    /// Event param HI command.
    kEventParamHICommand = 'hcmd',
    /// Type HI command.
    typeHICommand = 'hcmd'
};

/// Constants.
enum {
    /// Event param window features.
    kEventParamWindowFeatures = 'wftr',
    /// Event param window def part.
    kEventParamWindowDefPart = 'wdpc',
    /// Event param window part code.
    kEventParamWindowPartCode = 'wpar',
    /// Event param current bounds.
    kEventParamCurrentBounds = 'crct',
    /// Event param original bounds.
    kEventParamOriginalBounds = 'orct',
    /// Event param previous bounds.
    kEventParamPreviousBounds = 'prct',
    /// Event param click activation.
    kEventParamClickActivation = 'clac',
    /// Event param window region code.
    kEventParamWindowRegionCode = 'wshp',
    /// Event param window content bounds.
    kEventParamWindowContentBounds = 'wcbn',
    /// Event param window drag hilite flag.
    kEventParamWindowDragHiliteFlag = 'wdhf',
    /// Event param window modified flag.
    kEventParamWindowModifiedFlag = 'wmff',
    /// Event param window proxy g world ptr.
    kEventParamWindowProxyGWorldPtr = 'wpgw',
    /// Event param window proxy image rgn.
    kEventParamWindowProxyImageRgn = 'wpir',
    /// Event param window proxy outline rgn.
    kEventParamWindowProxyOutlineRgn = 'wpor',
    /// Event param window state changed flags.
    kEventParamWindowStateChangedFlags = 'wscf',
    /// Event param window title full width.
    kEventParamWindowTitleFullWidth = 'wtfw',
    /// Event param window title text width.
    kEventParamWindowTitleTextWidth = 'wttw',
    /// Event param window grow rect.
    kEventParamWindowGrowRect = 'grct',
    /// Event param previous dock rect.
    kEventParamPreviousDockRect = 'pdrc',
    /// Event param previous dock device.
    kEventParamPreviousDockDevice = 'pdgd',
    /// Event param current dock rect.
    kEventParamCurrentDockRect = 'cdrc',
    /// Event param current dock device.
    kEventParamCurrentDockDevice = 'cdgd',
    /// Event param window transition action.
    kEventParamWindowTransitionAction = 'wtac',
    /// Event param window transition effect.
    kEventParamWindowTransitionEffect = 'wtef',
    /// Type window region code.
    typeWindowRegionCode = 'wshp',
    /// Type window def part code.
    typeWindowDefPartCode = 'wdpt',
    /// Type window part code.
    typeWindowPartCode = 'wpar',
    /// Type click activation result.
    typeClickActivationResult = 'clac',
    /// Type window transition action.
    typeWindowTransitionAction = 'wtac',
    /// Type window transition effect.
    typeWindowTransitionEffect = 'wtef'
};

/// Constants.
enum {
    /// Event param control part.
    kEventParamControlPart = 'cprt',
    /// Event param init collection.
    kEventParamInitCollection = 'icol',
    /// Event param control message.
    kEventParamControlMessage = 'cmsg',
    /// Event param control param.
    kEventParamControlParam = 'cprm',
    /// Event param control result.
    kEventParamControlResult = 'crsl',
    /// Event param control region.
    kEventParamControlRegion = 'crgn',
    /// Event param control action.
    kEventParamControlAction = 'caup',
    /// Event param control indicator drag constraint.
    kEventParamControlIndicatorDragConstraint = 'cidc',
    /// Event param control indicator region.
    kEventParamControlIndicatorRegion = 'cirn',
    /// Event param control is ghosting.
    kEventParamControlIsGhosting = 'cgst',
    /// Event param control indicator offset.
    kEventParamControlIndicatorOffset = 'ciof',
    /// Event param control click activation result.
    kEventParamControlClickActivationResult = 'ccar',
    /// Event param control sub control.
    kEventParamControlSubControl = 'csub',
    /// Event param control optimal bounds.
    kEventParamControlOptimalBounds = 'cobn',
    /// Event param control optimal baseline offset.
    kEventParamControlOptimalBaselineOffset = 'cobo',
    /// Event param control data tag.
    kEventParamControlDataTag = 'cdtg',
    /// Event param control data buffer.
    kEventParamControlDataBuffer = 'cdbf',
    /// Event param control data buffer size.
    kEventParamControlDataBufferSize = 'cdbs',
    /// Event param control draw depth.
    kEventParamControlDrawDepth = 'cddp',
    /// Event param control draw in color.
    kEventParamControlDrawInColor = 'cdic',
    /// Event param control draw engraved.
    kEventParamControlDrawEngraved = 'cden',
    /// Event param control features.
    kEventParamControlFeatures = 'cftr',
    /// Event param control part bounds.
    kEventParamControlPartBounds = 'cpbd',
    /// Event param control original owning window.
    kEventParamControlOriginalOwningWindow = 'coow',
    /// Event param control current owning window.
    kEventParamControlCurrentOwningWindow = 'ccow',
    /// Event param control focus everything.
    kEventParamControlFocusEverything = 'cfev',
    /// Event param next control.
    kEventParamNextControl = 'cnxc',
    /// Event param start control.
    kEventParamStartControl = 'cstc',
    /// Event param control subview.
    kEventParamControlSubview = 'csvw',
    /// Event param control previous part.
    kEventParamControlPreviousPart = 'copc',
    /// Event param control current part.
    kEventParamControlCurrentPart = 'cnpc',
    /// Event param control inval rgn.
    kEventParamControlInvalRgn = 'civr',
    /// Event param control value.
    kEventParamControlValue = 'cval',
    /// Event param control hit.
    kEventParamControlHit = 'chit',
    /// Event param control part auto repeats.
    kEventParamControlPartAutoRepeats = 'caur',
    /// Event param control frame metrics.
    kEventParamControlFrameMetrics = 'cfmt',
    /// Event param control would accept drop.
    kEventParamControlWouldAcceptDrop = 'cldg',
    /// Event param control prefers shape.
    kEventParamControlPrefersShape = 'cpsh',
    /// Type control action UPP.
    typeControlActionUPP = 'caup',
    /// Type indicator drag constraint.
    typeIndicatorDragConstraint = 'cidc',
    /// Type control part code.
    typeControlPartCode = 'cprt',
    /// Type control frame metrics.
    typeControlFrameMetrics = 'cins'
};

/// Constants.
enum {
    /// Event param current menu tracking mode.
    kEventParamCurrentMenuTrackingMode = 'cmtm',
    /// Event param new menu tracking mode.
    kEventParamNewMenuTrackingMode = 'nmtm',
    /// Event param menu first open.
    kEventParamMenuFirstOpen = '1sto',
    /// Event param menu item index.
    kEventParamMenuItemIndex = 'item',
    /// Event param menu command.
    kEventParamMenuCommand = 'mcmd',
    /// Event param enable menu for key event.
    kEventParamEnableMenuForKeyEvent = 'fork',
    /// Event param menu event options.
    kEventParamMenuEventOptions = 'meop',
    /// Event param menu context.
    kEventParamMenuContext = 'mctx',
    /// Event param menu dismissed.
    kEventParamMenuDismissed = 'mdis',
    /// Event param menu item bounds.
    kEventParamMenuItemBounds = 'mitb',
    /// Event param menu mark bounds.
    kEventParamMenuMarkBounds = 'mmkb',
    /// Event param menu icon bounds.
    kEventParamMenuIconBounds = 'micb',
    /// Event param menu text bounds.
    kEventParamMenuTextBounds = 'mtxb',
    /// Event param menu text baseline.
    kEventParamMenuTextBaseline = 'mtbl',
    /// Event param menu command key bounds.
    kEventParamMenuCommandKeyBounds = 'mcmb',
    /// Event param menu virtual top.
    kEventParamMenuVirtualTop = 'mvrt',
    /// Event param menu virtual bottom.
    kEventParamMenuVirtualBottom = 'mvrb',
    /// Event param menu draw state.
    kEventParamMenuDrawState = 'mdrs',
    /// Event param menu item type.
    kEventParamMenuItemType = 'mitp',
    /// Event param menu item width.
    kEventParamMenuItemWidth = 'mitw',
    /// Event param menu item height.
    kEventParamMenuItemHeight = 'mith',
    /// Event param menu frame view.
    kEventParamMenuFrameView = 'mfrv',
    /// Event param menu type.
    kEventParamMenuType = 'mtyp',
    /// Event param menu is popup.
    kEventParamMenuIsPopup = 'mpop',
    /// Event param menu direction.
    kEventParamMenuDirection = 'mdir',
    /// Event param parent menu.
    kEventParamParentMenu = 'mprm',
    /// Event param parent menu item.
    kEventParamParentMenuItem = 'mpri',
    /// Event param menu popup item.
    kEventParamMenuPopupItem = 'mpit',
    /// Event param menu context height.
    kEventParamMenuContextHeight = 'mcht',
    /// Type menu item index.
    typeMenuItemIndex = 'midx',
    /// Type menu command.
    typeMenuCommand = 'mcmd',
    /// Type menu tracking mode.
    typeMenuTrackingMode = 'mtmd',
    /// Type menu event options.
    typeMenuEventOptions = 'meop',
    /// Type theme menu state.
    typeThemeMenuState = 'tmns',
    /// Type theme menu item type.
    typeThemeMenuItemType = 'tmit',
    /// Type menu direction.
    typeMenuDirection = 'mdir',
    /// Type theme menu type.
    typeThemeMenuType = 'tmty'
};

/// Event param values.
enum {
    /// Event param: process ID.
    kEventParamProcessID = 'psn ',
    /// Event param: launch ref con.
    kEventParamLaunchRefCon = 'lref',
    /// Error: event param launch.
    kEventParamLaunchErr = 'err ',
    /// Event param: system UI mode.
    kEventParamSystemUIMode = 'uimd',
    /// Event param: system UI options.
    kEventParamSystemUIOptions = 'uiop',
    /// Event param: is in instant mouser.
    kEventParamIsInInstantMouser = 'imou',
    /// Event param: previous window.
    kEventParamPreviousWindow = 'prvw',
    /// Event param: current window.
    kEventParamCurrentWindow = 'curw'
};

/// Constants.
enum {
    /// Event param tablet point rec.
    kEventParamTabletPointRec = 'tbrc',
    /// Event param tablet proximity rec.
    kEventParamTabletProximityRec = 'tbpx',
    /// Type tablet point rec.
    typeTabletPointRec = 'tbrc',
    /// Type tablet proximity rec.
    typeTabletProximityRec = 'tbpx'
};

/// Constants.
enum {
    /// Event param new scroll bar variant.
    kEventParamNewScrollBarVariant = 'nsbv'
};

/// Constants.
enum {
    /// Event param pasteboard ref.
    kEventParamPasteboardRef = 'pbrd',
    /// Event param scrap ref.
    kEventParamScrapRef = 'scrp',
    /// Event param service copy types.
    kEventParamServiceCopyTypes = 'svsd',
    /// Event param service paste types.
    kEventParamServicePasteTypes = 'svpt',
    /// Event param service message name.
    kEventParamServiceMessageName = 'svmg',
    /// Event param service user data.
    kEventParamServiceUserData = 'svud',
    /// Type pasteboard ref.
    typePasteboardRef = 'pbrd',
    /// Type scrap ref.
    typeScrapRef = 'scrp'
};

/// Event param values.
enum {
    /// Event param: accessible object.
    kEventParamAccessibleObject = 'aobj',
    /// Event param: accessible child.
    kEventParamAccessibleChild = 'achl',
    /// Event param: accessible attribute name.
    kEventParamAccessibleAttributeName = 'atnm',
    /// Event param: accessible attribute names.
    kEventParamAccessibleAttributeNames = 'atns',
    /// Event param: accessible attribute value.
    kEventParamAccessibleAttributeValue = 'atvl',
    /// Event param: accessible attribute settable.
    kEventParamAccessibleAttributeSettable = 'atst',
    /// Event param: accessible attribute parameter.
    kEventParamAccessibleAttributeParameter = 'atpa',
    /// Event param: accessible action name.
    kEventParamAccessibleActionName = 'acnm',
    /// Event param: accessible action names.
    kEventParamAccessibleActionNames = 'acns',
    /// Event param: accessible action description.
    kEventParamAccessibleActionDescription = 'acds',
    /// Event param: accessibility event queued.
    kEventParamAccessibilityEventQueued = 'aequ'
};

/// Constants.
enum {
    /// Type CF range.
    typeCFRange = 'cfrn'
};

/// Event param apple values.
enum {
    /// Event param apple: event.
    kEventParamAppleEvent = 'aevt',
    /// Event param apple: event reply.
    kEventParamAppleEventReply = 'aerp'
};

/// The mouse tracking result type.
typedef UInt16 MouseTrackingResult;

/// Mouse tracking values.
enum {
    /// Mouse tracking: mouse down.
    kMouseTrackingMouseDown = 1,
    /// Mouse tracking: mouse up.
    kMouseTrackingMouseUp = 2,
    /// Mouse tracking: mouse exited.
    kMouseTrackingMouseExited = 3,
    /// Mouse tracking: mouse entered.
    kMouseTrackingMouseEntered = 4,
    /// Mouse tracking: mouse dragged.
    kMouseTrackingMouseDragged = 5,
    /// Mouse tracking: key modifiers changed.
    kMouseTrackingKeyModifiersChanged = 6,
    /// Mouse tracking: user cancelled.
    kMouseTrackingUserCancelled = 7,
    /// Mouse tracking: timed out.
    kMouseTrackingTimedOut = 8,
    /// Mouse tracking: mouse moved.
    kMouseTrackingMouseMoved = 9,
    /// Mouse tracking: client event.
    kMouseTrackingClientEvent = 10,
    /// Mouse tracking: scroll wheel.
    kMouseTrackingScrollWheel = 11
};

/// Track mouse location option values.
enum {
    /// Track mouse location option: dont consume mouse up.
    kTrackMouseLocationOptionDontConsumeMouseUp = (1 << 0),
    /// Track mouse location option: include scroll wheel.
    kTrackMouseLocationOptionIncludeScrollWheel = (1 << 3)
};

/// Checks event queue for user cancel.
extern Boolean CheckEventQueueForUserCancel(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Reports whether user cancel event ref.
extern Boolean IsUserCancelEventRef(EventRef event) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Mouse params values.
enum {
    /// Mouse params: sticky.
    kMouseParamsSticky = 'stic',
    /// Mouse params: proxy icon.
    kMouseParamsProxyIcon = 'prox',
    /// Mouse params: click and hold.
    kMouseParamsClickAndHold = 'clho',
    /// Mouse params: drag initiation.
    kMouseParamsDragInitiation = 'drag'
};

/// Gets parameters (HI mouse tracking).
extern OSStatus HIMouseTrackingGetParameters(OSType inSelector, EventTime *outTime, HISize *outDistance) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Event class values.
enum {
    /// Event class: mouse.
    kEventClassMouse = 'mous',
    /// Event class: keyboard.
    kEventClassKeyboard = 'keyb',
    /// Event class: text input.
    kEventClassTextInput = 'text',
    /// Event class: application.
    kEventClassApplication = 'appl',
    /// Event class: apple event.
    kEventClassAppleEvent = 'eppc',
    /// Event class: menu.
    kEventClassMenu = 'menu',
    /// Event class: window.
    kEventClassWindow = 'wind',
    /// Event class: control.
    kEventClassControl = 'cntl',
    /// Event class: command.
    kEventClassCommand = 'cmds',
    /// Event class: tablet.
    kEventClassTablet = 'tblt',
    /// Event class: volume.
    kEventClassVolume = 'vol ',
    /// Event class: appearance.
    kEventClassAppearance = 'appm',
    /// Event class: service.
    kEventClassService = 'serv',
    /// Event class: toolbar.
    kEventClassToolbar = 'tbar',
    /// Event class: toolbar item.
    kEventClassToolbarItem = 'tbit',
    /// Event class: toolbar item view.
    kEventClassToolbarItemView = 'tbiv',
    /// Event class: accessibility.
    kEventClassAccessibility = 'acce',
    /// Event class: system.
    kEventClassSystem = 'macs',
    /// Event class: ink.
    kEventClassInk = 'ink ',
    /// Event class: TSM document access.
    kEventClassTSMDocumentAccess = 'tdac',
    /// Event class: gesture.
    kEventClassGesture = 'gest'
};

/// The event mouse button type.
typedef UInt16 EventMouseButton;

/// Event mouse button values.
enum {
    /// Event mouse button: primary.
    kEventMouseButtonPrimary = 1,
    /// Event mouse button: secondary.
    kEventMouseButtonSecondary = 2,
    /// Event mouse button: tertiary.
    kEventMouseButtonTertiary = 3
};

/// The event mouse wheel axis type.
typedef UInt16 EventMouseWheelAxis;

/// Event mouse wheel axis values.
enum {
    /// Event mouse wheel axis: x.
    kEventMouseWheelAxisX = 0,
    /// Event mouse wheel axis: y.
    kEventMouseWheelAxisY = 1
};

/// Constants.
enum {
    /// Event mouse down.
    kEventMouseDown = 1
};

/// Constants.
enum {
    /// Event mouse up.
    kEventMouseUp = 2
};

/// Constants.
enum {
    /// Event mouse moved.
    kEventMouseMoved = 5
};

/// Constants.
enum {
    /// Event mouse dragged.
    kEventMouseDragged = 6
};

/// Constants.
enum {
    /// Event mouse entered.
    kEventMouseEntered = 8
};

/// Constants.
enum {
    /// Event mouse exited.
    kEventMouseExited = 9
};

/// Constants.
enum {
    /// Event mouse wheel moved.
    kEventMouseWheelMoved = 10
};

/// Constants.
enum {
    /// Event mouse scroll.
    kEventMouseScroll = 11
};

/// Constants.
enum {
    /// Event gesture started.
    kEventGestureStarted = 1
};

/// Constants.
enum {
    /// Event gesture ended.
    kEventGestureEnded = 2
};

/// Constants.
enum {
    /// Event gesture magnify.
    kEventGestureMagnify = 4
};

/// Constants.
enum {
    /// Event gesture swipe.
    kEventGestureSwipe = 5
};

/// Constants.
enum {
    /// Event gesture rotate.
    kEventGestureRotate = 6
};

/// Constants.
enum {
    /// Event TSM document access get length.
    kEventTSMDocumentAccessGetLength = 1
};

/// Constants.
enum {
    /// Event TSM document access get selected range.
    kEventTSMDocumentAccessGetSelectedRange = 2
};

/// Constants.
enum {
    /// Event TSM document access get characters ptr.
    kEventTSMDocumentAccessGetCharactersPtr = 3
};

/// Constants.
enum {
    /// Event TSM document access get characters ptr for largest buffer.
    kEventTSMDocumentAccessGetCharactersPtrForLargestBuffer = 4
};

/// Constants.
enum {
    /// Event TSM document access get characters.
    kEventTSMDocumentAccessGetCharacters = 5
};

/// TSM doc access values.
enum {
    /// TSM doc access: font size attribute bit.
    kTSMDocAccessFontSizeAttributeBit = 0,
    /// TSM doc access: effective range attribute bit.
    kTSMDocAccessEffectiveRangeAttributeBit = 1
};

/// The TSM doc access attributes type.
typedef UInt32 TSMDocAccessAttributes;

/// TSM doc access values.
enum {
    /// TSM doc access: font size attribute.
    kTSMDocAccessFontSizeAttribute = 1 << kTSMDocAccessFontSizeAttributeBit,
    /// TSM doc access: effective range attribute.
    kTSMDocAccessEffectiveRangeAttribute = 1 << kTSMDocAccessEffectiveRangeAttributeBit
};

/// Constants.
enum {
    /// Event TSM document access get font.
    kEventTSMDocumentAccessGetFont = 6
};

/// Constants.
enum {
    /// Event TSM document access get glyph info.
    kEventTSMDocumentAccessGetGlyphInfo = 7
};

/// Constants.
enum {
    /// Event TSM document access get first rect for range.
    kEventTSMDocumentAccessGetFirstRectForRange = 11
};

/// Constants.
enum {
    /// Event TSM document access lock document.
    kEventTSMDocumentAccessLockDocument = 8
};

/// Constants.
enum {
    /// Event TSM document access unlock document.
    kEventTSMDocumentAccessUnlockDocument = 9
};

/// Constants.
enum {
    /// Event text input update active input area.
    kEventTextInputUpdateActiveInputArea = 1
};

/// Constants.
enum {
    /// Event text input unicode for key event.
    kEventTextInputUnicodeForKeyEvent = 2
};

/// Constants.
enum {
    /// Event text input offset to pos.
    kEventTextInputOffsetToPos = 3
};

/// Constants.
enum {
    /// Event text input pos to offset.
    kEventTextInputPosToOffset = 4
};

/// Constants.
enum {
    /// Event text input show hide bottom window.
    kEventTextInputShowHideBottomWindow = 5
};

/// Constants.
enum {
    /// Event text input get selected text.
    kEventTextInputGetSelectedText = 6
};

/// Constants.
enum {
    /// Event text input unicode text.
    kEventTextInputUnicodeText = 7
};

/// Constants.
enum {
    /// Event text input filter text.
    kEventTextInputFilterText = 14
};

/// Constants.
enum {
    /// Event text input is mouse event in inline input area.
    kEventTextInputIsMouseEventInInlineInputArea = 16
};

/// Constants.
enum {
    /// Event raw key down.
    kEventRawKeyDown = 1
};

/// Constants.
enum {
    /// Event raw key repeat.
    kEventRawKeyRepeat = 2
};

/// Constants.
enum {
    /// Event raw key up.
    kEventRawKeyUp = 3
};

/// Constants.
enum {
    /// Event raw key modifiers changed.
    kEventRawKeyModifiersChanged = 4
};

/// Constants.
enum {
    /// Event hot key pressed.
    kEventHotKeyPressed = 5
};

/// Constants.
enum {
    /// Event hot key released.
    kEventHotKeyReleased = 6
};

/// Event key modifier values.
enum {
    /// Event key modifier: num lock bit.
    kEventKeyModifierNumLockBit = 16,
    /// Event key modifier: fn bit.
    kEventKeyModifierFnBit = 17
};

/// Event key modifier values.
enum {
    /// Event key modifier: num lock mask.
    kEventKeyModifierNumLockMask = 1 << kEventKeyModifierNumLockBit,
    /// Event key modifier: fn mask.
    kEventKeyModifierFnMask = 1 << kEventKeyModifierFnBit
};

/// Constants.
enum {
    /// Event app activated.
    kEventAppActivated = 1
};

/// Constants.
enum {
    /// Event app deactivated.
    kEventAppDeactivated = 2
};

/// Constants.
enum {
    /// Event app quit.
    kEventAppQuit = 3
};

/// Constants.
enum {
    /// Event app launch notification.
    kEventAppLaunchNotification = 4
};

/// Constants.
enum {
    /// Event app launched.
    kEventAppLaunched = 5
};

/// Constants.
enum {
    /// Event app terminated.
    kEventAppTerminated = 6
};

/// Constants.
enum {
    /// Event app front switched.
    kEventAppFrontSwitched = 7
};

/// Constants.
enum {
    /// Event app hidden.
    kEventAppHidden = 107
};

/// Constants.
enum {
    /// Event app shown.
    kEventAppShown = 108
};

/// Constants.
enum {
    /// Event app system UI mode changed.
    kEventAppSystemUIModeChanged = 109
};

/// Avail bounds changed for values.
enum {
    /// Avail bounds changed for: dock.
    kAvailBoundsChangedForDock = 1 << 0,
    /// Avail bounds changed for: display.
    kAvailBoundsChangedForDisplay = 1 << 1,
    /// Avail bounds changed for: menu bar.
    kAvailBoundsChangedForMenuBar = 1 << 2
};

/// Constants.
enum {
    /// Event app available window bounds changed.
    kEventAppAvailableWindowBoundsChanged = 110
};

/// Constants.
enum {
    /// Event app active window changed.
    kEventAppActiveWindowChanged = 111
};

/// Constants.
enum {
    /// Event app get dock tile menu.
    kEventAppGetDockTileMenu = 20
};

/// Constants.
enum {
    /// Event app update dock tile.
    kEventAppUpdateDockTile = 21
};

/// Constants.
enum {
    /// Event app focus menu bar.
    kEventAppFocusMenuBar = 8
};

/// Constants.
enum {
    /// Event app focus next document window.
    kEventAppFocusNextDocumentWindow = 9
};

/// Constants.
enum {
    /// Event app focus next floating window.
    kEventAppFocusNextFloatingWindow = 10
};

/// Constants.
enum {
    /// Event app focus toolbar.
    kEventAppFocusToolbar = 11
};

/// Constants.
enum {
    /// Event app focus drawer.
    kEventAppFocusDrawer = 12
};

/// Constants.
enum {
    /// Event app is event in instant mouser.
    kEventAppIsEventInInstantMouser = 104
};

/// Constants.
enum {
    /// Event apple event.
    kEventAppleEvent = 1
};

/// Constants.
enum {
    /// Event window activated.
    kEventWindowActivated = 5
};

/// Constants.
enum {
    /// Event window deactivated.
    kEventWindowDeactivated = 6
};

/// Constants.
enum {
    /// Event window handle activate.
    kEventWindowHandleActivate = 91
};

/// Constants.
enum {
    /// Event window handle deactivate.
    kEventWindowHandleDeactivate = 92
};

/// Constants.
enum {
    /// Event window get click activation.
    kEventWindowGetClickActivation = 7
};

/// HI modal click values.
enum {
    /// HI modal click: is modal.
    kHIModalClickIsModal = 1 << 0,
    /// HI modal click: allow event.
    kHIModalClickAllowEvent = 1 << 1,
    /// HI modal click: announce.
    kHIModalClickAnnounce = 1 << 2,
    /// HI modal click: raise window.
    kHIModalClickRaiseWindow = 1 << 3
};

/// The HI modal click result type.
typedef UInt32 HIModalClickResult;

/// Constants.
enum {
    /// Type modal click result.
    typeModalClickResult = 'wmcr',
    /// Type window modality.
    typeWindowModality = 'wmod',
    /// Event param modal click result.
    kEventParamModalClickResult = typeModalClickResult,
    /// Event param modal window.
    kEventParamModalWindow = 'mwin',
    /// Event param window modality.
    kEventParamWindowModality = typeWindowModality
};

/// Constants.
enum {
    /// Event window get click modality.
    kEventWindowGetClickModality = 8
};

/// Window bounds change values.
enum {
    /// Window bounds change: user drag.
    kWindowBoundsChangeUserDrag = (1 << 0),
    /// Window bounds change: user resize.
    kWindowBoundsChangeUserResize = (1 << 1),
    /// Window bounds change: size changed.
    kWindowBoundsChangeSizeChanged = (1 << 2),
    /// Window bounds change: origin changed.
    kWindowBoundsChangeOriginChanged = (1 << 3),
    /// Window bounds change: zoom.
    kWindowBoundsChangeZoom = (1 << 4)
};

/// Constants.
enum {
    /// Event window showing.
    kEventWindowShowing = 22
};

/// Constants.
enum {
    /// Event window hiding.
    kEventWindowHiding = 23
};

/// Constants.
enum {
    /// Event window shown.
    kEventWindowShown = 24
};

/// Constants.
enum {
    /// Event window hidden.
    kEventWindowHidden = 25
};

/// Constants.
enum {
    /// Event window collapsing.
    kEventWindowCollapsing = 86
};

/// Constants.
enum {
    /// Event window collapsed.
    kEventWindowCollapsed = 67
};

/// Constants.
enum {
    /// Event window expanding.
    kEventWindowExpanding = 87
};

/// Constants.
enum {
    /// Event window expanded.
    kEventWindowExpanded = 70
};

/// Constants.
enum {
    /// Event window zoomed.
    kEventWindowZoomed = 76
};

/// Constants.
enum {
    /// Event window bounds changing.
    kEventWindowBoundsChanging = 26
};

/// Constants.
enum {
    /// Event window bounds changed.
    kEventWindowBoundsChanged = 27
};

/// Constants.
enum {
    /// Event window resize started.
    kEventWindowResizeStarted = 28
};

/// Constants.
enum {
    /// Event window resize completed.
    kEventWindowResizeCompleted = 29
};

/// Constants.
enum {
    /// Event window drag started.
    kEventWindowDragStarted = 30
};

/// Constants.
enum {
    /// Event window drag completed.
    kEventWindowDragCompleted = 31
};

/// Constants.
enum {
    /// Event window closed.
    kEventWindowClosed = 73
};

/// Constants.
enum {
    /// Event window transition started.
    kEventWindowTransitionStarted = 88
};

/// Constants.
enum {
    /// Event window transition completed.
    kEventWindowTransitionCompleted = 89
};

/// Constants.
enum {
    /// Event window cursor change.
    kEventWindowCursorChange = 40
};

/// Constants.
enum {
    /// Event window collapse.
    kEventWindowCollapse = 66
};

/// Constants.
enum {
    /// Event window collapse all.
    kEventWindowCollapseAll = 68
};

/// Constants.
enum {
    /// Event window expand.
    kEventWindowExpand = 69
};

/// Constants.
enum {
    /// Event window expand all.
    kEventWindowExpandAll = 71
};

/// Constants.
enum {
    /// Event window close.
    kEventWindowClose = 72
};

/// Constants.
enum {
    /// Event window close all.
    kEventWindowCloseAll = 74
};

/// Constants.
enum {
    /// Event window zoom.
    kEventWindowZoom = 75
};

/// Constants.
enum {
    /// Event window zoom all.
    kEventWindowZoomAll = 77
};

/// Constants.
enum {
    /// Event window contextual menu select.
    kEventWindowContextualMenuSelect = 78
};

/// Constants.
enum {
    /// Event window path select.
    kEventWindowPathSelect = 79
};

/// Constants.
enum {
    /// Event window get ideal size.
    kEventWindowGetIdealSize = 80
};

/// Constants.
enum {
    /// Event window get ideal standard state.
    kEventWindowGetIdealStandardState = 93
};

/// Constants.
enum {
    /// Event window get minimum size.
    kEventWindowGetMinimumSize = 81
};

/// Constants.
enum {
    /// Event window get maximum size.
    kEventWindowGetMaximumSize = 82
};

/// Constants.
enum {
    /// Event window constrain.
    kEventWindowConstrain = 83
};

/// Constants.
enum {
    /// Event window restore from dock.
    kEventWindowRestoreFromDock = 84
};

/// Constants.
enum {
    /// Event window proxy begin drag.
    kEventWindowProxyBeginDrag = 128
};

/// Constants.
enum {
    /// Event window proxy end drag.
    kEventWindowProxyEndDrag = 129
};

/// Constants.
enum {
    /// Event window get dock tile menu.
    kEventWindowGetDockTileMenu = 90
};

/// Constants.
enum {
    /// Event window update dock tile.
    kEventWindowUpdateDockTile = 94
};

/// Constants.
enum {
    /// Event window color space changed.
    kEventWindowColorSpaceChanged = 95
};

/// Constants.
enum {
    /// Event window restored after relaunch.
    kEventWindowRestoredAfterRelaunch = 96
};

/// Constants.
enum {
    /// Event window toolbar switch mode.
    kEventWindowToolbarSwitchMode = 150
};

/// Constants.
enum {
    /// Event window focus acquired.
    kEventWindowFocusAcquired = 200
};

/// Constants.
enum {
    /// Event window focus relinquish.
    kEventWindowFocusRelinquish = 201
};

/// Constants.
enum {
    /// Event window focus lost.
    kEventWindowFocusLost = 205
};

/// Constants.
enum {
    /// Event window focus restored.
    kEventWindowFocusRestored = 206
};

/// Constants.
enum {
    /// Event window focus content.
    kEventWindowFocusContent = 202
};

/// Constants.
enum {
    /// Event window focus toolbar.
    kEventWindowFocusToolbar = 203
};

/// Constants.
enum {
    /// Event window focus drawer.
    kEventWindowFocusDrawer = 204
};

/// Constants.
enum {
    /// Event window sheet opening.
    kEventWindowSheetOpening = 210
};

/// Constants.
enum {
    /// Event window sheet opened.
    kEventWindowSheetOpened = 211
};

/// Constants.
enum {
    /// Event window sheet closing.
    kEventWindowSheetClosing = 212
};

/// Constants.
enum {
    /// Event window sheet closed.
    kEventWindowSheetClosed = 213
};

/// Constants.
enum {
    /// Event window drawer opening.
    kEventWindowDrawerOpening = 220
};

/// Constants.
enum {
    /// Event window drawer opened.
    kEventWindowDrawerOpened = 221
};

/// Constants.
enum {
    /// Event window drawer closing.
    kEventWindowDrawerClosing = 222
};

/// Constants.
enum {
    /// Event window drawer closed.
    kEventWindowDrawerClosed = 223
};

/// Constants.
enum {
    /// Event window draw frame.
    kEventWindowDrawFrame = 1000
};

/// Constants.
enum {
    /// Event window draw part.
    kEventWindowDrawPart = 1001
};

/// Constants.
enum {
    /// Event window get region.
    kEventWindowGetRegion = 1002
};

/// Constants.
enum {
    /// Event window hit test.
    kEventWindowHitTest = 1003
};

/// Constants.
enum {
    /// Event window init.
    kEventWindowInit = 1004
};

/// Constants.
enum {
    /// Event window dispose.
    kEventWindowDispose = 1005
};

/// Constants.
enum {
    /// Event window drag hilite.
    kEventWindowDragHilite = 1006
};

/// Constants.
enum {
    /// Event window modified.
    kEventWindowModified = 1007
};

/// Constants.
enum {
    /// Event window setup proxy drag image.
    kEventWindowSetupProxyDragImage = 1008
};

/// Constants.
enum {
    /// Event window state changed.
    kEventWindowStateChanged = 1009
};

/// Constants.
enum {
    /// Event window measure title.
    kEventWindowMeasureTitle = 1010
};

/// Constants.
enum {
    /// Event window draw grow box.
    kEventWindowDrawGrowBox = 1011
};

/// Constants.
enum {
    /// Event window get grow image region.
    kEventWindowGetGrowImageRegion = 1012
};

/// Constants.
enum {
    /// Event window paint.
    kEventWindowPaint = 1013
};

/// Constants.
enum {
    /// Event window attributes changed.
    kEventWindowAttributesChanged = 1019
};

/// Constants.
enum {
    /// Event window title changed.
    kEventWindowTitleChanged = 1020
};

/// Constants.
enum {
    /// Event window get full screen content size.
    kEventWindowGetFullScreenContentSize = 240
};

/// Constants.
enum {
    /// Event window full screen enter started.
    kEventWindowFullScreenEnterStarted = 241
};

/// Constants.
enum {
    /// Event window full screen enter completed.
    kEventWindowFullScreenEnterCompleted = 242
};

/// Constants.
enum {
    /// Event window full screen exit started.
    kEventWindowFullScreenExitStarted = 243
};

/// Constants.
enum {
    /// Event window full screen exit completed.
    kEventWindowFullScreenExitCompleted = 244
};

/// Constants.
enum {
    /// Menu context menu bar.
    kMenuContextMenuBar = 1 << 0
};

/// Menu context values.
enum {
    /// Menu context: pull down.
    kMenuContextPullDown = 1 << 8,
    /// Menu context: pop up.
    kMenuContextPopUp = 1 << 9,
    /// Menu context: submenu.
    kMenuContextSubmenu = 1 << 10
};

/// Menu context values.
enum {
    /// Menu context: menu bar tracking.
    kMenuContextMenuBarTracking = 1 << 16,
    /// Menu context: pop up tracking.
    kMenuContextPopUpTracking = 1 << 17,
    /// Menu context: key matching.
    kMenuContextKeyMatching = 1 << 18,
    /// Menu context: menu enabling.
    kMenuContextMenuEnabling = 1 << 19,
    /// Menu context: command ID search.
    kMenuContextCommandIDSearch = 1 << 20,
    /// Menu context: inspection.
    kMenuContextInspection = 1 << 22,
    /// Menu context: contextual menu.
    kMenuContextContextualMenu = 1 << 23
};

/// Menu context dont update values.
enum {
    /// Menu context dont update: text.
    kMenuContextDontUpdateText = 1 << 24,
    /// Menu context dont update: key.
    kMenuContextDontUpdateKey = 1 << 25,
    /// Menu context dont update: icon.
    kMenuContextDontUpdateIcon = 1 << 26,
    /// Menu context dont update: enabled.
    kMenuContextDontUpdateEnabled = 1 << 27
};

/// HI menu values.
enum {
    /// HI menu: right direction.
    kHIMenuRightDirection = 0,
    /// HI menu: left direction.
    kHIMenuLeftDirection = 1,
    /// HI menu: center direction.
    kHIMenuCenterDirection = 2
};

/// Constants.
enum {
    /// Event menu begin tracking.
    kEventMenuBeginTracking = 1
};

/// Constants.
enum {
    /// Event menu end tracking.
    kEventMenuEndTracking = 2
};

/// Constants.
enum {
    /// Event menu change tracking mode.
    kEventMenuChangeTrackingMode = 3
};

/// Constants.
enum {
    /// Event menu opening.
    kEventMenuOpening = 4
};

/// Constants.
enum {
    /// Event menu closed.
    kEventMenuClosed = 5
};

/// Constants.
enum {
    /// Event menu target item.
    kEventMenuTargetItem = 6
};

/// Constants.
enum {
    /// Event menu match key.
    kEventMenuMatchKey = 7
};

/// Constants.
enum {
    /// Event menu enable items.
    kEventMenuEnableItems = 8
};

/// Constants.
enum {
    /// Event menu populate.
    kEventMenuPopulate = 9
};

/// Constants.
enum {
    /// Event menu dispose.
    kEventMenuDispose = 1001
};

/// Constants.
enum {
    /// Event menu measure item width.
    kEventMenuMeasureItemWidth = 100
};

/// Constants.
enum {
    /// Event menu measure item height.
    kEventMenuMeasureItemHeight = 101
};

/// Constants.
enum {
    /// Event menu draw item.
    kEventMenuDrawItem = 102
};

/// Constants.
enum {
    /// Event menu draw item content.
    kEventMenuDrawItemContent = 103
};

/// Constants.
enum {
    /// Event menu calculate size.
    kEventMenuCalculateSize = 1004
};

/// Constants.
enum {
    /// Event menu create frame view.
    kEventMenuCreateFrameView = 1005
};

/// Constants.
enum {
    /// Event menu get frame bounds.
    kEventMenuGetFrameBounds = 1006
};

/// Constants.
enum {
    /// Event menu become scrollable.
    kEventMenuBecomeScrollable = 1007
};

/// Constants.
enum {
    /// Event menu cease to be scrollable.
    kEventMenuCeaseToBeScrollable = 1008
};

/// Constants.
enum {
    /// Event menu bar shown.
    kEventMenuBarShown = 2000
};

/// Constants.
enum {
    /// Event menu bar hidden.
    kEventMenuBarHidden = 2001
};

/// Constants.
enum {
    /// Event command process.
    kEventCommandProcess = 1
};

/// Constants.
enum {
    /// Event command update status.
    kEventCommandUpdateStatus = 2
};

/// HI command values.
enum {
    /// HI command: OK.
    kHICommandOK = 'ok  ',
    /// HI command: cancel.
    kHICommandCancel = 'not!',
    /// HI command: quit.
    kHICommandQuit = 'quit',
    /// HI command: quit and discard windows.
    kHICommandQuitAndDiscardWindows = 'qudw',
    /// HI command: quit and keep windows.
    kHICommandQuitAndKeepWindows = 'qukw',
    /// HI command: undo.
    kHICommandUndo = 'undo',
    /// HI command: redo.
    kHICommandRedo = 'redo',
    /// HI command: cut.
    kHICommandCut = 'cut ',
    /// HI command: copy.
    kHICommandCopy = 'copy',
    /// HI command: paste.
    kHICommandPaste = 'past',
    /// HI command: clear.
    kHICommandClear = 'clea',
    /// HI command: select all.
    kHICommandSelectAll = 'sall',
    /// HI command: hide.
    kHICommandHide = 'hide',
    /// HI command: hide others.
    kHICommandHideOthers = 'hido',
    /// HI command: show all.
    kHICommandShowAll = 'shal',
    /// HI command: preferences.
    kHICommandPreferences = 'pref',
    /// HI command: zoom window.
    kHICommandZoomWindow = 'zoom',
    /// HI command: minimize window.
    kHICommandMinimizeWindow = 'mini',
    /// HI command: minimize all.
    kHICommandMinimizeAll = 'mina',
    /// HI command: maximize window.
    kHICommandMaximizeWindow = 'maxi',
    /// HI command: maximize all.
    kHICommandMaximizeAll = 'maxa',
    /// HI command: arrange in front.
    kHICommandArrangeInFront = 'frnt',
    /// HI command: bring all to front.
    kHICommandBringAllToFront = 'bfrt',
    /// HI command: window list separator.
    kHICommandWindowListSeparator = 'wldv',
    /// HI command: window list terminator.
    kHICommandWindowListTerminator = 'wlst',
    /// HI command: select window.
    kHICommandSelectWindow = 'swin',
    /// HI command: rotate windows forward.
    kHICommandRotateWindowsForward = 'rotw',
    /// HI command: rotate windows backward.
    kHICommandRotateWindowsBackward = 'rotb',
    /// HI command: rotate floating windows forward.
    kHICommandRotateFloatingWindowsForward = 'rtfw',
    /// HI command: rotate floating windows backward.
    kHICommandRotateFloatingWindowsBackward = 'rtfb',
    /// HI command: toggle full screen.
    kHICommandToggleFullScreen = 'fsm ',
    /// HI command: about.
    kHICommandAbout = 'abou',
    /// HI command: new.
    kHICommandNew = 'new ',
    /// HI command: open.
    kHICommandOpen = 'open',
    /// HI command: close.
    kHICommandClose = 'clos',
    /// HI command: close all.
    kHICommandCloseAll = 'cloa',
    /// HI command: close file.
    kHICommandCloseFile = 'clof',
    /// HI command: save.
    kHICommandSave = 'save',
    /// HI command: save as.
    kHICommandSaveAs = 'svas',
    /// HI command: revert.
    kHICommandRevert = 'rvrt',
    /// HI command: print.
    kHICommandPrint = 'prnt',
    /// HI command: page setup.
    kHICommandPageSetup = 'page',
    /// HI command: app help.
    kHICommandAppHelp = 'ahlp',
    /// HI command: show character palette.
    kHICommandShowCharacterPalette = 'chrp',
    /// HI command: show spelling panel.
    kHICommandShowSpellingPanel = 'shsp',
    /// HI command: check spelling.
    kHICommandCheckSpelling = 'cksp',
    /// HI command: change spelling.
    kHICommandChangeSpelling = 'chsp',
    /// HI command: check spelling as you type.
    kHICommandCheckSpellingAsYouType = 'aspc',
    /// HI command: ignore spelling.
    kHICommandIgnoreSpelling = 'igsp',
    /// HI command: learn word.
    kHICommandLearnWord = 'lrwd',
    /// HI command: start dictation.
    kHICommandStartDictation = 'sdct'
};

/// HI command from values.
enum {
    /// HI command from: menu.
    kHICommandFromMenu = (1 << 0),
    /// HI command from: control.
    kHICommandFromControl = (1 << 1),
    /// HI command from: window.
    kHICommandFromWindow = (1 << 2)
};

/// The layout of an HI command.
struct HICommand {
    /// Attributes.
    UInt32 attributes;
    /// Command ID.
    UInt32 commandID;
    struct {
        /// Menu ref.
        MenuRef menuRef;
        /// Menu item index.
        MenuItemIndex menuItemIndex;
    /// Menu.
    } menu;
};

/// The HI command record.
typedef struct HICommand HICommand;

/// The layout of an HI command extended.
struct HICommandExtended {
    /// Attributes.
    UInt32 attributes;
    /// Command ID.
    UInt32 commandID;
    union {
        /// Control.
        ControlRef control;
        /// Window.
        WindowRef window;
        struct {
            /// Menu ref.
            MenuRef menuRef;
            /// Menu item index.
            MenuItemIndex menuItemIndex;
        /// Menu.
        } menu;
    /// Source.
    } source;
};

/// The HI command extended record.
typedef struct HICommandExtended HICommandExtended;

/// Constants.
enum {
    /// Event control click.
    kEventControlClick = 13
};

/// Constants.
enum {
    /// Event control hit.
    kEventControlHit = 1
};

/// Constants.
enum {
    /// Event control initialize.
    kEventControlInitialize = 1000
};

/// Constants.
enum {
    /// Event control dispose.
    kEventControlDispose = 1001
};

/// Constants.
enum {
    /// Event control get optimal bounds.
    kEventControlGetOptimalBounds = 1003
};

/// Constants.
enum {
    /// Event control optimal bounds changed.
    kEventControlOptimalBoundsChanged = 1004
};

/// Constants.
enum {
    /// Event control simulate hit.
    kEventControlSimulateHit = 2
};

/// Constants.
enum {
    /// Event control hit test.
    kEventControlHitTest = 3
};

/// Constants.
enum {
    /// Event control draw.
    kEventControlDraw = 4
};

/// Constants.
enum {
    /// Event control apply text color.
    kEventControlApplyTextColor = 6
};

/// Constants.
enum {
    /// Event control get next focus candidate.
    kEventControlGetNextFocusCandidate = 14
};

/// Constants.
enum {
    /// Event control get auto toggle value.
    kEventControlGetAutoToggleValue = 15
};

/// Constants.
enum {
    /// Event control intercept subview click.
    kEventControlInterceptSubviewClick = 16
};

/// Constants.
enum {
    /// Event control get click activation.
    kEventControlGetClickActivation = 17
};

/// Constants.
enum {
    /// Event control drag enter.
    kEventControlDragEnter = 18
};

/// Constants.
enum {
    /// Event control drag within.
    kEventControlDragWithin = 19
};

/// Constants.
enum {
    /// Event control drag leave.
    kEventControlDragLeave = 20
};

/// Constants.
enum {
    /// Event control drag receive.
    kEventControlDragReceive = 21
};

/// Constants.
enum {
    /// Event control set focus part.
    kEventControlSetFocusPart = 7
};

/// Constants.
enum {
    /// Event control get focus part.
    kEventControlGetFocusPart = 8
};

/// Constants.
enum {
    /// Event control activate.
    kEventControlActivate = 9
};

/// Constants.
enum {
    /// Event control deactivate.
    kEventControlDeactivate = 10
};

/// Constants.
enum {
    /// Event control set cursor.
    kEventControlSetCursor = 11
};

/// Constants.
enum {
    /// Event control contextual menu click.
    kEventControlContextualMenuClick = 12
};

/// Constants.
enum {
    /// Event control track.
    kEventControlTrack = 51
};

/// Constants.
enum {
    /// Event control get scroll to here start point.
    kEventControlGetScrollToHereStartPoint = 52
};

/// Constants.
enum {
    /// Event control get indicator drag constraint.
    kEventControlGetIndicatorDragConstraint = 53
};

/// Constants.
enum {
    /// Event control indicator moved.
    kEventControlIndicatorMoved = 54
};

/// Constants.
enum {
    /// Event control ghosting finished.
    kEventControlGhostingFinished = 55
};

/// Constants.
enum {
    /// Event control get action proc part.
    kEventControlGetActionProcPart = 56
};

/// Constants.
enum {
    /// Event control get part region.
    kEventControlGetPartRegion = 101
};

/// Constants.
enum {
    /// Event control get part bounds.
    kEventControlGetPartBounds = 102
};

/// Constants.
enum {
    /// Event control set data.
    kEventControlSetData = 103
};

/// Constants.
enum {
    /// Event control get data.
    kEventControlGetData = 104
};

/// Constants.
enum {
    /// Event control get size constraints.
    kEventControlGetSizeConstraints = 105
};

/// Constants.
enum {
    /// Event control get frame metrics.
    kEventControlGetFrameMetrics = 106
};

/// Constants.
enum {
    /// Event control value field changed.
    kEventControlValueFieldChanged = 151
};

/// Constants.
enum {
    /// Event control added sub control.
    kEventControlAddedSubControl = 152
};

/// Constants.
enum {
    /// Event control removing sub control.
    kEventControlRemovingSubControl = 153
};

/// Constants.
enum {
    /// Event control bounds changed.
    kEventControlBoundsChanged = 154
};

/// Constants.
enum {
    /// Event control invalidate for size change.
    kEventControlInvalidateForSizeChange = 22
};

/// Constants.
enum {
    /// Event control visibility changed.
    kEventControlVisibilityChanged = 157
};

/// Constants.
enum {
    /// Event control owning window changed.
    kEventControlOwningWindowChanged = 159
};

/// Constants.
enum {
    /// Event control title changed.
    kEventControlTitleChanged = 158
};

/// Constants.
enum {
    /// Event control hilite changed.
    kEventControlHiliteChanged = 160
};

/// Constants.
enum {
    /// Event control enabled state changed.
    kEventControlEnabledStateChanged = 161
};

/// Constants.
enum {
    /// Event control layout info changed.
    kEventControlLayoutInfoChanged = 162
};

/// Constants.
enum {
    /// Event control focus part changed.
    kEventControlFocusPartChanged = 164
};

/// Control bounds change values.
enum {
    /// Control bounds change: size changed.
    kControlBoundsChangeSizeChanged = (1 << 2),
    /// Control bounds change: position changed.
    kControlBoundsChangePositionChanged = (1 << 3)
};

/// Constants.
enum {
    /// Event tablet point.
    kEventTabletPoint = 1
};

/// Constants.
enum {
    /// Event tablet proximity.
    kEventTabletProximity = 2
};

/// The layout of a tablet point rec.
struct TabletPointRec {
    /// Abs x.
    SInt32 absX;
    /// Abs y.
    SInt32 absY;
    /// Abs z.
    SInt32 absZ;
    /// Buttons.
    UInt16 buttons;
    /// Pressure.
    UInt16 pressure;
    /// Tilt x.
    SInt16 tiltX;
    /// Tilt y.
    SInt16 tiltY;
    /// Rotation.
    UInt16 rotation;
    /// Tangential pressure.
    SInt16 tangentialPressure;
    /// Device ID.
    UInt16 deviceID;
    /// Vendor 1.
    SInt16 vendor1;
    /// Vendor 2.
    SInt16 vendor2;
    /// Vendor 3.
    SInt16 vendor3;
};

/// The tablet point rec record.
typedef struct TabletPointRec TabletPointRec;

/// The tablet pointer rec type.
typedef TabletPointRec TabletPointerRec;

/// The layout of a tablet proximity rec.
struct TabletProximityRec {
    /// Vendor ID.
    UInt16 vendorID;
    /// Tablet ID.
    UInt16 tabletID;
    /// Pointer ID.
    UInt16 pointerID;
    /// Device ID.
    UInt16 deviceID;
    /// System tablet ID.
    UInt16 systemTabletID;
    /// Vendor pointer type.
    UInt16 vendorPointerType;
    /// Pointer serial number.
    UInt32 pointerSerialNumber;
    /// Unique ID.
    UInt64 uniqueID;
    /// Capability mask.
    UInt32 capabilityMask;
    /// Pointer type.
    UInt8 pointerType;
    /// Enter proximity.
    UInt8 enterProximity;
};

/// The tablet proximity rec record.
typedef struct TabletProximityRec TabletProximityRec;

/// Constants.
enum {
    /// Type FS volume ref num.
    typeFSVolumeRefNum = 'voln'
};

/// Constants.
enum {
    /// Event volume mounted.
    kEventVolumeMounted = 1
};

/// Constants.
enum {
    /// Event volume unmounted.
    kEventVolumeUnmounted = 2
};

/// Constants.
enum {
    /// Event appearance scroll bar variant changed.
    kEventAppearanceScrollBarVariantChanged = 1
};

/// Constants.
enum {
    /// Event service copy.
    kEventServiceCopy = 1
};

/// Constants.
enum {
    /// Event service paste.
    kEventServicePaste = 2
};

/// Constants.
enum {
    /// Event service get types.
    kEventServiceGetTypes = 3
};

/// Constants.
enum {
    /// Event service perform.
    kEventServicePerform = 4
};

/// HI services menu provider name.
#define kHIServicesMenuProviderName CFSTR ("kHIServicesMenuProviderName")

/// HI services menu item name.
#define kHIServicesMenuItemName CFSTR ("kHIServicesMenuItemName")

/// HI services menu char code.
#define kHIServicesMenuCharCode CFSTR ("kHIServicesMenuCharCode")

/// HI services menu key modifiers.
#define kHIServicesMenuKeyModifiers CFSTR ("kHIServicesMenuKeyModifiers")

#if !__LP64__
/// The Services menu's command keys, as dictionaries in a new array.
extern OSStatus CopyServicesMenuCommandKeys(CFArrayRef *outCommandKeyArray);
#endif

/// Constants.
enum {
    /// Event system time date changed.
    kEventSystemTimeDateChanged = 2
};

/// Constants.
enum {
    /// Event system displays asleep.
    kEventSystemDisplaysAsleep = 3
};

/// Constants.
enum {
    /// Event system displays awake.
    kEventSystemDisplaysAwake = 4
};

/// Constants.
enum {
    /// Event system display reconfigured.
    kEventSystemDisplayReconfigured = 6
};

/// Constants.
enum {
    /// Event system user session activated.
    kEventSystemUserSessionActivated = 10
};

/// Constants.
enum {
    /// Event system user session deactivated.
    kEventSystemUserSessionDeactivated = 11
};

/// Gets application event target.
extern EventTargetRef GetApplicationEventTarget(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets event dispatcher target.
extern EventTargetRef GetEventDispatcherTarget(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets event monitor target.
extern EventTargetRef GetEventMonitorTarget(void) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// Install application event handler.
#define InstallApplicationEventHandler(handler, numTypes, list, userData, outHandlerRef) InstallEventHandler (GetApplicationEventTarget (), (handler), (numTypes), (list), (userData), (outHandlerRef))

/// Install HI object event handler.
#define InstallHIObjectEventHandler(target, handler, numTypes, list, userData, outHandlerRef) InstallEventHandler (HIObjectGetEventTarget (target), (handler), (numTypes), (list), (userData), (outHandlerRef))

/// Install window event handler.
#define InstallWindowEventHandler(target, handler, numTypes, list, userData, outHandlerRef) InstallEventHandler (GetWindowEventTarget (target), (handler), (numTypes), (list), (userData), (outHandlerRef))

/// Install control event handler.
#define InstallControlEventHandler(target, handler, numTypes, list, userData, outHandlerRef) InstallEventHandler (GetControlEventTarget (target), (handler), (numTypes), (list), (userData), (outHandlerRef))

/// Install menu event handler.
#define InstallMenuEventHandler(target, handler, numTypes, list, userData, outHandlerRef) InstallEventHandler (GetMenuEventTarget (target), (handler), (numTypes), (list), (userData), (outHandlerRef))

/// HI view install event handler.
#define HIViewInstallEventHandler(target, handler, numTypes, list, userData, outHandlerRef) InstallEventHandler (HIObjectGetEventTarget ((HIObjectRef) (target)), (handler), (numTypes), (list), (userData), (outHandlerRef))

/// DEFINE ONE SHOT HANDLER GETTER.
#define DEFINE_ONE_SHOT_HANDLER_GETTER(x) EventHandlerUPP Get##x##UPP () \
{ static EventHandlerUPP sHandler = NULL; if (sHandler == NULL) sHandler = NewEventHandlerUPP (x); return sHandler; \
}

/// Send event to application.
#define SendEventToApplication(e) SendEventToEventTarget ((e), GetApplicationEventTarget ())

/// Send event to HI object.
#define SendEventToHIObject(e, t) SendEventToEventTarget ((e), HIObjectGetEventTarget (t))

/// Send event to window.
#define SendEventToWindow(e, t) SendEventToEventTarget ((e), GetWindowEventTarget (t))

/// Send event to control.
#define SendEventToControl(e, t) SendEventToEventTarget ((e), GetControlEventTarget (t))

/// Send event to menu.
#define SendEventToMenu(e, t) SendEventToEventTarget ((e), GetMenuEventTarget (t))

/// Send event to user focus.
#define SendEventToUserFocus(e) SendEventToEventTarget ((e), GetUserFocusEventTarget ())

/// Processes HI command.
extern OSStatus ProcessHICommand(const HICommand *inCommand) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// The layout of an event hot key ID.
struct EventHotKeyID {
    /// Signature.
    OSType signature;
    /// Id.
    UInt32 id;
};

/// The event hot key ID record.
typedef struct EventHotKeyID EventHotKeyID;

/// The opaque struct behind an event hot key ref reference.
struct OpaqueEventHotKeyRef;

/// An opaque reference to an event hot key.
typedef struct OpaqueEventHotKeyRef *EventHotKeyRef;

/// Event hot key values.
enum {
    /// Event hot key: no options.
    kEventHotKeyNoOptions = 0,
    /// Event hot key: exclusive.
    kEventHotKeyExclusive = (1 << 0)
};

/// Registers event hot key.
extern OSStatus RegisterEventHotKey(UInt32 inHotKeyCode, UInt32 inHotKeyModifiers, EventHotKeyID inHotKeyID, EventTargetRef inTarget, OptionBits inOptions, EventHotKeyRef *outRef) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Unregisters event hot key.
extern OSStatus UnregisterEventHotKey(EventHotKeyRef inHotKey) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// HI symbolic hot key code.
#define kHISymbolicHotKeyCode CFSTR ("kHISymbolicHotKeyCode")

/// HI symbolic hot key modifiers.
#define kHISymbolicHotKeyModifiers CFSTR ("kHISymbolicHotKeyModifiers")

/// HI symbolic hot key enabled.
#define kHISymbolicHotKeyEnabled CFSTR ("kHISymbolicHotKeyEnabled")

/// Copies symbolic hot keys.
extern OSStatus CopySymbolicHotKeys(CFArrayRef *outHotKeyArray) AVAILABLE_MAC_OS_X_VERSION_10_3_AND_LATER;

/// HI hot key mode all values.
enum {
    /// HI hot key mode all: enabled.
    kHIHotKeyModeAllEnabled = 0,
    /// HI hot key mode all: disabled.
    kHIHotKeyModeAllDisabled = (1 << 0),
    /// HI hot key mode all: disabled except universal access.
    kHIHotKeyModeAllDisabledExceptUniversalAccess = (1 << 1)
};

/// Pushes symbolic hot key mode.
extern void *PushSymbolicHotKeyMode(OptionBits inOptions) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Pops symbolic hot key mode.
extern void PopSymbolicHotKeyMode(void *inToken) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Gets symbolic hot key mode.
extern OptionBits GetSymbolicHotKeyMode(void) AVAILABLE_MAC_OS_X_VERSION_10_4_AND_LATER;

/// Event param ink values.
enum {
    /// Event param ink: text ref.
    kEventParamInkTextRef = 'iwrd',
    /// Event param ink: keyboard shortcut.
    kEventParamInkKeyboardShortcut = 'ikbd',
    /// Event param ink: gesture kind.
    kEventParamInkGestureKind = 'gknd',
    /// Event param ink: gesture bounds.
    kEventParamInkGestureBounds = 'gbnd',
    /// Event param ink: gesture hotspot.
    kEventParamInkGestureHotspot = 'ghot'
};

/// Constants.
enum {
    /// Event ink point.
    kEventInkPoint = 10
};

/// Constants.
enum {
    /// Event ink gesture.
    kEventInkGesture = 11
};

/// Constants.
enum {
    /// Event ink text.
    kEventInkText = 12
};

/// The opaque struct behind a toolbox object class ref reference.
struct OpaqueToolboxObjectClassRef;

/// An opaque reference to a toolbox object class.
typedef struct OpaqueToolboxObjectClassRef *ToolboxObjectClassRef;

#if !__LP64__
/// Registers a class of Toolbox object, whose objects have an event handler.
extern OSStatus RegisterToolboxObjectClass(CFStringRef inClassID, ToolboxObjectClassRef inBaseClass, ItemCount inNumEvents, const EventTypeSpec *inEventList, EventHandlerUPP inEventHandler, void *inEventHandlerData, ToolboxObjectClassRef *outClassRef);

/// Forgets a registered class that has no objects and no classes over it.
extern OSStatus UnregisterToolboxObjectClass(ToolboxObjectClassRef inClassRef);
#endif

/// Constants.
enum {
    /// Event param tablet pointer rec.
    kEventParamTabletPointerRec = 'tbrc',
    /// Type tablet pointer rec.
    typeTabletPointerRec = 'tbrc'
};

/// Event window def values.
enum {
    /// Event window def: draw frame.
    kEventWindowDefDrawFrame = kEventWindowDrawFrame,
    /// Event window def: draw part.
    kEventWindowDefDrawPart = kEventWindowDrawPart,
    /// Event window def: get region.
    kEventWindowDefGetRegion = kEventWindowGetRegion,
    /// Event window def: hit test.
    kEventWindowDefHitTest = kEventWindowHitTest,
    /// Event window def: init.
    kEventWindowDefInit = kEventWindowInit,
    /// Event window def: dispose.
    kEventWindowDefDispose = kEventWindowDispose,
    /// Event window def: drag hilite.
    kEventWindowDefDragHilite = kEventWindowDragHilite,
    /// Event window def: modified.
    kEventWindowDefModified = kEventWindowModified,
    /// Event window def: setup proxy drag image.
    kEventWindowDefSetupProxyDragImage = kEventWindowSetupProxyDragImage,
    /// Event window def: state changed.
    kEventWindowDefStateChanged = kEventWindowStateChanged,
    /// Event window def: measure title.
    kEventWindowDefMeasureTitle = kEventWindowMeasureTitle,
    /// Event window def: draw grow box.
    kEventWindowDefDrawGrowBox = kEventWindowDrawGrowBox,
    /// Event window def: get grow image region.
    kEventWindowDefGetGrowImageRegion = kEventWindowGetGrowImageRegion
};

/// Event values.
enum {
    /// Event: class EPPC.
    kEventClassEPPC = kEventClassAppleEvent,
    /// Event: high level event.
    kEventHighLevelEvent = kEventAppleEvent
};

/// Event values.
enum {
    /// Event: update active input area.
    kEventUpdateActiveInputArea = kEventTextInputUpdateActiveInputArea,
    /// Event: unicode for key event.
    kEventUnicodeForKeyEvent = kEventTextInputUnicodeForKeyEvent,
    /// Event: offset to pos.
    kEventOffsetToPos = kEventTextInputOffsetToPos,
    /// Event: pos to offset.
    kEventPosToOffset = kEventTextInputPosToOffset,
    /// Event: show hide bottom window.
    kEventShowHideBottomWindow = kEventTextInputShowHideBottomWindow,
    /// Event: get selected text.
    kEventGetSelectedText = kEventTextInputGetSelectedText
};

/// Event values.
enum {
    /// Event: process command.
    kEventProcessCommand = kEventCommandProcess,
    /// Event: tablet pointer.
    kEventTabletPointer = kEventTabletPoint
};

/// The event class ID type.
typedef UInt32 EventClassID;

/// The event class type.
typedef UInt32 EventClass;

/// The event type type.
typedef UInt32 EventType;

/// Mouse tracking mouse values.
enum {
    /// Mouse tracking mouse: pressed.
    kMouseTrackingMousePressed = kMouseTrackingMouseDown,
    /// Mouse tracking mouse: released.
    kMouseTrackingMouseReleased = kMouseTrackingMouseUp
};

/// Constants.
enum {
    /// Event control get subview for mouse event.
    kEventControlGetSubviewForMouseEvent = kEventControlInterceptSubviewClick
};

#if !__LP64__

/// Waits for the mouse to move or its button to change, and says where it is in a port.
extern OSStatus TrackMouseLocation(GrafPtr inPort, Point *outPt, MouseTrackingResult *outResult);

/// Waits for the mouse as TrackMouseLocation does, with options, a time limit and the modifier keys.
extern OSStatus TrackMouseLocationWithOptions(GrafPtr inPort, OptionBits inOptions, EventTimeout inTimeout, Point *outPt, UInt32 *outModifiers, MouseTrackingResult *outResult);

/// Waits for the mouse to enter or leave a region, or its button to change.
extern OSStatus TrackMouseRegion(GrafPtr inPort, RgnHandle inRegion, Boolean *ioWasInRgn, MouseTrackingResult *outResult);

// The original Event Manager of the 32-bit Toolbox.

/// The event record a Carbon event makes, or a null event and false.
extern Boolean ConvertEventRefToEventRecord(EventRef inEvent, EventRecord *outEvent);

/// Whether the record a Carbon event makes is of an event mask.
extern Boolean IsEventInMask(EventRef inEvent, EventMask inMask);

// Mouse tracking regions.

/// A mouse tracking region.
typedef struct OpaqueMouseTrackingRef *MouseTrackingRef;

/// How a mouse tracking region is given and clipped.
typedef UInt32 MouseTrackingOptions;
enum {
    /// In the window's coordinates, clipped to its content.
    kMouseTrackingOptionsLocalClip = 0,
    /// In the screen's coordinates, clipped to the window's structure.
    kMouseTrackingOptionsGlobalClip = 1,
    /// The local kind.
    kMouseTrackingOptionsStandard = kMouseTrackingOptionsLocalClip
};

/// What names a mouse tracking region.
struct MouseTrackingRegionID {
    /// Its creator's signature.
    OSType signature;
    /// A number of the creator's own.
    SInt32 id;
};
typedef struct MouseTrackingRegionID MouseTrackingRegionID;

/// Makes a region of a window that tells when the mouse enters and leaves it.
extern OSStatus CreateMouseTrackingRegion(WindowRef inWindow, RgnHandle inRegion, RgnHandle inClip, MouseTrackingOptions inOptions, MouseTrackingRegionID inID, void *inRefCon, EventTargetRef inTargetToNotify, MouseTrackingRef *outTrackingRef);

/// Adds an owner to a mouse tracking region.
extern OSStatus RetainMouseTrackingRegion(MouseTrackingRef inMouseRef);

/// Takes an owner from a mouse tracking region; the last disposes of it.
extern OSStatus ReleaseMouseTrackingRegion(MouseTrackingRef inMouseRef);

/// Gives a mouse tracking region a new area and, if one is given, a new clip.
extern OSStatus ChangeMouseTrackingRegion(MouseTrackingRef inMouseRef, RgnHandle inRegion, RgnHandle inClip);

/// Gives a mouse tracking region a new clip, or none.
extern OSStatus ClipMouseTrackingRegion(MouseTrackingRef inMouseRef, RgnHandle inRegion);

/// The ID a mouse tracking region was made with.
extern OSStatus GetMouseTrackingRegionID(MouseTrackingRef inMouseRef, MouseTrackingRegionID *outID);

/// The program's value for a mouse tracking region.
extern OSStatus GetMouseTrackingRegionRefCon(MouseTrackingRef inMouseRef, void **outRefCon);

/// Moves a mouse tracking region and, if one is given, sets its clip.
extern OSStatus MoveMouseTrackingRegion(MouseTrackingRef inMouseRef, SInt16 deltaH, SInt16 deltaV, RgnHandle inClip);

/// Enables or disables a mouse tracking region.
extern OSStatus SetMouseTrackingRegionEnabled(MouseTrackingRef inMouseRef, Boolean inEnabled);

/// Sets the clip of a window's mouse tracking regions of a signature.
extern OSStatus ClipWindowMouseTrackingRegions(WindowRef inWindow, OSType inSignature, RgnHandle inClip);

/// Moves a window's mouse tracking regions of a signature and sets their clip.
extern OSStatus MoveWindowMouseTrackingRegions(WindowRef inWindow, OSType inSignature, SInt16 deltaH, SInt16 deltaV, RgnHandle inClip);

/// Enables or disables a window's mouse tracking regions of a signature.
extern OSStatus SetWindowMouseTrackingRegionsEnabled(WindowRef inWindow, OSType inSignature, Boolean inEnabled);

/// Releases a window's mouse tracking regions of a signature.
extern OSStatus ReleaseWindowMouseTrackingRegions(WindowRef inWindow, OSType inSignature);

// The application's event loop and its targets for 32-bit programs.

/// The event target of a window.
extern EventTargetRef GetWindowEventTarget(WindowRef inWindow);

/// The event target of a control.
extern EventTargetRef GetControlEventTarget(ControlRef inControl);

/// The event target that stands for the user focus.
extern EventTargetRef GetUserFocusEventTarget(void);

/// Waits for events and dispatches them until QuitApplicationEventLoop.
extern void RunApplicationEventLoop(void);

/// Ends the running RunApplicationEventLoop.
extern void QuitApplicationEventLoop(void);

/// Makes a window application-modal and dispatches events until its loop is quit.
extern OSStatus RunAppModalLoopForWindow(WindowRef inWindow);

/// Ends a window's running application-modal loop.
extern OSStatus QuitAppModalLoopForWindow(WindowRef inWindow);

/// Makes a window application-modal without running a loop.
extern OSStatus BeginAppModalStateForWindow(WindowRef inWindow);

/// Ends the state BeginAppModalStateForWindow began.
extern OSStatus EndAppModalStateForWindow(WindowRef inWindow);

/// Gives a window's target the standard window handler, or the application's the standard application handler.
extern OSStatus InstallStandardEventHandler(EventTargetRef inTarget);

/// Takes the standard window handler from a window's target.
extern OSStatus RemoveStandardEventHandler(EventTargetRef inTarget);

/// Installs a timer that fires only while no user input arrives.
extern OSStatus InstallEventLoopIdleTimer(EventLoopRef inEventLoop, EventTimerInterval inDelay, EventTimerInterval inInterval, EventLoopIdleTimerUPP inTimerProc, void *inTimerData, EventLoopTimerRef *outTimer);

/// When a mouse or keyboard event last arrived in the main queue.
extern EventTime GetLastUserEventTime(void);

/// Whether mouse moves are merged in the queue.
extern Boolean IsMouseCoalescingEnabled(void);

/// Turns the merging of mouse moves on or off, and answers how it was.
extern OSStatus SetMouseCoalescingEnabled(Boolean inNewState, Boolean *outOldState);

/// A string of a type's four characters, as the Services events' arrays have. The caller releases it.
extern CFStringRef CreateTypeStringWithOSType(OSType inType);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __CARBONEVENTS__ */
