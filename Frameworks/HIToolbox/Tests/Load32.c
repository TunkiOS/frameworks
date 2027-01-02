// Loads the 32-bit Linux HIToolbox and calls into it through the headers:
// every symbol the library needs resolves, a placeholder that returns a
// status returns unimpErr, and 32-bit-only data is exported. Built with
// HITOOLBOX_SWIFT, for the library that has the Swift target in it, it also
// calls functions the Swift sources export, over the real Core Foundation.
#include <HIToolbox/HIToolbox.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#ifdef HITOOLBOX_SWIFT
#include <sys/stat.h>
#endif

#ifdef HITOOLBOX_SWIFT
static void put16(unsigned char *at, unsigned value) { at[0] = value >> 8; at[1] = value; }
static void put32(unsigned char *at, unsigned long value) { put16(at, value >> 16); put16(at + 2, value & 0xFFFF); }

// The program's own resource file, named for it and beside it, as a
// bundle's is found, in the resource fork format: 'WIND' 128, 'CNTL' 128,
// and a dialog, 'DLOG' 129 with its items in 'DITL' 129, which 'ALRT'
// 130 uses too, a scrolling text box's 'TEXT' 140
// and a list box's 'ldes' 141, and a menu, 'MENU' 180 with its 'xmnu', in the
// menu bar 'MBAR' 181. The 'TEXT' is named "Words". For the Translation
// Manager, an 'open' 128 and a 'kind' 128 of an application 'Ld32'.
static int writeWindowResource(const char *program) {
    static const unsigned char window[] = {
        0, 50, 0, 40, 0, 250, 1, 84,   // bounds: 50, 40, 250, 340
        0, 0,                          // procID: documentProc
        0, 0, 1, 0,                    // invisible, with a close box
        0, 0, 0, 7,                    // refCon
        5, 'H', 'e', 'l', 'l', 'o',
    };
    static const unsigned char control[] = {
        0, 10, 0, 10, 0, 30, 0, 90,    // bounds: 10, 10, 30, 90
        0, 1,                          // value: on
        1, 0,                          // visible, the fill byte
        0, 1, 0, 0,                    // maximum 1, minimum 0
        0, 1,                          // checkBoxProc
        0, 0, 0, 9,                    // refCon
        5, 'C', 'h', 'e', 'c', 'k',
    };
    static const unsigned char dialog[] = {
        0, 50, 0, 60, 0, 190, 1, 104,  // bounds: 50, 60, 190, 360
        0, 1,                          // dBoxProc
        1, 0, 0, 0,                    // visible, no close box
        0, 0, 0, 0,                    // refCon
        0, 129,                        // its items, 'DITL' 129
        3, 'D', 'l', 'g',              // title
        0, 0,                          // no automatic position
    };
    static const unsigned char items[] = {
        0, 4,                                                  // five items
        0, 0, 0, 0, 0, 10, 0, 10, 0, 30, 0, 80, 4, 2, 'O', 'K', // a button
        0, 0, 0, 0, 0, 40, 0, 10, 0, 56, 0, 200, 8 | 128, 8,    // disabled static text
        'N', 'a', 'm', 'e', ':', ' ', '^', '0',
        0, 0, 0, 0, 0, 70, 0, 13, 0, 86, 0, 150, 16, 3, 'a', 'b', 'c', 0, // edit text
        0, 0, 0, 0, 0, 95, 0, 10, 0, 110, 0, 60, 0 | 128, 0,    // a user item
        0, 0, 0, 0, 0, 115, 0, 10, 0, 135, 0, 90, 7, 2, 0, 128, // 'CNTL' 128
    };
    static const unsigned char alert[] = {
        0, 40, 0, 40, 0, 180, 1, 84,   // bounds: 40, 40, 180, 340
        0, 129,                        // its items, 'DITL' 129
        0x44, 0x44,                    // every stage drawn, silent, OK the default
    };
    static const unsigned char lines[] = "1\r2\r3\r4\r5\r6\r7\r8\r9\r10\r11\r12\r13\r14\r15\r16\r17\r18\r19\r20";
    static const unsigned char listBox[] = {
        0, 0,                          // version 0
        0, 3, 0, 2,                    // three rows, two columns
        0, 20, 0, 40,                  // cells 20 high and 40 wide
        1, 0, 0, 0,                    // a vertical scroll bar only
        0, 77,                         // the definition registered as 77
        0, 0,                          // no room for a size box
    };
    static const unsigned char menu[] = {
        0, 200, 0, 0, 0, 0,            // menu ID 200, and room for its size
        0, 88, 0, 0,                   // the definition registered as 88
        0xFF, 0xFF, 0xFF, 0xFB,        // all enabled but the second item
        4, 'F', 'i', 'l', 'e',
        5, 'C', 'l', 'o', 's', 'e', 0, 'W', 0, 0,
        1, '-', 0, 0, 0, 0,
        9, 'C', 'l', 'o', 's', 'e', ' ', 'A', 'l', 'l', 0, 'W', 0, 1, // bold
        0,
    };
    static const unsigned char menuItems[] = {
        0, 1, 0, 3,                    // version 1, three items
        0, 0, 0, 0,                    // two of them skipped
        0, 1, 'c', 'l', 's', 'a', 2, 0, // the Option key
        0, 0, 0, 8,                    // kMenuItemAttrDynamic
        0, 0, 0, 0, 0, 0, 0, 7,        // encoding, refCon
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0,  // indent, submenu, font and glyph
    };
    static const unsigned char menuBar[] = { 0, 2, 0, 180, 3, 0xE7 }; // menus 180 and 999, which there isn't
    static const unsigned char opens[] = { 'L', 'd', '3', '2', 0, 0, 0, 2, 'L', 'd', 'D', 'c', 'T', 'E', 'X', 'T' };
    static const unsigned char kinds[] = {
        'L', 'd', '3', '2', 0, 0, 0, 0, 0, 2,         // region 0, two entries
        'a', 'p', 'n', 'm', 4, 'L', 'o', 'a', 'd', 0, // the application's name, and a byte to an even length
        'L', 'd', 'D', 'c', 3, 'd', 'o', 'c',
    };
    static const struct { const char *type; const unsigned char *bytes; unsigned long length; short id; } resources[] = {
        { "WIND", window, sizeof window, 128 },
        { "CNTL", control, sizeof control, 128 },
        { "DLOG", dialog, sizeof dialog, 129 },
        { "DITL", items, sizeof items, 129 },
        { "ALRT", alert, sizeof alert, 130 },
        { "TEXT", lines, sizeof lines - 1, 140 },
        { "ldes", listBox, sizeof listBox, 141 },
        { "MENU", menu, sizeof menu, 180 },
        { "xmnu", menuItems, sizeof menuItems, 180 },
        { "MBAR", menuBar, sizeof menuBar, 181 },
        { "open", opens, sizeof opens, 128 },
        { "kind", kinds, sizeof kinds, 128 },
    };
    enum { count = sizeof resources / sizeof resources[0] };
    unsigned char file[4096];
    memset(file, 0, sizeof file);
    unsigned long dataLength = 0, offsets[count];
    for (int index = 0; index < count; index++) {
        offsets[index] = dataLength;
        put32(file + 256 + dataLength, resources[index].length);
        memcpy(file + 260 + dataLength, resources[index].bytes, resources[index].length);
        dataLength += 4 + resources[index].length;
    }
    unsigned long mapOffset = 256 + dataLength, namesOffset = 28 + 2 + count * 8 + count * 12, mapLength = namesOffset + 6;
    unsigned char *map = file + mapOffset;
    put16(map + 24, 28);
    put16(map + 26, namesOffset);
    memcpy(map + namesOffset, "\5Words", 6);
    put16(map + 28, count - 1);
    for (int index = 0; index < count; index++) {
        // One resource of each type, its reference after the type list.
        unsigned char *type = map + 30 + index * 8, *reference = map + 30 + count * 8 + index * 12;
        memcpy(type, resources[index].type, 4);
        put16(type + 4, 0);
        put16(type + 6, 2 + count * 8 + index * 12);
        put16(reference, resources[index].id);
        put16(reference + 2, memcmp(resources[index].type, "TEXT", 4) == 0 ? 0 : 0xFFFF);
        put32(reference + 4, offsets[index]);
    }
    put32(file, 256); put32(file + 4, mapOffset); put32(file + 8, dataLength); put32(file + 12, mapLength);
    memcpy(map, file, 16);
    char path[1024];
    snprintf(path, sizeof path, "%s.rsrc", program);
    FILE *out = fopen(path, "wb");
    if (out == NULL) return 0;
    size_t written = fwrite(file, 1, mapOffset + mapLength, out);
    fclose(out);
    return written == mapOffset + mapLength;
}
#endif

#ifdef HITOOLBOX_SWIFT
// A program's own window definition: a frame of 4 pixels and a 16-pixel
// title bar around the content, worked out from the window's port.
static int definitionMessages[16];

// The parts a scroll bar's action procedure was called for.
static int actionCalls;
static ControlPartCode lastActionPart;

static void CountingAction(ControlRef control, ControlPartCode part) {
    (void)control;
    actionCalls++;
    lastActionPart = part;
}

// A user pane's procedures: it is drawn once per call and hit in its left
// half as part 1.
static int paneDraws;

// A dialog's user item: the item it was last called for, and how often.
static int userItemDraws;
static DialogItemIndex lastUserItem;

// A modal filter that takes the first event it sees, as item 4.
static int filterCalls;
static Boolean TakeFirstEvent(DialogRef dialog, EventRecord *event, DialogItemIndex *itemHit) {
    (void)dialog;
    (void)event;
    filterCalls++;
    *itemHit = 4;
    return true;
}

// Appearance procedures that count their calls.
// Keeps a promised 'PICT' flavor with four bytes, counting the calls.
static int dragMessages[16], dragMessageCount, dragReceives, dragSends;
static DragAttributes dragDropAttributes;
static OSErr dragReceiveResult;
static OSErr NoteDragMessage(DragTrackingMessage message, WindowRef window, void *refCon, DragRef drag) {
    if (dragMessageCount < 16) dragMessages[dragMessageCount++] = message;
    return 0;
}
static OSErr TakeDrop(WindowRef window, void *refCon, DragRef drag) {
    dragReceives++;
    GetDragAttributes(drag, &dragDropAttributes);
    SetDragDropAction(drag, kDragActionCopy);
    return dragReceiveResult;
}
static OSErr SendPromised(FlavorType type, void *refCon, DragItemRef item, DragRef drag) {
    dragSends++;
    return SetDragItemFlavorData(drag, item, type, "late", 4, 0);
}

static int promiseCalls;

// The application's loop: a handler that counts and may quit it, one that
// ends a window's modal loop, and a timer that ends a loop nothing else did.
// The standard window handler: what a click on a button and one beside
// it send.
static int standardHits, standardContentClicks, standardMouseDowns;
static UInt32 standardCommand, standardCommandAttributes;
static ControlRef standardCommandSource;
static MenuItemIndex standardCommandItem;
static OSStatus NoteStandard(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)data;
    switch (GetEventClass(event)) {
    case kEventClassControl:
        standardHits++;
        return eventNotHandledErr;
    case kEventClassWindow:
        standardContentClicks++;
        return 0;
    case kEventClassMouse:
        standardMouseDowns++;
        return eventNotHandledErr;
    case kEventClassCommand: {
        HICommand command;
        memset(&command, 0, sizeof command);
        if (GetEventParameter(event, kEventParamDirectObject, typeHICommand, NULL, sizeof command, NULL, &command) != 0) return eventNotHandledErr;
        standardCommand = command.commandID;
        standardCommandAttributes = command.attributes;
        memcpy(&standardCommandSource, &command.menu, sizeof standardCommandSource);
        standardCommandItem = command.menu.menuItemIndex;
        return 0;
    }
    }
    return eventNotHandledErr;
}
// An idle timer: what it was told, the loop ending once the period
// continues or stops.
static int idleMessages[8], idleCount;
static void NoteIdle(EventLoopTimerRef timer, EventLoopIdleTimerMessage state, void *data) {
    (void)timer; (void)data;
    if (idleCount < 8) idleMessages[idleCount++] = state;
    if (state != kEventLoopIdleTimerStarted) QuitEventLoop(GetMainEventLoop());
}
// Mouse tracking regions: the entries and exits a window was told of.
static int trackingEntered, trackingExited;
static MouseTrackingRef trackingSeen;
static OSStatus NoteTracking(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)data;
    if (GetEventKind(event) == kEventMouseEntered) trackingEntered++; else trackingExited++;
    GetEventParameter(event, kEventParamMouseTrackingRef, typeMouseTrackingRef, NULL, sizeof trackingSeen, NULL, &trackingSeen);
    return 0;
}
// The debugging calls: what one writes to a descriptor, read back
// through a pipe.
static WindowRef debugWindow;
static void DebugListWindows(void) { DebugPrintWindowList(); }
static void DebugListGroups(void) {
    DebugPrintAllWindowGroups();
    DebugPrintWindowGroup(GetWindowGroup(debugWindow));
}
static void DebugDescribe(void) {
    DebugPrintWindow(debugWindow);
    DebugPrintControlHierarchy(debugWindow);
    DebugPrintEventQueue(GetMainEventQueue());
    DebugPrintTracedEvents();
}
static void DebugDescribeNothing(void) {
    DebugPrintWindow(NULL);
    DebugPrintWindowGroup(NULL);
    DebugPrintControl(NULL);
    DebugPrintControlHierarchy(NULL);
    DebugPrintDialogInfo(NULL);
    DebugPrintEventQueue(NULL);
    DebugFlashWindowVisRgn(NULL);
    DebugFlashWindowUpdateRgn(NULL);
    DebugTraceEventByName(NULL, true);
}
static UInt32 debugKind;
static void DebugSendEvent(void) {
    EventRef event = NULL;
    CreateEvent(NULL, 0x64627567, debugKind, 0, 0, &event);
    SendEventToEventTarget(event, GetEventDispatcherTarget());
    ReleaseEvent(event);
}
static int Captured(int descriptor, void (*body)(void), char *text, int size) {
    int ends[2], kept, length;
    fflush(stdout);
    fflush(stderr);
    kept = dup(descriptor);
    if (kept < 0 || pipe(ends) != 0) return -1;
    dup2(ends[1], descriptor);
    close(ends[1]);
    body();
    fflush(stdout);
    fflush(stderr);
    dup2(kept, descriptor);
    close(kept);
    length = (int)read(ends[0], text, size - 1);
    close(ends[0]);
    text[length > 0 ? length : 0] = 0;
    return length;
}
static int filteredKeys;
static ControlKeyFilterResult FilterKey(ControlRef control, SInt16 *keyCode, SInt16 *charCode, EventModifiers *modifiers) {
    (void)control; (void)keyCode; (void)modifiers;
    filteredKeys++;
    if (*charCode == 'x') return kControlKeyFilterBlockKey;
    if (*charCode == 'y') *charCode = 'Y';
    return kControlKeyFilterPassKey;
}
static int clockChanges;

static OSStatus ClockChanged(EventHandlerCallRef next, EventRef event, void *data) {
    (void)next;
    ControlRef changed = NULL;
    GetEventParameter(event, kEventParamDirectObject, typeControlRef, NULL, sizeof changed, NULL, &changed);
    if (changed == *(ControlRef *)data) { clockChanges++; }
    return 0;
}

// A list definition's messages.
static int listStarts, listDraws, listCloses;

static short listFontSize;
static void CountingListDefinition(short message, Boolean selected, Rect *box, Cell cell, short offset, short length, ListHandle list) {
    (void)selected; (void)box; (void)cell; (void)offset; (void)length; (void)list;
    if (message == lInitMsg) listStarts++;
    if (message == lDrawMsg) {
        GrafPtr current = NULL;
        GetPort(&current);
        listDraws++;
        listFontSize = GetPortTextSize(current);
    }
    if (message == lCloseMsg) listCloses++;
}

static int loopEvents, loopTimedOut;
static WindowRef loopModalWindow;
static OSStatus CountAndQuit(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)event;
    loopEvents++;
    if (data != NULL) QuitApplicationEventLoop();
    return 0;
}
static OSStatus QuitModal(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)event;
    loopEvents += 10;
    return QuitAppModalLoopForWindow((WindowRef)data);
}
static void EndStuckLoop(EventLoopTimerRef timer, void *data) {
    (void)timer; (void)data;
    loopTimedOut = 1;
    QuitApplicationEventLoop();
    if (loopModalWindow != NULL) QuitAppModalLoopForWindow(loopModalWindow);
}
static OSStatus KeepPicture(ScrapRef scrap, ScrapFlavorType type, void *data) {
    promiseCalls++;
    return PutScrapFlavor(scrap, type, kScrapFlavorMaskNone, 4, data);
}

static int themeLabels, themeTitles, themeItems;
static void CountButtonLabel(const Rect *bounds, ThemeButtonKind kind, const ThemeButtonDrawInfo *info, URefCon data,
                             SInt16 depth, Boolean isColor) {
    (void)bounds; (void)kind; (void)info; (void)depth; (void)isColor;
    themeLabels += (int)(intptr_t)data;
}
static void CountTabTitle(const Rect *bounds, ThemeTabStyle style, ThemeTabDirection direction, SInt16 depth,
                          Boolean isColor, URefCon data) {
    (void)bounds; (void)style; (void)direction; (void)depth; (void)isColor;
    themeTitles += (int)(intptr_t)data;
}
static int themeWindowTitles;
static void CountWindowTitle(const Rect *bounds, SInt16 depth, Boolean isColor, URefCon data) {
    (void)bounds; (void)depth; (void)isColor;
    themeWindowTitles += (int)(intptr_t)data;
}
static void CountMenuItem(const Rect *bounds, SInt16 depth, Boolean isColor, SRefCon data) {
    (void)bounds; (void)depth; (void)isColor;
    themeItems += (int)(intptr_t)data;
}

static void DrawUserItem(DialogRef dialog, DialogItemIndex item) {
    (void)dialog;
    userItemDraws++;
    lastUserItem = item;
}

static void PaneDraw(ControlRef control, ControlPartCode part) {
    (void)control; (void)part;
    paneDraws++;
}

/// The notification request whose response was called.
static NMRecPtr notified;

static void NoteNotified(NMRecPtr request) { notified = request; }

/// How often a text view said its text was accepted.
static int textsAccepted;

static OSStatus NoteAcceptedText(EventHandlerCallRef call, EventRef event, void *data) {
    textsAccepted++;
    return 0;
}

/// A menu item's view, and the menu and item it was made for.
static MenuRef itemViewMenu;
static MenuItemIndex itemViewItem;
static int itemViewsGone;

static OSStatus ItemViewHandler(EventHandlerCallRef call, EventRef event, void *data) {
    (void)data;
    switch (GetEventKind(event)) {
    case kEventHIObjectConstruct:
        return 0;
    case kEventHIObjectInitialize:
        GetEventParameter(event, kEventParamMenuRef, typeMenuRef, NULL, sizeof itemViewMenu, NULL, &itemViewMenu);
        GetEventParameter(event, kEventParamMenuItemIndex, typeMenuItemIndex, NULL, sizeof itemViewItem, NULL, &itemViewItem);
        return CallNextEventHandler(call, event);
    case kEventHIObjectDestruct:
        itemViewsGone++;
        return 0;
    }
    return eventNotHandledErr;
}

/// A view of the program's own, and what its handlers were sent.
typedef struct {
    ControlRef view;
    char name;
    SInt32 setting;
} OwnView;

static char ownEvents[512];
static UInt32 ownFeatures;
static int ownContexts, ownShapes;
static Rect ownArea;
static Point ownPlace;

static void NoteOwn(const char *what, char name) {
    size_t length = strlen(ownEvents);
    snprintf(ownEvents + length, sizeof ownEvents - length, "%s%s:%c", length ? " " : "", what, name);
}

static OSStatus OwnViewHandler(EventHandlerCallRef call, EventRef event, void *data) {
    extern void PaintRect(const Rect *rect);
    OwnView *own = data;
    ControlPartCode part = 0;
    if (GetEventClass(event) == kEventClassHIObject) {
        switch (GetEventKind(event)) {
        case kEventHIObjectConstruct:
            own = calloc(1, sizeof *own);
            own->name = '*';
            GetEventParameter(event, kEventParamHIObjectInstance, typeHIObjectRef, NULL, sizeof own->view, NULL, &own->view);
            NoteOwn("construct", own->name);
            return SetEventParameter(event, kEventParamHIObjectInstance, typeVoidPtr, sizeof own, &own);
        case kEventHIObjectInitialize:
            NoteOwn("initialize", own->name);
            return CallNextEventHandler(call, event);
        case kEventHIObjectDestruct:
            NoteOwn("destruct", own->name);
            free(own);
            return 0;
        }
        return eventNotHandledErr;
    }
    switch (GetEventKind(event)) {
    case kEventControlInitialize:
        NoteOwn("init", own->name);
        if (CallNextEventHandler(call, event) != 0) return -1;
        GetEventParameter(event, kEventParamControlFeatures, 'magn', NULL, sizeof ownFeatures, NULL, &ownFeatures);
        UInt32 features = ownFeatures | kControlSupportsEmbedding;
        return SetEventParameter(event, kEventParamControlFeatures, 'magn', sizeof features, &features);
    case kEventControlDispose: NoteOwn("dispose", own->name); break;
    case kEventControlAddedSubControl: NoteOwn("added", own->name); break;
    case kEventControlRemovingSubControl: NoteOwn("removing", own->name); break;
    case kEventControlOwningWindowChanged: NoteOwn("window", own->name); break;
    case kEventControlBoundsChanged:
        NoteOwn("bounds", own->name);
        GetEventParameter(event, kEventParamCurrentBounds, 'qdrt', NULL, sizeof ownArea, NULL, &ownArea);
        break;
    case kEventControlValueFieldChanged: NoteOwn("value", own->name); break;
    case kEventControlVisibilityChanged: NoteOwn("visible", own->name); break;
    case kEventControlHitTest:
        GetEventParameter(event, kEventParamMouseLocation, 'QDpt', NULL, sizeof ownPlace, NULL, &ownPlace);
        part = ownPlace.h < 20 ? 7 : 0;
        return SetEventParameter(event, kEventParamControlPart, 'cprt', sizeof part, &part);
    case kEventControlTrack:
        NoteOwn("track", own->name);
        part = 7;
        return SetEventParameter(event, kEventParamControlPart, 'cprt', sizeof part, &part);
    case kEventControlSetFocusPart:
        GetEventParameter(event, kEventParamControlPart, 'cprt', NULL, sizeof part, NULL, &part);
        NoteOwn(part ? "focus" : "unfocus", own->name);
        return 0;
    case kEventControlSetData:
    case kEventControlGetData: {
        void *buffer = NULL;
        UInt32 size = 0;
        GetEventParameter(event, kEventParamControlDataBuffer, 'ptr ', NULL, sizeof buffer, NULL, &buffer);
        GetEventParameter(event, kEventParamControlDataBufferSize, 'magn', NULL, sizeof size, NULL, &size);
        if (size != sizeof own->setting || !buffer) return -30582;
        if (GetEventKind(event) == kEventControlSetData) own->setting = *(SInt32 *)buffer;
        else *(SInt32 *)buffer = own->setting;
        return 0;
    }
    case kEventControlDraw: {
        // The view's own top left corner, in the port's coordinates.
        Rect mark = { 0, 0, 10, 10 };
        if (own->name == 'b') NoteOwn("draw", own->name);
        PaintRect(&mark);
        // In a compositing window, a red square with the event's context, below and right of the corner.
        CGContextRef context = NULL;
        HIShapeRef shape = NULL;
        if (GetEventParameter(event, kEventParamCGContextRef, typeCGContextRef, NULL, sizeof context, NULL, &context) == 0 && context) {
            ownContexts++;
            CGContextSetRGBFillColor(context, 1, 0, 0, 1);
            CGContextFillRect(context, CGRectMake(20, 10, 10, 10));
        }
        GrafPtr given = NULL, current = NULL;
        GetPort(&current);
        if (GetEventParameter(event, kEventParamShape, typeHIShapeRef, NULL, sizeof shape, NULL, &shape) == 0 && shape
            && GetEventParameter(event, kEventParamGrafPort, typeGrafPtr, NULL, sizeof given, NULL, &given) == 0 && given == current) ownShapes++;
        return 0;
    }
    }
    return eventNotHandledErr;
}

/// A class of control registered the way before HIObject.
static int classInitialized, classDisposed, classCollections;

static OSStatus ClassedControlHandler(EventHandlerCallRef call, EventRef event, void *data) {
    Collection given = NULL;
    (void)call;
    if (data != &classInitialized) return eventNotHandledErr;
    switch (GetEventKind(event)) {
    case kEventControlInitialize:
        classInitialized++;
        if (GetEventParameter(event, kEventParamInitCollection, 'cltn', NULL, sizeof given, NULL, &given) == 0 && given) classCollections++;
        return 0;
    case kEventControlDispose:
        classDisposed++;
        return 0;
    }
    return eventNotHandledErr;
}

/// An object that archives a number and another object.
typedef struct {
    HIObjectRef self, partner;
    SInt32 number;
} Archived;

static int archivesEncoded, archivesRead, archivesCreated, archivesForEditor;

static OSStatus ArchivedHandler(EventHandlerCallRef call, EventRef event, void *data) {
    Archived *archived = data;
    HIArchiveRef archive = NULL;
    Boolean forEditor = false;
    OSStatus status = 0;
    switch (GetEventKind(event)) {
    case kEventHIObjectConstruct:
        archived = calloc(1, sizeof *archived);
        GetEventParameter(event, kEventParamHIObjectInstance, typeHIObjectRef, NULL, sizeof archived->self, NULL, &archived->self);
        SetEventParameter(event, kEventParamHIObjectInstance, typeVoidPtr, sizeof archived, &archived);
        return 0;
    case kEventHIObjectInitialize:
        status = CallNextEventHandler(call, event);
        if (status != 0) return status;
        HIObjectSetArchivingIgnored(archived->self, false);
        if (GetEventParameter(event, kEventParamHIArchive, 'cfty', NULL, sizeof archive, NULL, &archive) == 0) {
            archivesRead++;
            status = HIArchiveDecodeNumber(archive, CFSTR("Number"), kCFNumberSInt32Type, &archived->number);
            HIArchiveCopyDecodedCFType(archive, CFSTR("Partner"), (CFTypeRef *)&archived->partner);
        }
        return status;
    case kEventHIObjectEncode:
        status = CallNextEventHandler(call, event);
        if (status != 0) return status;
        archivesEncoded++;
        GetEventParameter(event, kEventParamHIArchive, 'cfty', NULL, sizeof archive, NULL, &archive);
        status = HIArchiveEncodeNumber(archive, CFSTR("Number"), kCFNumberSInt32Type, &archived->number);
        if (status == 0 && archived->partner) status = HIArchiveEncodeCFType(archive, CFSTR("Partner"), archived->partner);
        return status;
    case kEventHIObjectCreatedFromArchive:
        archivesCreated++;
        GetEventParameter(event, kEventParamDecodingForEditor, 'bool', NULL, sizeof forEditor, NULL, &forEditor);
        if (forEditor) archivesForEditor++;
        return 0;
    case kEventHIObjectDestruct:
        if (archived->partner) CFRelease(archived->partner);
        free(archived);
        return 0;
    }
    return eventNotHandledErr;
}

/// CarbonCore's calls for making the files of a text object's document.
extern OSStatus FSPathMakeRef(const UInt8 *path, void *ref, Boolean *isDirectory);
extern OSErr FSGetCatalogInfo(const void *ref, UInt32 which, void *info, void *name, FSSpec *spec, void *parent);
extern void FSpCreateResFile(const FSSpec *spec, OSType creator, OSType type, SInt16 script);
extern OSErr FSpGetFInfo(const FSSpec *spec, void *information);
extern OSErr FSpSetFInfo(const FSSpec *spec, const void *information);
// HIServices' shapes.
extern HIShapeRef HIShapeCreateWithRect(const HIRect *rect);
extern HIRect *HIShapeGetBounds(HIShapeRef shape, HIRect *bounds);
extern Boolean HIShapeIsEmpty(HIShapeRef shape);
extern OSErr SetFPos(short refNum, short mode, long offset);

/// Writes the controls of a window with a root control in a file, twice: the second description replaces the first.
static int testControlDump(void) {
    char folder[] = "/dev/shm/Load32.XXXXXX", path[64], text[512] = { 0 };
    if (mkdtemp(folder) == NULL) strcpy(folder, "/tmp");
    snprintf(path, sizeof path, "%s/Controls", folder);
    FILE *made = fopen(path, "wb");
    if (made) {
        for (int line = 0; line < 200; line++) fputs("An older, longer description\n", made);
        fclose(made);
    }
    UInt8 reference[80];
    FSSpec spec;
    memset(&spec, 0, sizeof spec);
    OSStatus located = FSPathMakeRef((const UInt8 *)path, reference, NULL);
    if (located == 0) located = FSGetCatalogInfo(reference, 0, NULL, NULL, &spec, NULL);
    WindowRef window = NULL;
    ControlRef root = NULL;
    Rect bounds = { 50, 50, 150, 250 };
    CreateNewWindow(kDocumentWindowClass, 0, &bounds, &window);
    OSErr noRoot = DumpControlHierarchy(window, &spec), noWindow = DumpControlHierarchy(NULL, &spec);
    CreateRootControl(window, &root);
    OSErr dumped = DumpControlHierarchy(window, &spec);
    DisposeWindow(window);
    FILE *written = fopen(path, "rb");
    size_t length = written ? fread(text, 1, sizeof text - 1, written) : 0;
    if (written) fclose(written);
    remove(path);
    if (located != 0 || noRoot != -30586 || noWindow != -5600 || dumped != 0 || length == 0 || length >= sizeof text - 1
        || strstr(text, "older") != NULL) {
        printf("DumpControlHierarchy: %d; %d, %d, %d; %lu bytes\n", (int)located, noRoot, noWindow, dumped, (unsigned long)length);
        return 1;
    }
    return 0;
}

static OSStatus keepInputText(EventHandlerCallRef next, EventRef event, void *count) {
    (void)next; (void)event;
    ++*(int *)count;
    return 0;
}

/// Sends text as an input method does: to a handler, then with none, when it comes as key events.
static int testTextInput(void) {
    EventRef input = NULL, other = NULL;
    const UniChar typed[2] = { 'h', 0x00E9 };
    CreateEvent(NULL, kEventClassTextInput, kEventTextInputUnicodeForKeyEvent, 0, kEventAttributeNone, &input);
    CreateEvent(NULL, kEventClassWindow, 1, 0, kEventAttributeNone, &other);
    SetEventParameter(input, kEventParamTextInputSendText, 'utxt', sizeof typed, typed);
    int handled = 0;
    EventHandlerRef handler = NULL;
    EventTypeSpec kind = { kEventClassTextInput, kEventTextInputUnicodeForKeyEvent };
    InstallEventHandler(GetApplicationEventTarget(), NewEventHandlerUPP(keepInputText), 1, &kind, &handled, &handler);
    EventRecord record;
    while (GetNextEvent(keyDownMask, &record)) { }
    OSStatus taken = SendTextInputEvent(input);
    Boolean early = EventAvail(keyDownMask, &record);
    RemoveEventHandler(handler);
    OSStatus keys = SendTextInputEvent(input), refused = SendTextInputEvent(other);
    Boolean first = GetNextEvent(keyDownMask, &record) && (record.message & 0xFF) == 'h';
    Boolean second = GetNextEvent(keyDownMask, &record) && (record.message & 0xFF) == 0x8E;
    ReleaseEvent(input);
    ReleaseEvent(other);
    if (taken != 0 || handled != 1 || early || keys != 0 || refused != -50 || !first || !second) {
        printf("SendTextInputEvent: %d, handled %d times, %d, %d; keys %d, %d, %d\n", (int)taken, handled, (int)keys, (int)refused,
               early, first, second);
        return 1;
    }
    return 0;
}

/// A dialog keeps what it is given for text services.
static int testTextServicesDialog(void) {
    Rect bounds = { 50, 50, 150, 250 };
    TSMTERec record, *pointer = &record;
    // A list of no items: one less than how many there are.
    Handle items = NewHandle(2);
    memset(*items, 0xFF, 2);
    DialogRef dialog = NewDialog(NULL, &bounds, (ConstStr255Param)"\004Text", false, 0, (WindowRef)-1L, false, (SRefCon)kTSMTESignature, items);
    Boolean marked = IsTSMTEDialog(dialog);
    Boolean empty = GetTSMTEDialogDocumentID(dialog) == NULL && GetTSMTEDialogTSMTERecHandle(dialog) == NULL;
    SetTSMTEDialogDocumentID(dialog, (TSMDocumentID)0x1234);
    SetTSMTEDialogTSMTERecHandle(dialog, &pointer);
    Boolean kept = GetTSMTEDialogDocumentID(dialog) == (TSMDocumentID)0x1234 && GetTSMTEDialogTSMTERecHandle(dialog) == &pointer;
    SetWRefCon(GetDialogWindow(dialog), 0);
    Boolean unmarked = !IsTSMTEDialog(dialog) && !IsTSMTEDialog(NULL);
    DisposeDialog(dialog);
    CFStringRef type = CreateTypeStringWithOSType('TEXT');
    char name[8] = { 0 };
    Boolean named = type != NULL && CFStringGetCString(type, name, sizeof name, kCFStringEncodingASCII) && strcmp(name, "TEXT") == 0;
    if (type) CFRelease(type);
    if (!marked || !empty || !kept || !unmarked || !named || GetFileTranslationPaths(NULL, 'TEXT', 0, NULL) != 0) {
        printf("IsTSMTEDialog: %d, %d, %d, %d; type %s\n", marked, empty, kept, unmarked, name);
        return 1;
    }
    return 0;
}

/// The Translation Manager with no translation extensions: an application opens a document of a type it lists, or
/// any document if it lists '****', and nothing is translated.
static int testTranslation(void) {
    char folder[] = "/dev/shm/Load32.XXXXXX", path[64];
    if (mkdtemp(folder) == NULL) strcpy(folder, "/tmp");
    snprintf(path, sizeof path, "%s/Note", folder);
    FILE *made = fopen(path, "wb");
    if (made) fclose(made);
    UInt8 reference[80];
    FSSpec spec, missing;
    memset(&spec, 0, sizeof spec);
    OSStatus located = FSPathMakeRef((const UInt8 *)path, reference, NULL);
    if (located == 0) located = FSGetCatalogInfo(reference, 0, NULL, NULL, &spec, NULL);
    // The document's type is the first field of its Finder information.
    OSType information[4] = { 0 };
    OSErr typed = FSpGetFInfo(&spec, information);
    information[0] = 'TEXT';
    if (typed == 0) typed = FSpSetFInfo(&spec, information);
    missing = spec;
    memcpy(missing.hidden + 6, "\004Gone", 5);   // the name, after the volume and the folder
    int failures = 0;
    if (made == NULL || located != 0 || typed != 0) {
        printf("CanDocBeOpened: the file can't be made: %d, %d\n", (int)located, typed);
        failures++;
    }
    FileType listed[] = { 'PICT', 'TEXT', 0, '****' }, wild[] = { 'PICT', '****', 0 }, other[] = { 'PICT', 0 };
    DocOpenMethod method = 9;
    FileTranslationSpec how;
    memset(&how, 0, sizeof how);
    OSErr native = CanDocBeOpened(&spec, 0, 'ttxt', listed, false, &method, &how);
    DocOpenMethod nativeMethod = method;
    OSErr wildcard = CanDocBeOpened(&spec, 0, 'ttxt', wild, true, &method, &how);
    DocOpenMethod wildMethod = method;
    OSErr cannot = CanDocBeOpened(&spec, 0, 'ttxt', other, false, &method, &how);
    DocOpenMethod cannotMethod = method;
    OSErr gone = CanDocBeOpened(&missing, 0, 'ttxt', listed, false, &method, &how);
    if (native != 0 || nativeMethod != domNative || wildcard != 0 || wildMethod != domWildcard || cannot != -3030
        || cannotMethod != domCannot || gone != -43 || CanDocBeOpened(NULL, 0, 'ttxt', listed, false, &method, &how) != -50
        || CanDocBeOpened(&spec, 0, 'ttxt', listed, false, NULL, &how) != -50) {
        printf("CanDocBeOpened: %d %d, %d %d, %d %d, %d\n", native, nativeMethod, wildcard, wildMethod, cannot, cannotMethod, gone);
        failures++;
    }
    FileType extended[4] = { 'keep', 'keep', 'keep', 'keep' };
    short extendedCount = 4;
    Str31 extension = "\004name";
    method = 9;
    OSErr extendedResult = ExtendFileTypeList(listed, 2, extended, &extendedCount);
    OSErr dialog = GetPathFromTranslationDialog(&spec, &spec, listed, &method, &how);
    OSErr translated = TranslateFile(&spec, &missing, &how);
    OSErr scrap = TranslateScrap(NULL, NULL, 'TEXT', NULL, kTranslationScrapProgressDialogID);
    OSErr named = GetTranslationExtensionName(&how, extension);
    struct stat found;
    char gonePath[64];
    snprintf(gonePath, sizeof gonePath, "%s/Gone", folder);
    if (extendedResult != 0 || extendedCount != 0 || extended[0] != 'keep' || ExtendFileTypeList(listed, 2, extended, NULL) != -50
        || dialog != -3030 || method != domCannot || translated != -3031 || TranslateFile(&spec, &missing, NULL) != -50
        || stat(gonePath, &found) == 0 || scrap != -3030 || named != -3031 || extension[0] != 0
        || GetTranslationExtensionName(NULL, extension) != -50) {
        printf("the Translation Manager: %d %d, %d %d, %d, %d, %d %d\n", extendedResult, extendedCount, dialog, method, translated, scrap,
               named, extension[0]);
        failures++;
    }
    // An application's 'open' and 'kind' resources, which this program's own file has for 'Ld32'.
    FileType ownTypes[64];
    memset(ownTypes, 0xFF, sizeof ownTypes);
    Str63 kind = "\004kind";
    OSErr nativeResult = GetFileTypesThatAppCanNativelyOpen(0, 'Ld32', ownTypes);
    OSErr listedKind = GetDocumentKindString(0, 'LdDc', 'Ld32', kind);
    if (nativeResult != 0 || ownTypes[0] != 'LdDc' || ownTypes[1] != 'TEXT' || ownTypes[2] != 0 || ownTypes[3] != 0xFFFFFFFF
        || listedKind != 0 || kind[0] != 3 || memcmp(kind + 1, "doc", 3) != 0
        || GetDocumentKindString(0, 'Othr', 'Ld32', kind) != 0 || kind[0] != 13 || memcmp(kind + 1, "Load document", 13) != 0
        || GetDocumentKindString(0, 'LdDc', 'None', kind) != -5012 || kind[0] != 0
        || GetFileTypesThatAppCanNativelyOpen(0, 'None', ownTypes) != -5012 || ownTypes[0] != 0 || ownTypes[1] != 'TEXT'
        || GetFileTypesThatAppCanNativelyOpen(0, 'Ld32', NULL) != -50 || GetDocumentKindString(0, 'LdDc', 'Ld32', NULL) != -50) {
        printf("GetFileTypesThatAppCanNativelyOpen, GetDocumentKindString: %d, %d %d\n", nativeResult, listedKind, kind[0]);
        failures++;
    }
    // With no list, CanDocBeOpened goes by the application's own: the file is a 'TEXT'.
    method = 9;
    OSErr ownList = CanDocBeOpened(&spec, 0, 'Ld32', NULL, false, &method, &how);
    if (ownList != 0 || method != domNative || CanDocBeOpened(&spec, 0, 'None', NULL, false, &method, &how) != -5012 || method != domCannot) {
        printf("CanDocBeOpened with the application's own types: %d, %d\n", ownList, method);
        failures++;
    }
    // The calls for translation extensions aren't supported, and nobody cancels.
    Boolean cancelled = true;
    if (SetTranslationAdvertisement(1, NULL) != -4 || UpdateTranslationProgress(1, 50, &cancelled) != -4 || cancelled
        || UpdateTranslationProgress(1, 50, NULL) != -4) {
        printf("the translation extensions' calls are supported\n");
        failures++;
    }
    unlink(path);
    rmdir(folder);
    return failures;
}

/// Saves a text object's document as plain text with its styles, and reads it back in place, in a new object and in part.
static int testTextFiles(WindowRef window) {
    char folder[] = "/dev/shm/Load32.XXXXXX", path[64];
    if (mkdtemp(folder) == NULL) strcpy(folder, "/tmp");
    snprintf(path, sizeof path, "%s/Letter", folder);
    FILE *made = fopen(path, "wb");
    if (made) fclose(made);
    UInt8 reference[80];
    FSSpec spec;
    memset(&spec, 0, sizeof spec);
    short data = -1, resources = -1;
    OSStatus located = FSPathMakeRef((const UInt8 *)path, reference, NULL);
    if (located == 0) located = FSGetCatalogInfo(reference, 0, NULL, NULL, &spec, NULL);
    FSpCreateResFile(&spec, 'ttxt', 'TEXT', 0);
    OSErr opened = FSpOpenDF(&spec, 3, &data);
    resources = FSpOpenResFile(&spec, 3);
    if (made == NULL || located != 0 || opened != 0 || resources == -1) {
        printf("TXNSave: the file can't be made: %d, %d, %d\n", (int)located, opened, resources);
        return 1;
    }

    // Saved after two bytes of the program's own, with its second word bold.
    short before = CurResFile();
    TXNObject text = NULL, again = NULL, refused = NULL;
    TXNCreateObject(NULL, 0, &text);
    TXNAttachObjectToWindowRef(text, window);
    TXNSetData(text, kTXNTextData, "plain bold", 10, kTXNStartOffset, kTXNEndOffset);
    TXNTypeAttributes face = { kTXNQDFontStyleAttribute, kTXNQDFontStyleAttributeSize, { 0 } };
    face.data.dataValue = 1; // bold
    TXNSetTypeAttributes(text, 1, &face, 6, 10);
    ItemCount changes = TXNGetChangeCount(text);
    long two = 2, end = 0;
    FSWrite(data, &two, "##");
    OSStatus native = TXNSave(text, 'txtn', 0, kTXNSystemDefaultEncoding, &spec, data, -1);
    OSStatus saved = TXNSave(text, kTXNTextFile, kTXNMultipleStylesPerTextDocumentResType, kTXNSystemDefaultEncoding, NULL, data, resources);
    GetEOF(data, &end);
    if (native != -22015 || saved != 0 || end != 12 || changes == 0 || TXNGetChangeCount(text) != 0 || CurResFile() != before) {
        printf("TXNSave: %d, %d; %ld bytes; %lu then %lu changes\n", (int)native, (int)saved, end, (unsigned long)changes,
               (unsigned long)TXNGetChangeCount(text));
        return 1;
    }

    // Part of the file, from its mark on; then all that is left.
    SetFPos(data, 1, 2);
    OSStatus part = TXNSetDataFromFile(text, data, kTXNTextFile, 5, kTXNStartOffset, kTXNEndOffset);
    ByteCount partSize = TXNDataSize(text);
    OSStatus rest = TXNSetDataFromFile(text, data, kTXNTextFile, kTXNEndOffset, kTXNEndOffset, kTXNEndOffset);
    ByteCount restSize = TXNDataSize(text);
    OSStatus unknown = TXNSetDataFromFile(text, data, 'txtn', kTXNEndOffset, kTXNStartOffset, kTXNEndOffset);
    if (part != 0 || partSize != 10 || rest != 0 || restSize != 20 || unknown != -22015) {
        printf("TXNSetDataFromFile: %d, %lu bytes; %d, %lu bytes; %d\n", (int)part, (unsigned long)partSize, (int)rest,
               (unsigned long)restSize, (int)unknown);
        return 1;
    }

    // The engine's version is a NumVersion's four bytes, and both default features are reported.
    TXNFeatureBits features = 0;
    TXNVersionValue version = TXNVersionInformation(&features);
    if (version != 0x01308000 || features != (kTXNWillDefaultToATSUIMask | kTXNWillDefaultToCarbonEventMask)
        || TXNVersionInformation(NULL) != version) {
        printf("TXNVersionInformation: %08lX, features %lX\n", (unsigned long)version, (unsigned long)features);
        return 1;
    }

    // The file's text and styles in a new object; its resources stay open. Then its own text again, once changed.
    TXNFrameID frameID = 0;
    OSStatus read = TXNNewObject(&spec, window, NULL, 0, kTXNTextEditStyleFrameType, kTXNTextFile, kTXNSystemDefaultEncoding, &again, &frameID, NULL);
    Boolean stillOpen = FSpResourceFileAlreadyOpen(&spec, NULL, NULL);
    ItemCount readRuns = 0, revertedRuns = 0;
    TXNCountRunsInRange(again, kTXNStartOffset, kTXNEndOffset, &readRuns);
    ItemCount readChanges = again ? TXNGetChangeCount(again) : 9;
    TXNSetData(again, kTXNTextData, "new", 3, kTXNStartOffset, kTXNEndOffset);
    OSStatus reverted = TXNRevert(again);
    TXNCountRunsInRange(again, kTXNStartOffset, kTXNEndOffset, &revertedRuns);
    ByteCount revertedSize = TXNDataSize(again);
    if (read != 0 || !stillOpen || readRuns != 2 || readChanges != 0 || reverted != 0 || revertedRuns != 2 || revertedSize != 24) {
        printf("TXNNewObject: %d, open %d, %lu runs, %lu changes; reverted %d, %lu runs, %lu bytes\n", (int)read, stillOpen,
               (unsigned long)readRuns, (unsigned long)readChanges, (int)reverted, (unsigned long)revertedRuns, (unsigned long)revertedSize);
        return 1;
    }
    CloseResFile(resources);
    FSClose(data);
    remove(path);
    OSStatus gone = TXNNewObject(&spec, window, NULL, 0, kTXNTextEditStyleFrameType, kTXNTextFile, kTXNSystemDefaultEncoding, &refused, &frameID, NULL);
    TXNDeleteObject(text);
    TXNDeleteObject(again);
    if (gone != -43 || refused != NULL) {
        printf("TXNNewObject: %d for a file that isn't there\n", (int)gone);
        return 1;
    }
    return 0;
}

/// Writes a bundle with a nib in it, with a menu bar and a window, and opens it.
/// It goes in memory where it can: qemu gives a 32-bit program the disk's own
/// 64-bit directory offsets, with which readdir fails (EOVERFLOW), so Core
/// Foundation would find nothing in a folder on the disk.
static CFBundleRef makeNibBundle(const char *program) {
    static char inMemory[] = "/dev/shm/Load32.XXXXXX";
    if (mkdtemp(inMemory)) program = inMemory;
    static const char nib[] =
        "<?xml version=\"1.0\"?><object class=\"NSIBObjectData\"><array name=\"allObjects\">"
        "<object class=\"IBCarbonMenu\" id=\"1\"><string name=\"title\">main</string><array name=\"items\">"
        "<object class=\"IBCarbonMenuItem\" id=\"2\"><string name=\"title\">File</string>"
        "<object name=\"submenu\" class=\"IBCarbonMenu\" id=\"3\"><string name=\"title\">File</string><int name=\"menuID\">211</int>"
        "<array name=\"items\"><object class=\"IBCarbonMenuItem\" id=\"4\"><string name=\"title\">Open &amp; Go</string>"
        "<string name=\"keyEquivalent\">o</string><int name=\"keyEquivalentModifier\">2</int><ostype name=\"command\">open</ostype></object>"
        "<object class=\"IBCarbonMenuItem\" id=\"5\"><boolean name=\"isSeparator\">TRUE</boolean></object></array></object></object>"
        "<object class=\"IBCarbonMenuItem\" id=\"6\"><string name=\"title\">Application</string>"
        "<object name=\"submenu\" class=\"IBCarbonMenu\" id=\"7\"><string name=\"title\">Application</string><int name=\"menuID\">212</int>"
        "<string name=\"name\">_NSAppleMenu</string>"
        "<array name=\"items\"><object class=\"IBCarbonMenuItem\" id=\"8\"><string name=\"title\">About</string></object></array></object></object>"
        "</array></object>"
        "<object class=\"IBCarbonWindow\" id=\"10\"><string name=\"title\">Prefs</string><string name=\"windowRect\">60 70 260 370 </string>"
        "<object name=\"rootControl\" class=\"IBCarbonRootControl\" id=\"11\"><array name=\"subviews\">"
        "<object class=\"IBCarbonButton\" id=\"12\"><string name=\"bounds\">160 200 180 270 </string><string name=\"title\">OK</string>"
        "<int name=\"buttonType\">1</int><ostype name=\"command\">ok  </ostype><ostype name=\"controlSignature\">nibs</ostype><int name=\"controlID\">1</int></object>"
        "<object class=\"IBCarbonGroupBox\" id=\"13\"><string name=\"bounds\">10 10 150 290 </string><array name=\"subviews\">"
        "<object class=\"IBCarbonCheckBox\" id=\"14\"><string name=\"bounds\">30 20 48 120 </string><string name=\"title\">On</string>"
        "<int name=\"initialValue\">1</int><ostype name=\"controlSignature\">nibs</ostype><int name=\"controlID\">2</int></object>"
        "<object class=\"IBCarbonPopupButton\" id=\"15\"><string name=\"bounds\">60 20 80 160 </string><int name=\"selectedItem\">2</int>"
        "<object name=\"menu\" class=\"IBCarbonMenu\" id=\"16\"><array name=\"items\"><object class=\"IBCarbonMenuItem\" id=\"17\"><string name=\"title\">Red</string></object>"
        "<object class=\"IBCarbonMenuItem\" id=\"18\"><string name=\"title\">Blue</string></object></array></object>"
        "<ostype name=\"controlSignature\">nibs</ostype><int name=\"controlID\">3</int></object>"
        "<object class=\"IBCarbonRadioGroup\" id=\"19\"><string name=\"bounds\">90 20 130 120 </string><array name=\"radioTitles\">"
        "<array><string>A</string></array><array><string>B</string></array></array><int name=\"selectedItem\">2</int>"
        "<ostype name=\"controlSignature\">nibs</ostype><int name=\"controlID\">4</int></object>"
        "</array></object></array></object></object></array>"
        "<dictionary name=\"nameTable\"><string>MainMenu</string><reference idRef=\"1\"/><string>Prefs</string><reference idRef=\"10\"/></dictionary></object>";
    static const char *const folders[] = { ".bundle", ".bundle/Contents", ".bundle/Contents/Resources", ".bundle/Contents/Resources/main.nib" };
    char path[1024];
    for (int index = 0; index < 4; index++) {
        snprintf(path, sizeof path, "%s%s", program, folders[index]);
        mkdir(path, 0755);
    }
    snprintf(path, sizeof path, "%s.bundle/Contents/Resources/main.nib/objects.xib", program);
    FILE *out = fopen(path, "wb");
    if (out == NULL) return NULL;
    fwrite(nib, 1, sizeof nib - 1, out);
    fclose(out);
    snprintf(path, sizeof path, "%s.bundle", program);
    CFURLRef url = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *)path, strlen(path), true);
    CFBundleRef bundle = CFBundleCreate(NULL, url);
    CFRelease(url);
    return bundle;
}

/// The commands a sheet's target was sent, and how many.
static UInt32 sheetCommand;
static int sheetCommands;

static OSStatus SheetClosed(EventHandlerCallRef call, EventRef event, void *context) {
    HICommand command;
    memset(&command, 0, sizeof command);
    GetEventParameter(event, kEventParamDirectObject, typeHICommand, NULL, sizeof command, NULL, &command);
    sheetCommand = command.commandID;
    sheetCommands++;
    return 0;
}

static int paneIdles, paneActivations, paneFocusCalls;
static ControlFocusPart paneFocusAsked;
static SInt16 paneCharacter;
static ControlPartCode paneFocused;
// The IDs of the views drawn since it was last emptied.
static char viewsDrawn[64];
static void ViewDraw(ControlRef control, ControlPartCode part) {
    ControlID drawn = { 0, 0 };
    size_t count = strlen(viewsDrawn);
    (void)part;
    GetControlID(control, &drawn);
    if (count + 1 < sizeof viewsDrawn) viewsDrawn[count] = (char)drawn.id;
}
static ControlPartCode ViewHit(ControlRef control, Point where) { (void)control; (void)where; return 1; }
// The control events views were sent: each one's kind, and a letter for the view.
static char viewEvents[128];
static HIPoint viewMouse;
static HIViewTrackingAreaRef viewArea;
static bool interceptsClicks;
static OSStatus NoteView(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call;
    UInt32 kind = GetEventKind(event);
    size_t count = strlen(viewEvents);
    if (kind == kEventControlInterceptSubviewClick) return interceptsClicks ? 0 : eventNotHandledErr;
    snprintf(viewEvents + count, sizeof viewEvents - count, "%u%c ", (unsigned)kind, (char)(intptr_t)data);
    if (kind == kEventControlTrackingAreaEntered) {
        GetEventParameter(event, kEventParamMouseLocation, typeHIPoint, NULL, sizeof viewMouse, NULL, &viewMouse);
        GetEventParameter(event, kEventParamHIViewTrackingArea, typeHIViewTrackingAreaRef, NULL, sizeof viewArea, NULL, &viewArea);
    }
    return eventNotHandledErr;
}
// A view that says how large it can be and is best.
static OSStatus AnswerSizes(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)data;
    HISize smallest = { 11, 12 }, largest = { 301, 302 };
    HIRect best = { { 3, 4 }, { 55, 22 } };
    SInt16 line = -6;
    if (GetEventKind(event) == kEventControlGetSizeConstraints) {
        SetEventParameter(event, kEventParamMinimumSize, typeHISize, sizeof smallest, &smallest);
        SetEventParameter(event, kEventParamMaximumSize, typeHISize, sizeof largest, &largest);
    } else {
        SetEventParameter(event, kEventParamControlOptimalBounds, typeHIRect, sizeof best, &best);
        SetEventParameter(event, kEventParamControlOptimalBaselineOffset, 'shor' /* typeSInt16 */, sizeof line, &line);
    }
    return 0;
}
// A combo box: the item chosen from its list, as its handlers are told.
static CFIndex comboChoice = -1;
static ControlRef comboChooser;
static Boolean comboListWasHidden;
static OSStatus NoteComboChoice(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)data;
    GetEventParameter(event, kEventParamComboBoxListSelectedItemIndex, typeCFIndex, NULL, sizeof comboChoice, NULL, &comboChoice);
    GetEventParameter(event, kEventParamDirectObject, typeControlRef, NULL, sizeof comboChooser, NULL, &comboChooser);
    comboListWasHidden = !HIComboBoxIsListVisible(comboChooser);
    return 0;
}
// A search field: what its handlers and the application's are told.
static int searchesClicked, searchesCancelled, searchesAccepted;
static ControlRef searchTold;
static UInt32 searchCommand;
static OSStatus NoteSearch(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)data;
    GetEventParameter(event, kEventParamDirectObject, typeControlRef, NULL, sizeof searchTold, NULL, &searchTold);
    if (GetEventClass(event) == kEventClassTextField) {
        searchesAccepted++;
        return 0;
    }
    if (GetEventKind(event) == kEventSearchFieldCancelClicked) searchesCancelled++; else searchesClicked++;
    // The field shows its menu for a click on the search icon.
    return eventNotHandledErr;
}
static OSStatus NoteSearchCommand(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)data;
    HICommand command;
    GetEventParameter(event, kEventParamDirectObject, typeHICommand, NULL, sizeof command, NULL, &command);
    searchCommand = command.commandID;
    return 0;
}
// A view in a scroll view: how big all of it is and where it is.
static HISize scrolledSize = { 300, 1000 };
static HIPoint scrolledPlace;
static OSStatus ScrolledEvent(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)data;
    if (GetEventKind(event) == kEventScrollableScrollTo) {
        return GetEventParameter(event, kEventParamOrigin, typeHIPoint, NULL, sizeof scrolledPlace, NULL, &scrolledPlace);
    }
    ControlRef view = NULL;
    HIRect bounds;
    const HISize line = { 10, 20 };
    GetEventParameter(event, kEventParamDirectObject, typeControlRef, NULL, sizeof view, NULL, &view);
    HIViewGetBounds(view, &bounds);
    SetEventParameter(event, kEventParamImageSize, typeHISize, sizeof scrolledSize, &scrolledSize);
    SetEventParameter(event, kEventParamViewSize, typeHISize, sizeof bounds.size, &bounds.size);
    SetEventParameter(event, kEventParamLineSize, typeHISize, sizeof line, &line);
    SetEventParameter(event, kEventParamOrigin, typeHIPoint, sizeof scrolledPlace, &scrolledPlace);
    return 0;
}
static void ScrolledDraw(ControlRef control, SInt16 part) {
    extern void PaintRect(const Rect *r);
    (void)control; (void)part;
    Rect everything = { -500, -500, 1000, 1000 };
    PaintRect(&everything);
}
// A toolbar that is its own delegate, and a program's own kind of item.
static int toolbarDefaults, toolbarAdded, toolbarRemoved, toolbarLaidOut, toolbarModes, toolbarSizes, toolbarMulti;
static long toolbarAddedAt = -1;
static OSStatus ToolbarHandler(EventHandlerCallRef call, EventRef event, void *data) {
    (void)call; (void)data;
    switch (GetEventKind(event)) {
    case kEventToolbarGetDefaultIdentifiers: {
        CFMutableArrayRef names = NULL;
        if (GetEventParameter(event, kEventParamMutableArray, 'cfma', NULL, sizeof names, NULL, &names) != 0) return -1;
        CFArrayAppendValue(names, CFSTR("com.example.one"));
        CFArrayAppendValue(names, kHIToolbarSeparatorIdentifier);
        CFArrayAppendValue(names, CFSTR("com.example.unknown"));
        CFArrayAppendValue(names, kHIToolbarPrintItemIdentifier);
        toolbarDefaults++;
        return 0;
    }
    case kEventToolbarCreateItemWithIdentifier: {
        CFStringRef name = NULL;
        HIToolbarItemRef made = NULL;
        GetEventParameter(event, kEventParamToolbarItemIdentifier, 'cfst', NULL, sizeof name, NULL, &name);
        if (name == NULL || CFStringCompare(name, CFSTR("com.example.one"), 0) != 0) return eventNotHandledErr;
        if (HIToolbarItemCreate(name, kHIToolbarItemNoAttributes, &made) != 0) return -1;
        HIToolbarItemSetLabel(made, CFSTR("One"));
        SetEventParameter(event, kEventParamToolbarItem, typeHIToolbarItemRef, sizeof made, &made);
        return 0;
    }
    case kEventToolbarItemAdded: {
        CFIndex index = -1;
        GetEventParameter(event, kEventParamIndex, typeCFIndex, NULL, sizeof index, NULL, &index);
        toolbarAddedAt = (long)index;
        toolbarAdded++;
        break;
    }
    case kEventToolbarItemRemoved: toolbarRemoved++; break;
    case kEventToolbarLayoutChanged: toolbarLaidOut++; break;
    case kEventToolbarDisplayModeChanged: toolbarModes++; break;
    case kEventToolbarDisplaySizeChanged: toolbarSizes++; break;
    case kEventToolbarBeginMultiChange: case kEventToolbarEndMultiChange: toolbarMulti++; break;
    }
    return eventNotHandledErr;
}
static int itemDestroyed, itemChanges[13];
static OSStatus OwnItemHandler(EventHandlerCallRef call, EventRef event, void *data) {
    if (GetEventClass(event) == kEventClassToolbarItem) {
        if (GetEventKind(event) < 13) itemChanges[GetEventKind(event)]++;
        return eventNotHandledErr;
    }
    if (GetEventKind(event) == kEventHIObjectInitialize) {
        OSStatus status = CallNextEventHandler(call, event);
        return status != 0 ? status : HIToolbarItemSetLabel((HIToolbarItemRef)data, CFSTR("Own"));
    }
    if (GetEventKind(event) == kEventHIObjectDestruct) itemDestroyed++;
    if (GetEventKind(event) == kEventHIObjectConstruct) {
        HIObjectRef object = NULL;
        GetEventParameter(event, kEventParamHIObjectInstance, typeHIObjectRef, NULL, sizeof object, NULL, &object);
        void *kept = object;
        return SetEventParameter(event, kEventParamHIObjectInstance, typeVoidPtr, sizeof kept, &kept);
    }
    return 0;
}
static OSStatus SendWindowCommand(WindowRef window, UInt32 command) {
    HICommand record = { 0 };
    EventRef event = NULL;
    record.commandID = command;
    CreateEvent(NULL, kEventClassCommand, kEventCommandProcess, 0, 0, &event);
    SetEventParameter(event, kEventParamDirectObject, typeHICommand, sizeof record, &record);
    OSStatus status = SendEventToEventTarget(event, GetWindowEventTarget(window));
    ReleaseEvent(event);
    return status;
}
// A data browser's program: items under 10 are containers, 2 holds 21 and 22,
// and column 'name' shows each item's number.
static int browserAdded, browserRemoved, browserSelected, browserOpened, browserEdited;
static char browserEdit[32];
static OSStatus BrowserData(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemDataRef data, Boolean change) {
    char name[32];
    CFStringRef text = NULL;
    DataBrowserPropertyID asked = 0;
    (void)browser;
    switch (property) {
    case kDataBrowserItemIsContainerProperty: return SetDataBrowserItemDataBooleanValue(data, item < 10);
    case kDataBrowserItemIsEditableProperty:
        GetDataBrowserItemDataProperty(data, &asked);
        return SetDataBrowserItemDataBooleanValue(data, asked == 'name');
    case kDataBrowserItemParentContainerProperty: return SetDataBrowserItemDataItemID(data, item / 10);
    case 'name':
        if (change) {
            GetDataBrowserItemDataText(data, &text);
            if (text) {
                CFStringGetCString(text, browserEdit, sizeof browserEdit, kCFStringEncodingUTF8);
                CFRelease(text);
            }
            return 0;
        }
        sprintf(name, "Item %d", (int)item);
        text = CFStringCreateWithCString(NULL, name, kCFStringEncodingUTF8);
        SetDataBrowserItemDataText(data, text);
        CFRelease(text);
        return 0;
    }
    return errDataBrowserPropertyNotSupported;
}
static Boolean BrowserCompare(ControlRef browser, DataBrowserItemID one, DataBrowserItemID other, DataBrowserPropertyID property) {
    (void)browser; (void)property;
    return one < other;
}
static void BrowserNotice(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification notice, DataBrowserItemDataRef data) {
    static const DataBrowserItemID inside[] = { 21, 22 };
    (void)data;
    switch (notice) {
    case kDataBrowserItemAdded: browserAdded++; break;
    case kDataBrowserItemRemoved: browserRemoved++; break;
    case kDataBrowserItemSelected: browserSelected++; break;
    case kDataBrowserEditStopped: browserEdited++; break;
    case kDataBrowserContainerOpened:
        browserOpened++;
        if (item == 2) AddDataBrowserItems(browser, item, 2, inside, kDataBrowserItemNoProperty);
        break;
    }
}
static void BrowserSum(DataBrowserItemID item, DataBrowserItemState state, void *sum) { (void)state; *(unsigned long *)sum += item; }
// A custom column of a data browser, and what its procedures were told.
static int customDraws, customHits, customTracks;
static short customWidth;
static DataBrowserTrackingResult customAnswer = kDataBrowserStopTracking;
static void CustomDraw(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemState state,
                       const Rect *place, SInt16 depth, Boolean isColor) {
    extern void PaintRect(const Rect *r);
    (void)browser; (void)item; (void)property; (void)state; (void)depth; (void)isColor;
    customDraws++;
    customWidth = place->right - place->left;
    PaintRect(place);
}
static Boolean CustomHit(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, const Rect *place, const Rect *mouse) {
    (void)browser; (void)item; (void)property;
    if (mouse->top == mouse->bottom && mouse->left >= place->left && mouse->left < place->right) customHits++;
    return true;
}
static DataBrowserTrackingResult CustomTrack(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, const Rect *place,
                                             Point start, EventModifiers modifiers) {
    (void)browser; (void)property; (void)place; (void)start; (void)modifiers;
    customTracks += (int)item;
    return customAnswer;
}
static void PaneIdle(ControlRef control) { (void)control; paneIdles++; }
static void PaneActivate(ControlRef control, Boolean activating) {
    // The control hasn't changed yet.
    if (IsControlActive(control) != activating) paneActivations += activating ? 10 : 1;
}
static ControlPartCode PaneFocus(ControlRef control, ControlFocusPart action) {
    (void)control;
    paneFocusCalls++;
    paneFocusAsked = action;
    // Two parts, 1 and 2.
    if (action == kControlFocusNextPart) paneFocused = paneFocused == 2 ? 0 : paneFocused + 1;
    else if (action == kControlFocusPrevPart) paneFocused = paneFocused == 0 ? 2 : paneFocused - 1;
    else paneFocused = action <= 2 ? action : 0;
    return paneFocused;
}
static ControlPartCode PaneKeyDown(ControlRef control, SInt16 keyCode, SInt16 charCode, SInt16 modifiers) {
    (void)control; (void)keyCode; (void)modifiers;
    paneCharacter = charCode;
    return paneFocused;
}
static ControlPartCode PaneTrack(ControlRef control, Point start, ControlActionUPP action) {
    (void)control;
    return start.h == 30 && action == (ControlActionUPP)-1 ? 2 : 1;
}

static ControlPartCode PaneHitTest(ControlRef control, Point where) {
    Rect bounds;
    GetControlBounds(control, &bounds);
    return where.h < (bounds.left + bounds.right) / 2 ? 1 : 0;
}

// A program's own control definitions: one that knows every message, and
// one that knows the classic ones, whose indicator is 10 pixels wide.
static int knobTold[64];
static SInt16 knobVariation;
static SInt32 knobStored, knobActivated;
static ControlRef knobSub;
static Rect knobPart = { 5, 5, 15, 15 };
static SInt32 KnobDefinition(SInt16 varCode, ControlRef control, ControlDefProcMessage message, SInt32 param) {
    if (message >= 0 && message < 64) knobTold[message]++;
    knobVariation = varCode;
    switch (message) {
    case initCntl: {
        SInt32 size = sizeof knobStored;
        if (GetTaggedCollectionItem((Collection)param, 'mine', 1, &size, &knobStored) != 0) knobStored = -1;
        return knobStored == 99 ? 1234 : 0;
    }
    case testCntl: return 77;
    case kControlMsgTestNewMsgSupport: return kControlSupportsNewMessages;
    case kControlMsgGetFeatures:
        return kControlSupportsEmbedding | kControlSupportsFocus | kControlWantsIdle | kControlWantsActivate | kControlHandlesTracking
            | kControlSupportsDataAccess | kControlHasSpecialBackground | kControlSupportsCalcBestRect | kControlSupportsDragAndDrop
            | kControlSupportsGetRegion | kControlSupportsSetCursor | kControlSupportsContextualMenus | kControlSupportsClickActivation;
    case kControlMsgHandleTracking: return ((ControlTrackingPtr)param)->startPt.h + ((ControlTrackingPtr)param)->modifiers;
    case kControlMsgFocus: return param == kControlFocusNoPart ? 0 : 3;
    case kControlMsgKeyDown: return ((ControlKeyDownPtr)param)->charCode == 'k' ? 3 : 0;
    case kControlMsgSetData:
    case kControlMsgGetData: {
        ControlDataAccessPtr access = (ControlDataAccessPtr)param;
        if (access->tag != 'stor' || access->part != 3) return -30581;
        if (message == kControlMsgSetData) memcpy(&knobStored, access->dataPtr, sizeof knobStored);
        else if (access->dataPtr) memcpy(access->dataPtr, &knobStored, sizeof knobStored);
        access->size = sizeof knobStored;
        return 0;
    }
    case kControlMsgActivate: knobActivated = param; return 0;
    case kControlMsgSetUpBackground: {
        RGBColor blue = { 0, 0, 0xFFFF };
        RGBBackColor(&blue);
        return 0;
    }
    case kControlMsgCalcBestRect:
        ((ControlCalcSizePtr)param)->height = 31;
        ((ControlCalcSizePtr)param)->width = 32;
        ((ControlCalcSizePtr)param)->baseLine = -4;
        return 0;
    case kControlMsgGetRegion:
        RectRgn(((ControlGetRegionPtr)param)->region, &knobPart);
        return 0;
    case kControlMsgSubControlAdded: knobSub = (ControlRef)param; return 0;
    case kControlMsgSubControlRemoved: if (knobSub == (ControlRef)param) knobSub = NULL; return 0;
    case kControlMsgSetCursor: ((ControlSetCursorPtr)param)->cursorWasSet = true; return 0;
    case kControlMsgContextualMenuClick: ((ControlContextualMenuClickPtr)param)->menuDisplayed = true; return 0;
    case kControlMsgGetClickActivation: ((ControlClickActivationPtr)param)->result = kActivateAndHandleClick; return 0;
    case kControlMsgDragEnter: return true;
    case kControlMsgDragReceive: return 55;
    default: return 0;
    }
}
static int classicTold[64];
static SInt32 classicMoved;
static SInt32 ClassicDefinition(SInt16 varCode, ControlRef control, ControlDefProcMessage message, SInt32 param) {
    (void)varCode;
    if (message >= 0 && message < 64) classicTold[message]++;
    Rect bounds;
    GetControlBounds(control, &bounds);
    Rect indicator = { bounds.top, bounds.left, bounds.bottom, bounds.left + 10 };
    switch (message) {
    case testCntl: return (SInt16)(param & 0xFFFF) < indicator.right ? kControlIndicatorPart : 40;
    case calcCntlRgn: RectRgn((RgnHandle)param, &bounds); return 0;
    case calcThumbRgn: RectRgn((RgnHandle)param, &indicator); return 0;
    case thumbCntl:
        ((IndicatorDragConstraintPtr)param)->limitRect = bounds;
        ((IndicatorDragConstraintPtr)param)->slopRect = bounds;
        ((IndicatorDragConstraintPtr)param)->axis = hAxisOnly;
        return 0;
    case posCntl: classicMoved = param; return 0;
    default: return 0;
    }
}
static OSStatus KnobValues(const Rect *bounds, SInt16 value, Boolean visible, SInt16 maximum, SInt16 minimum, SInt16 procID,
                           SRefCon reference, ConstStr255Param title, Collection collection) {
    (void)bounds; (void)visible; (void)maximum; (void)minimum; (void)reference;
    SInt32 mine = procID * 10 + title[0], doubled = value * 2;
    AddCollectionItem(collection, 'mine', 0, sizeof mine, &mine);
    AddCollectionItem(collection, kControlCollectionTagValue, 0, sizeof doubled, &doubled);
    return 0;
}
static int colorCalls;
static OSStatus KnobColor(ControlRef control, SInt16 message, SInt16 depth, Boolean isColor) {
    (void)control; (void)isColor;
    colorCalls++;
    if (message != kControlMsgSetUpBackground || depth != 32) return -1;
    RGBColor red = { 0xFFFF, 0, 0 };
    RGBBackColor(&red);
    return 0;
}

static long ThinFrameDefinition(short varCode, WindowRef window, short message, long param) {
    (void)varCode;
    if (message >= 0 && message < 16) definitionMessages[message]++;
    if (message != kWindowMsgGetRegion) return 0;
    GetWindowRegionRec *record = (GetWindowRegionRec *)param;
    Rect content;
    if (GetWindowBounds(window, kWindowGlobalPortRgn, &content) != 0) return -5600;
    Rect structure = { content.top - 16, content.left - 4, content.bottom + 4, content.right + 4 };
    switch (record->regionCode) {
    case kWindowStructureRgn: RectRgn(record->winRgn, &structure); return 0;
    case kWindowContentRgn: RectRgn(record->winRgn, &content); return 0;
    default: return -30593;
    }
}

// A registered window definition, and a window's content paint procedure.
static short registeredVariation;
static long RegisteredFrame(short varCode, WindowRef window, short message, long param) {
    registeredVariation = varCode;
    return ThinFrameDefinition(varCode, window, message, param);
}
static int contentPaints;
static Rect contentAsked, contentLeft;
static OSStatus contentStatus;
static OSStatus PaintContent(GDHandle device, GrafPtr port, WindowRef window, RgnHandle asked, RgnHandle left, void *refCon) {
    contentPaints++;
    GetRegionBounds(asked, &contentAsked);
    RectRgn(left, &contentLeft);
    return device != NULL && port == (GrafPtr)GetWindowPort(window) && refCon == &contentPaints ? contentStatus : -1;
}
#endif

#if !defined(__LP64__)
// Procedures for the UPP calls to hand back and call.
static int actionParts;
static void countAction(ControlRef control, ControlPartCode part) { (void)control; actionParts += part; }
static Boolean takeItem(DialogRef dialog, EventRecord *event, DialogItemIndex *item) {
    (void)dialog; (void)event;
    *item = 7;
    return 1;
}
#endif

#if !defined(__LP64__)
// A help tag procedure to install and read back; nothing calls it.
static OSStatus noHelp(ControlRef control, Point mouse, HMContentRequest request, HMContentProvidedType *provided,
                       HMHelpContentRec *content) {
    (void)control; (void)mouse; (void)request; (void)content;
    *provided = kHMContentNotProvided;
    return 0;
}
#endif

extern OSErr AECreateDesc(DescType typeCode, const void *dataPtr, long dataSize, AEDesc *result);
extern OSErr AEGetDescData(const AEDesc *theAEDesc, void *dataPtr, long maximumSize);
extern OSErr AEInstallEventHandler(FourCharCode eventClass, FourCharCode eventID, AEEventHandlerUPP handler, SRefCon refcon, Boolean isSysHandler);
extern OSErr AEPutParamPtr(AppleEvent *event, FourCharCode keyword, DescType type, const void *data, long size);
extern OSErr AEGetParamPtr(const AppleEvent *event, FourCharCode keyword, DescType desiredType, DescType *type, void *data, long maximumSize, long *size);
static int eventsHandled;
static int launchesHandled, quitsHandled;
// The program's handler for the open application Apple event.
static OSErr openedApplication(const AppleEvent *event, AppleEvent *reply, SRefCon context) {
    (void)event; (void)reply; (void)context;
    launchesHandled++;
    return 0;
}
// The program's handler for the open documents Apple event: it counts the files and keeps the first one's path.
static long documentsOpened;
static char documentOpened[1024], documentURL[3100];
static OSErr openedDocuments(const AppleEvent *event, AppleEvent *reply, SRefCon context) {
    extern OSErr AEGetParamDesc(const AppleEvent *event, FourCharCode keyword, DescType desiredType, AEDesc *result);
    extern OSErr AECountItems(const AEDesc *list, long *count);
    extern OSErr AEGetNthPtr(const AEDesc *list, long index, DescType desiredType, FourCharCode *keyword, DescType *type, void *data,
                             long maximumSize, long *size);
    extern OSStatus FSRefMakePath(const void *ref, UInt8 *path, UInt32 size);
    (void)reply; (void)context;
    launchesHandled++;
    AEDesc list = { 0, NULL };
    if (AEGetParamDesc(event, '----', 'list', &list) != 0) return -1701;
    AECountItems(&list, &documentsOpened);
    UInt8 reference[80];
    FourCharCode keyword = 0;
    DescType type = 0;
    long size = 0;
    if (AEGetNthPtr(&list, 1, 'fsrf', &keyword, &type, reference, sizeof reference, &size) == 0 && type == 'fsrf' && size == 80)
        FSRefMakePath(reference, (UInt8 *)documentOpened, sizeof documentOpened);
    // The Apple Event Manager gives a file reference as a file URL, with the File Manager's help.
    size = 0;
    if (AEGetNthPtr(&list, 1, 'furl', &keyword, &type, documentURL, sizeof documentURL - 1, &size) == 0 && type == 'furl') documentURL[size] = 0;
    AEDisposeDesc(&list);
    return 0;
}
// The program's own handler for the quit Apple event, which ends the loop itself.
static OSErr quitApplication(const AppleEvent *event, AppleEvent *reply, SRefCon context) {
    (void)event; (void)reply; (void)context;
    quitsHandled++;
    QuitApplicationEventLoop();
    return 0;
}
// Answers an Apple event with three times the number it carries, and notes that it was the current event.
static OSErr tripleIt(const AppleEvent *event, AppleEvent *reply, SRefCon context) {
    SInt32 number = 0;
    DescType type = 0;
    long size = 0;
    AppleEvent current = { 0, NULL };
    AEGetTheCurrentEvent(&current);
    eventsHandled += (context == (SRefCon)5) + (current.descriptorType == 'aevt' ? 10 : 0);
    if (AEGetParamPtr(event, '----', 'long', &type, &number, sizeof number, &size) != 0) return -1701;
    number *= 3;
    return AEPutParamPtr(reply, '----', 'long', &number, sizeof number);
}
static Boolean fruitName(short item, ScriptCode *script, StringPtr *name, void *context) {
    static unsigned char names[4][8] = { "\4Pear", "\5apple", "\6Banana", "\5banjo" };
    (void)context;
    if (item < 0 || item > 3) return false;
    *script = 0;
    *name = names[item];
    return true;
}
// An object that counts itself when it goes: an array of one value, which it lets go of then.
static int markedGone;
static void CountMarkedGone(CFAllocatorRef allocator, const void *value) { (void)allocator; (void)value; markedGone++; }
static CFTypeRef MarkedObject(void) {
    static const CFArrayCallBacks counting = { 0, NULL, CountMarkedGone, NULL, NULL };
    const void *value = &markedGone;
    return CFArrayCreate(NULL, &value, 1, &counting);
}
// One step of what is held for an object: 0 if it went right, and 1, said aloud, if not.
static int HeldStep(int step, int right) {
    if (right) return 0;
    printf("HIObjectSetAuxiliaryAccessibilityAttribute: step %d went wrong, with %d objects gone\n", step, markedGone);
    return 1;
}

int main(int argc, char **argv) {
    (void)argc;
    int failures = 0;
    // A crash must not lose the failures before it.
    setvbuf(stdout, NULL, _IONBF, 0);
    OSStatus status = TXNPrint(NULL);
    if (status != -4) {
        printf("TXNPrint: %d, expected unimpErr\n", (int)status);
        failures++;
    }
    if (kHIViewWindowZoomBoxID.signature != 0) {
        printf("kHIViewWindowZoomBoxID is not the placeholder value\n");
        failures++;
    }
#ifdef HITOOLBOX_SWIFT
    // noError and paramErr, which Carbon Core declares: Linux has no header for it.
    const OSStatus noError = 0, parameterError = -50;
    SInt32 width = 0;
    if (GetThemeMetric(kThemeMetricScrollBarWidth, NULL) != parameterError
        || GetThemeMetric(kThemeMetricScrollBarWidth, &width) != noError || width <= 0) {
        printf("GetThemeMetric: no scroll bar width\n");
        failures++;
    }
    // A point converted to its own space keeps its value: CGFloat is a
    // float here, and the Swift side must read and write it as one.
    HIPoint point = { 12.5f, -3.25f };
    HIPointConvert(&point, kHICoordSpace72DPIGlobal, NULL, kHICoordSpace72DPIGlobal, NULL);
    if (point.x != 12.5f || point.y != -3.25f) {
        printf("HIPointConvert: %g %g\n", (double)point.x, (double)point.y);
        failures++;
    }
    CFStringRef identifier = NULL;
    if (CopyThemeIdentifier(&identifier) != noError || identifier == NULL || CFStringGetLength(identifier) == 0) {
        printf("CopyThemeIdentifier: no identifier\n");
        failures++;
    }
    if (identifier != NULL) {
        CFRelease(identifier);
    }
    // A menu in the menu bar: its item is found by command and by key, and
    // it leaves the bar when it is deleted.
    const MenuCommand openCommand = 0x6F70656E;
    MenuRef menu = NULL;
    if (CreateNewMenu(128, 0, &menu) != noError || menu == NULL) {
        printf("CreateNewMenu: no menu\n");
        failures++;
    } else {
        CFStringRef text = CFStringCreateWithCString(NULL, "Open", kCFStringEncodingUTF8);
        MenuItemIndex item = 0, index = 0;
        MenuRef found = NULL;
        if (AppendMenuItemTextWithCFString(menu, text, 0, openCommand, &item) != noError || item != 1
            || CountMenuItems(menu) != 1) {
            printf("AppendMenuItemTextWithCFString: item %d\n", (int)item);
            failures++;
        }
        ItemCount menuOwnersBefore = GetMenuRetainCount(menu);
        InsertMenu(menu, 0);
        if (GetMenuRetainCount(menu) != menuOwnersBefore + 1) {
            printf("InsertMenu: retained %d, then %d\n", (int)menuOwnersBefore, (int)GetMenuRetainCount(menu));
            failures++;
        }
        SetItemCmd(menu, 1, 'O');
        if (GetMenuHandle(128) != menu
            || GetIndMenuItemWithCommandID(NULL, openCommand, 1, &found, &index) != noError
            || found != menu || index != 1 || MenuKey('o') != (128 << 16 | 1)) {
            printf("the menu bar does not find the item\n");
            failures++;
        }
        DeleteMenu(128);
        if (GetMenuRetainCount(menu) != menuOwnersBefore) {
            printf("DeleteMenu: retained %d, not %d\n", (int)GetMenuRetainCount(menu), (int)menuOwnersBefore);
            failures++;
        }
        if (GetMenuHandle(128) != NULL) {
            printf("DeleteMenu: the menu is still in the bar\n");
            failures++;
        }
        ReleaseMenu(menu);
        CFRelease(text);
    }
    // A document window: shown in front, with its bounds, a port that
    // leads back to it, a title and a property; gone once disposed.
    Rect content = { 50, 50, 150, 250 }, bounds = { 0, 0, 0, 0 };
    WindowRef window = NULL;
    if (CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &content, &window) != noError
        || window == NULL) {
        printf("CreateNewWindow: no window\n");
        failures++;
    } else {
        ShowWindow(window);
        if (FrontWindow() != window || !IsWindowVisible(window)) {
            printf("ShowWindow: the window is not in front\n");
            failures++;
        }
        if (GetWindowBounds(window, kWindowContentRgn, &bounds) != noError || bounds.top != 50 || bounds.left != 50
            || bounds.bottom != 150 || bounds.right != 250) {
            printf("GetWindowBounds: %d %d %d %d\n", bounds.top, bounds.left, bounds.bottom, bounds.right);
            failures++;
        }
        CGrafPtr port = GetWindowPort(window);
        if (port == NULL || GetWindowFromPort(port) != window) {
            printf("GetWindowPort: the port does not lead back to the window\n");
            failures++;
        }
        SizeWindow(window, 300, 120, true);
        GetWindowPortBounds(window, &bounds);
        if (bounds.top != 0 || bounds.left != 0 || bounds.bottom != 120 || bounds.right != 300
            || !IsWindowUpdatePending(window)) {
            printf("SizeWindow: port bounds %d %d %d %d\n", bounds.top, bounds.left, bounds.bottom, bounds.right);
            failures++;
        }
        BeginUpdate(window);
        EndUpdate(window);
        if (IsWindowUpdatePending(window)) {
            printf("BeginUpdate: the window still needs drawing\n");
            failures++;
        }
        Str255 title = { 0 };
        SetWTitle(window, (ConstStr255Param) "\005Hello");
        GetWTitle(window, title);
        SInt32 stored = 42, read = 0;
        ByteCount size = 0;
        if (title[0] != 5 || title[1] != 'H'
            || SetWindowProperty(window, 'test', 1, sizeof stored, &stored) != noError
            || GetWindowProperty(window, 'test', 1, sizeof read, &size, &read) != noError || read != 42
            || size != sizeof read) {
            printf("the window's title or property did not come back\n");
            failures++;
        }
        // Its class's group, then one of the program's; its content region;
        // tracking with no button held, which ends where it began.
        WindowGroupRef group = NULL;
        ItemCount count = 0;
        WindowRef indexed = NULL;
        if (GetWindowGroup(window) != GetWindowGroupOfClass(kDocumentWindowClass)
            || CreateWindowGroup(0, &group) != noError || SetWindowGroup(window, group) != noError
            || GetWindowGroup(window) != group || !IsWindowContainedInGroup(window, group)
            || GetWindowGroupParent(group) != GetWindowGroupOfClass(kAllWindowClasses)
            || (count = CountWindowGroupContents(group, kWindowGroupContentsReturnWindows)) != 1
            || GetIndexedWindow(group, 1, 0, &indexed) != noError || indexed != window) {
            printf("window groups: the window is not where it was put (%lu)\n", (unsigned long) count);
            failures++;
        }
        RgnHandle region = NewRgn();
        Rect regionBounds = { 0, 0, 0, 0 };
        GetWindowBounds(window, kWindowContentRgn, &bounds);
        if (GetWindowRegion(window, kWindowContentRgn, region) != noError
            || GetRegionBounds(region, &regionBounds) == NULL || regionBounds.top != bounds.top
            || regionBounds.left != bounds.left || regionBounds.bottom != bounds.bottom
            || regionBounds.right != bounds.right) {
            printf("GetWindowRegion: %d %d %d %d\n", regionBounds.top, regionBounds.left, regionBounds.bottom,
                   regionBounds.right);
            failures++;
        }
        DisposeRgn(region);
        Point press = { bounds.bottom, bounds.right };
        CGFloat alpha = 0;
        Rect pinIn = { 10, 20, 30, 40 };
        Point outside = { 100, 0 };
        if (GrowWindow(window, press, NULL) != 0 || SetWindowAlpha(window, 0.5) != noError
            || GetWindowAlpha(window, &alpha) != noError || alpha != 0.5
            || PinRect(&pinIn, outside) != (29L << 16 | 20)) {
            printf("GrowWindow, SetWindowAlpha or PinRect answered wrong\n");
            failures++;
        }
        DisposeWindow(window);
        if (CountWindowGroupContents(group, kWindowGroupContentsReturnWindows) != 0
            || ReleaseWindowGroup(group) != noError) {
            printf("window groups: the disposed window is still in its group\n");
            failures++;
        }
        if (IsValidWindowPtr(window) || FrontWindow() == window) {
            printf("DisposeWindow: the window is still there\n");
            failures++;
        }
    }
    // A sheet over a document and a drawer beside it; the document kept on
    // the screen, found by class, and given a region to draw.
    Rect parentBounds = { 100, 100, 300, 400 }, small = { 0, 0, 60, 120 };
    WindowRef parent = NULL, sheet = NULL, drawer = NULL, owner = NULL, found = NULL;
    WindowModality modality = 0;
    WindowPartCode part = 0;
    if (CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &parentBounds, &parent) != noError
        || CreateNewWindow(kSheetWindowClass, 0, &small, &sheet) != noError
        || CreateNewWindow(kDrawerWindowClass, 0, &small, &drawer) != noError) {
        printf("CreateNewWindow: no sheet or drawer\n");
        failures++;
    } else {
        ShowWindow(parent);
        if (ShowSheetWindow(sheet, parent) != noError || !IsWindowVisible(sheet)
            || !HIWindowIsDocumentModalTarget(parent, &owner) || owner != sheet
            || GetWindowModality(sheet, &modality, &owner) != noError || modality != kWindowModalityWindowModal
            || owner != parent || ShowSheetWindow(sheet, parent) != -5615 || HideSheetWindow(sheet) != noError
            || HIWindowIsDocumentModalTarget(parent, NULL)) {
            printf("ShowSheetWindow: the sheet did not come and go over its parent\n");
            failures++;
        }
        if (OpenDrawer(drawer, kWindowEdgeDefault, false) != -5615 || SetDrawerParent(drawer, parent) != noError
            || OpenDrawer(drawer, kWindowEdgeRight, false) != noError || GetDrawerState(drawer) != kWindowDrawerOpen
            || GetDrawerCurrentEdge(drawer) != kWindowEdgeRight || ToggleDrawer(drawer) != noError
            || GetDrawerState(drawer) != kWindowDrawerClosed) {
            printf("OpenDrawer: the drawer did not open on the right and close again\n");
            failures++;
        }
        Rect offscreen = { 400, 600, 500, 700 }, structure = { 0, 0, 0, 0 }, screen = { 0, 0, 0, 0 };
        Point inside = { 200, 250 };
        SetWindowBounds(parent, kWindowContentRgn, &offscreen);
        GetAvailableWindowPositioningBounds(NULL, &screen);
        if (ConstrainWindowToScreen(parent, kWindowStructureRgn, kWindowConstrainStandardOptions, NULL, &structure) != noError
            || structure.right != screen.right || structure.bottom != screen.bottom) {
            printf("ConstrainWindowToScreen: %d %d %d %d\n", structure.top, structure.left, structure.bottom, structure.right);
            failures++;
        }
        SetWindowBounds(parent, kWindowContentRgn, &parentBounds);
        if (FindWindowOfClass(&inside, kDocumentWindowClass, &found, &part) != noError || found != parent
            || part != inContent) {
            printf("FindWindowOfClass: no document at the point\n");
            failures++;
        }
        BeginUpdate(parent);
        EndUpdate(parent);
        RgnHandle dirty = NewRgn();
        Rect piece = { 10, 10, 20, 20 };
        RectRgn(dirty, &piece);
        if (InvalWindowRgn(parent, dirty) != noError || !IsWindowUpdatePending(parent)) {
            printf("InvalWindowRgn: the window does not need drawing\n");
            failures++;
        }
        DisposeRgn(dirty);
        DisposeWindow(drawer);
        DisposeWindow(sheet);
        DisposeWindow(parent);
    }
    // Type selection: keys join within a second, and pick a list's item by its name.
    {
        TypeSelectRecord typed;
        memset(&typed, 0xFF, sizeof typed);
        TypeSelectClear(&typed);
        EventRecord key = { keyDown, 'b', 100, { 0, 0 }, 0 }, click = { mouseDown, 'x', 100, { 0, 0 }, 0 };
        EventRecord command = { keyDown, 'q', 100, { 0, 0 }, cmdKey };
        Boolean cleared = typed.tsrKeyStrokes[0] == 0 && typed.tsrLastKeyTime == 0;
        Boolean first = TypeSelectNewKey(&key, &typed), notKey = TypeSelectNewKey(&click, &typed), withCommand = TypeSelectNewKey(&command, &typed);
        short byFirst = TypeSelectFindItem(&typed, 4, tsNormalSelectMode, fruitName, NULL);
        key.message = 'a'; key.when = 130;
        Boolean second = TypeSelectNewKey(&key, &typed);
        key.message = 'n'; key.when = 150; TypeSelectNewKey(&key, &typed);
        key.message = 'j'; key.what = autoKey; TypeSelectNewKey(&key, &typed);
        short byFour = TypeSelectFindItem(&typed, 4, tsNormalSelectMode, fruitName, NULL);
        short before = TypeSelectFindItem(&typed, 4, tsPreviousSelectMode, fruitName, NULL);
        unsigned char same[] = "\4BANJ", later[] = "\3cat";
        short equal = TypeSelectCompare(&typed, 0, same), sortsBefore = TypeSelectCompare(&typed, 0, later);
        unsigned char count = typed.tsrKeyStrokes[0];
        key.message = 'p'; key.what = keyDown; key.when = 300;
        TypeSelectNewKey(&key, &typed);
        if (!cleared || !first || notKey || withCommand || byFirst != 2 || !second || count != 4 || typed.tsrKeyStrokes[0] != 1
            || typed.tsrKeyStrokes[1] != 'p' || typed.tsrLastKeyTime != 300 || byFour != 3 || before != 2 || equal != 0
            || sortsBefore != -1 || TypeSelectFindItem(&typed, 4, tsNormalSelectMode, NULL, NULL) != -1
            || TypeSelectFindItem(&typed, 4, tsNormalSelectMode, fruitName, NULL) != 0) {
            printf("TypeSelectNewKey: %d %d %d %d, found %d then %d, before %d, compare %d %d, %d keys\n", cleared, first, notKey, withCommand,
                   byFirst, byFour, before, equal, sortsBefore, count);
            failures++;
        }
    }
    // With the button up, a region drag ends where it began.
    {
        Rect limit = { 0, 0, 100, 100 }, slop = { 0, 0, 120, 120 };
        long moved = DragGrayRgn(NULL, (Point){ 10, 10 }, &limit, &slop, 0, NULL);
        if (moved != 0) {
            printf("DragGrayRgn: moved %ld with no mouse\n", moved);
            failures++;
        }
    }
    // A window's class and attributes, its number, and the settings the
    // window server keeps.
    if (!(GetAvailableWindowAttributes(kDocumentWindowClass) & kWindowToolbarButtonAttribute)
        || (GetAvailableWindowAttributes(kSheetWindowClass) & kWindowCloseBoxAttribute)
        || !HIWindowIsAttributeAvailable(kUtilityWindowClass, kHIWindowBitSideTitlebar)
        || HIWindowIsAttributeAvailable(kPlainWindowClass, kHIWindowBitCloseBox)) {
        printf("GetAvailableWindowAttributes: the wrong attributes for a class\n");
        failures++;
    }
    Rect classBounds = { 60, 60, 160, 260 };
    WindowRef changing = NULL;
    if (CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowToolbarButtonAttribute,
                        &classBounds, &changing) != noError) {
        printf("CreateNewWindow: no window to change\n");
        failures++;
    } else {
        WindowClass now = 0;
        WindowAttributes attributes = 0;
        CGWindowID number = HIWindowGetCGWindowID(changing);
        HIContentBorderMetrics border = { 0, 0, 32, 0 };
        if (HIWindowChangeClass(changing, kMovableModalWindowClass) != noError || GetWindowClass(changing, &now) != noError
            || now != kMovableModalWindowClass || GetWindowAttributes(changing, &attributes) != noError
            || (attributes & (kWindowToolbarButtonAttribute | kWindowCollapseBoxAttribute))
            || SetWindowClass(changing, 99) != -5605) {
            printf("HIWindowChangeClass: the class or its attributes are wrong\n");
            failures++;
        }
        if (number == 0 || HIWindowFromCGWindowID(number) != changing || HIWindowGetCGWindowID(changing) != number
            || HIWindowGetSharingType(changing) != kHIWindowSharingReadOnly
            || HIWindowSetSharingType(changing, kHIWindowSharingNone) != noError
            || HIWindowGetSharingType(changing) != kHIWindowSharingNone
            || HIWindowSetContentBorderThickness(changing, &border) != noError
            || HIWindowGetContentBorderThickness(changing).bottom != 32) {
            printf("HIWindowGetCGWindowID: the number or the settings are wrong\n");
            failures++;
        }
        // A proxy: none at first, then a file not yet saved, then removed.
        AliasHandle alias = NULL;
        if (GetWindowProxyAlias(changing, &alias) != -5602 || TrackWindowProxyDrag(changing, (Point){ 0, 0 }) != -5602
            || SetWindowProxyCreatorAndType(changing, 'ttxt', 'TEXT', 0) != noError
            || TrackWindowProxyDrag(changing, (Point){ 0, 0 }) != -5607 || RemoveWindowProxy(changing) != noError
            || TrackWindowProxyDrag(changing, (Point){ 0, 0 }) != -5602) {
            printf("SetWindowProxyCreatorAndType: the proxy did not come and go\n");
            failures++;
        }
        DisposeWindow(changing);
        if (HIWindowFromCGWindowID(number) != NULL) {
            printf("HIWindowFromCGWindowID: a disposed window is still found\n");
            failures++;
        }
    }
    // A window from the program's 'WIND' resource, through CarbonCore.
    if (!writeWindowResource(argv[0])) {
        printf("GetNewCWindow: no resource file written\n");
        failures++;
    } else if (GetNewCWindow(999, NULL, (WindowRef)-1L) != NULL || ResError() != -192) {
        printf("GetNewCWindow: a window from a missing resource\n");
        failures++;
    } else {
        WindowRef fromResource = GetNewCWindow(128, NULL, (WindowRef)-1L);
        Rect content = { 0, 0, 0, 0 };
        Str255 title = { 0 };
        if (fromResource == NULL || GetWindowBounds(fromResource, kWindowContentRgn, &content) != noError
            || content.top != 50 || content.left != 40 || content.bottom != 250 || content.right != 340
            || IsWindowVisible(fromResource) || GetWRefCon(fromResource) != 7) {
            printf("GetNewCWindow: the window is not the resource's\n");
            failures++;
        } else {
            GetWTitle(fromResource, title);
            if (title[0] != 5 || memcmp(title + 1, "Hello", 5) != 0) {
                printf("GetNewCWindow: the title is not the resource's\n");
                failures++;
            }
        }
        if (fromResource) DisposeWindow(fromResource);
    }
    // A window whose frame the program's definition gives.
    {
        WindowDefSpec specification;
        memset(&specification, 0, sizeof specification);
        specification.defType = kWindowDefProcPtr;
        specification.u.defProc = NewWindowDefUPP(ThinFrameDefinition);
        Rect content = { 100, 100, 200, 300 }, structure = { 0, 0, 0, 0 }, now = { 0, 0, 0, 0 };
        WindowRef custom = NULL;
        if (CreateCustomWindow(&specification, kDocumentWindowClass, 0, &content, &custom) != noError || custom == NULL
            || definitionMessages[kWindowMsgInitialize] != 1
            || GetWindowBounds(custom, kWindowStructureRgn, &structure) != noError
            || GetWindowBounds(custom, kWindowContentRgn, &now) != noError
            || structure.top != 84 || structure.left != 96 || structure.bottom != 204 || structure.right != 304
            || now.top != 100 || now.left != 100 || now.bottom != 200 || now.right != 300
            || ReshapeCustomWindow(custom) != noError || CreateCustomWindow(NULL, kDocumentWindowClass, 0, &content, &custom) != parameterError) {
            printf("CreateCustomWindow: the frame is not the definition's\n");
            failures++;
        }
        if (InvokeWindowDefUPP(0, custom, kWindowMsgDraw, 0, specification.u.defProc) != 0 || definitionMessages[kWindowMsgDraw] != 1) {
            printf("InvokeWindowDefUPP: the definition was not called\n");
            failures++;
        }
        if (custom) DisposeWindow(custom);
        if (definitionMessages[kWindowMsgCleanUp] != 1) {
            printf("DisposeWindow: the definition was not cleaned up\n");
            failures++;
        }
        DisposeWindowDefUPP(specification.u.defProc);
    }
    {
        // Controls: a window's root, a button and a scroll bar in it.
        const OSStatus noRootControl = -30586, rootAlreadyExists = -30587, controlsAlreadyExist = -30589,
            notEmbedder = -30590, cantEmbedRoot = -30595;
        Rect content = { 60, 60, 260, 360 };
        WindowRef window = NULL;
        CreateNewWindow(kDocumentWindowClass, 0, &content, &window);
        ControlRef root = NULL, again = NULL, button = NULL, bar = NULL, found = NULL, parent = NULL, sub = NULL;
        Rect okBounds = { 10, 10, 30, 90 }, barBounds = { 0, 284, 200, 300 }, read = { 0, 0, 0, 0 };
        CFStringRef title = CFStringCreateWithCString(NULL, "OK", kCFStringEncodingUTF8);
        if (CreateRootControl(window, &root) != noError || root == NULL
            || CreateRootControl(window, &again) != rootAlreadyExists
            || GetRootControl(window, &again) != noError || again != root
            || CreatePushButtonControl(window, &okBounds, title, &button) != noError || button == NULL
            || GetSuperControl(button, &parent) != noError || parent != root) {
            printf("CreatePushButtonControl: not in the root\n");
            failures++;
        }
        bar = NewControl(window, &barBounds, (ConstStr255Param)"\003Bar", true, 5, 0, 100, scrollBarProc, (SRefCon)42);
        UInt16 count = 0;
        if (bar == NULL || GetControlValue(bar) != 5 || GetControl32BitMaximum(bar) != 100
            || GetControlReference(bar) != (SRefCon)42 || GetControlOwner(bar) != window
            || CountSubControls(root, &count) != noError || count != 2
            || GetIndexedSubControl(root, 2, &sub) != noError || sub != bar
            || GetIndexedSubControl(root, 3, &sub) != parameterError) {
            printf("NewControl: the scroll bar is not as made\n");
            failures++;
        }
        SetControl32BitValue(bar, 500);
        Str255 name;
        GetControlTitle(button, name);
        if (GetControl32BitValue(bar) != 100 || name[0] != 2 || memcmp(name + 1, "OK", 2) != 0
            || GetControlBounds(bar, &read) != &read || read.left != 284 || read.bottom != 200) {
            printf("SetControl32BitValue: not pinned, or the title or bounds are wrong\n");
            failures++;
        }
        Point inButton = { 20, 20 }, inBar = { 190, 290 }, outside = { 150, 150 };
        if (FindControl(inButton, window, &found) != kControlButtonPart || found != button
            || FindControl(inBar, window, &found) != kControlDownButtonPart || found != bar
            || FindControl(outside, window, &found) != 0 || found != NULL) {
            printf("FindControl: the parts are wrong\n");
            failures++;
        }
        HiliteControl(button, 255);
        if (GetControlHilite(button) != 255 || IsControlActive(button) || TestControl(button, inButton) != 0) {
            printf("HiliteControl: 255 did not make the button inactive\n");
            failures++;
        }
        DeactivateControl(root);
        ActivateControl(button);
        if (IsControlActive(button)) {
            printf("DeactivateControl: the button in the root is not latent\n");
            failures++;
        }
        ActivateControl(root);
        ControlID identifier = { 0x61626364, 7 }, readID = { 0, 0 };
        if (SetControlID(button, &identifier) != noError || GetControlID(button, &readID) != noError
            || readID.signature != 0x61626364 || readID.id != 7
            || GetControlByID(window, &identifier, &found) != noError || found != button
            || EmbedControl(root, button) != cantEmbedRoot || EmbedControl(button, bar) != notEmbedder) {
            printf("GetControlByID: the button was not found by its ID, or embedding broke the rules\n");
            failures++;
        }
        // Drawing, and tracking with the button already up: the click ends
        // where it began.
        DrawControls(window);
        UpdateControls(window, NULL);
        Draw1Control(bar);
        IdleControls(window);
        Point onDown = { 195, 292 };
        if (TrackControl(button, inButton, NULL) != kControlButtonPart || GetControlHilite(button) != 0
            || TrackControl(bar, onDown, CountingAction) != kControlDownButtonPart || actionCalls < 1
            || lastActionPart != kControlDownButtonPart) {
            printf("TrackControl: the part or the action is wrong\n");
            failures++;
        }
        Rect boxBounds = { 40, 10, 58, 120 };
        ControlRef box = NULL;
        CFStringRef boxTitle = CFStringCreateWithCString(NULL, "Box", kCFStringEncodingUTF8);
        Point inBox = { 45, 15 };
        if (CreateCheckBoxControl(window, &boxBounds, boxTitle, 0, true, &box) != noError
            || HandleControlClick(box, inBox, 0, NULL) != kControlCheckBoxPart || GetControl32BitValue(box) != 1) {
            printf("HandleControlClick: the checkbox did not toggle\n");
            failures++;
        }
        CFRelease(boxTitle);
        DisposeControl(bar);
        if (IsValidControlHandle(bar) || CountSubControls(root, &count) != noError || count != 2) {
            printf("DisposeControl: the scroll bar is still there\n");
            failures++;
        }
        KillControls(window);
        if (IsValidControlHandle(button) || IsValidControlHandle(root) || GetRootControl(window, &again) != noRootControl) {
            printf("KillControls: controls are left\n");
            failures++;
        }
        ControlRef late = NewControl(window, &okBounds, (ConstStr255Param)"\002Go", true, 0, 0, 1, pushButProc, NULL);
        if (late == NULL || CreateRootControl(window, &again) != controlsAlreadyExist) {
            printf("CreateRootControl: made over controls already there\n");
            failures++;
        }
        // A control from the program's 'CNTL' 128, its kind, a property, a
        // scroll bar with a view size, and the focus none of them takes.
        ControlRef fromResource = GetNewControl(128, window), missing = GetNewControl(999, window);
        Str255 checkTitle;
        if (fromResource) GetControlTitle(fromResource, checkTitle);
        ControlKind kind = { 0, 0 };
        if (fromResource == NULL || missing != NULL || GetControlValue(fromResource) != 1
            || GetControlReference(fromResource) != (SRefCon)9 || checkTitle[0] != 5 || memcmp(checkTitle + 1, "Check", 5) != 0
            || GetControlKind(fromResource, &kind) != noError || kind.signature != 0x6170706C || kind.kind != 0x63626F78) {
            printf("GetNewControl: the checkbox is not the resource's\n");
            failures++;
        }
        UInt32 stored = 0x12345678, readBack = 0;
        ByteCount size = 0;
        OptionBits attributes = 1;
        const OSStatus propertyNotFound = -5604;
        if (SetControlProperty(late, 0x74657374, 1, sizeof stored, &stored) != noError
            || GetControlPropertySize(late, 0x74657374, 1, &size) != noError || size != sizeof stored
            || GetControlProperty(late, 0x74657374, 1, sizeof readBack, &size, &readBack) != noError || readBack != stored
            || ChangeControlPropertyAttributes(late, 0x74657374, 1, 4, 0) != noError
            || GetControlPropertyAttributes(late, 0x74657374, 1, &attributes) != noError || attributes != 4
            || RemoveControlProperty(late, 0x74657374, 1) != noError
            || GetControlPropertySize(late, 0x74657374, 1, &size) != propertyNotFound) {
            printf("SetControlProperty: the property did not round-trip\n");
            failures++;
        }
        Rect scrollBounds = { 0, 0, 100, 16 };
        ControlRef scroller = NULL, focus = late;
        if (CreateScrollBarControl(window, &scrollBounds, 3, 0, 10, 4, true, NULL, &scroller) != noError
            || GetControl32BitValue(scroller) != 3 || GetControlViewSize(scroller) != 4
            || SetKeyboardFocus(window, scroller, kControlFocusNextPart) != -30582
            || SetKeyboardFocus(window, scroller, kControlFocusNoPart) != noError
            || GetKeyboardFocus(window, &focus) != noError || focus != NULL || ClearKeyboardFocus(window) != noError) {
            printf("CreateScrollBarControl: the bar or the focus is wrong\n");
            failures++;
        }
        // A user pane, a group box with a button in it, and static text.
        {
            const OSStatus dataNotSupported = -30581, dataSizeMismatch = -30591;
            Rect paneBounds = { 120, 10, 160, 110 }, groupBounds = { 120, 150, 190, 290 }, inGroup = { 145, 160, 165, 240 };
            Rect textBounds = { 60, 150, 100, 290 };
            ControlRef pane = NULL, group = NULL, inside = NULL, label = NULL, hit = NULL;
            ControlUserPaneDrawUPP drawProc = PaneDraw;
            ControlUserPaneHitTestUPP hitProc = PaneHitTest;
            CFStringRef groupTitle = CFStringCreateWithCString(NULL, "Group", kCFStringEncodingUTF8);
            CFStringRef words = CFStringCreateWithCString(NULL, "Some words", kCFStringEncodingUTF8);
            Point inPaneLeft = { 140, 20 }, inPaneRight = { 140, 100 };
            ControlKind paneKind = { 0, 0 };
            if (CreateUserPaneControl(window, &paneBounds, 0, &pane) != noError
                || SetControlData(pane, 0, kControlUserPaneDrawProcTag, sizeof drawProc, &drawProc) != noError
                || SetControlData(pane, 0, kControlUserPaneHitTestProcTag, sizeof hitProc, &hitProc) != noError
                || SetControlData(pane, 0, kControlUserPaneDrawProcTag, 2, &drawProc) != dataSizeMismatch
                || paneDraws < 1
                || FindControl(inPaneLeft, window, &hit) != 1 || hit != pane
                || FindControl(inPaneRight, window, &hit) != 0
                || GetControlKind(pane, &paneKind) != noError || paneKind.kind != 0x7570616E) {
                printf("CreateUserPaneControl: its procedures are not called\n");
                failures++;
            }
            int drawsBefore = paneDraws;
            DrawControls(window);
            if (paneDraws != drawsBefore + 1) {
                printf("DrawControls: the user pane was not drawn\n");
                failures++;
            }
            if (CreateGroupBoxControl(window, &groupBounds, groupTitle, true, &group) != noError
                || CreatePushButtonControl(window, &inGroup, groupTitle, &inside) != noError
                || EmbedControl(inside, group) != noError || GetSuperControl(inside, &hit) != noError || hit != group) {
                printf("CreateGroupBoxControl: the button is not in the group\n");
                failures++;
            }
            char text[32] = { 0 };
            Size actual = 0;
            CFStringRef copied = NULL;
            if (CreateStaticTextControl(window, &textBounds, words, NULL, &label) != noError
                || GetControlDataSize(label, 0, kControlStaticTextTextTag, &actual) != noError || actual != 10
                || GetControlData(label, 0, kControlStaticTextTextTag, sizeof text, text, &actual) != noError
                || actual != 10 || memcmp(text, "Some words", 10) != 0
                || SetControlData(label, 0, kControlStaticTextTextTag, 4, "Less") != noError
                || GetControlData(label, 0, kControlStaticTextCFStringTag, sizeof copied, &copied, &actual) != noError
                || copied == NULL || CFStringGetLength(copied) != 4
                || SetControlData(inside, 0, kControlStaticTextTextTag, 4, "Less") != dataNotSupported) {
                printf("CreateStaticTextControl: the text data is wrong\n");
                failures++;
            }
            if (copied) CFRelease(copied);
            DrawControls(window);
            CFRelease(groupTitle);
            CFRelease(words);
        }
        // The original Event Manager: posted keys, the system mask, a
        // window's update events until it is drawn, and Carbon events'
        // records.
        {
            EventRecord record;
            memset(&record, 0, sizeof record);
            Rect frontBounds = { 60, 60, 160, 260 };
            WindowRef front = NewCWindow(NULL, &frontBounds, (ConstStr255Param)"\005Front", true, documentProc,
                                         (WindowRef)-1L, false, 0);
            InvalWindowRect(front, &frontBounds);
            Boolean updated = GetNextEvent(updateMask, &record) && record.what == updateEvt
                && record.message == (unsigned long)front;
            SetPortWindowPort(front);
            BeginUpdate(front);
            EndUpdate(front);
            Boolean drawn = !GetNextEvent(updateMask, &record) || record.message != (unsigned long)front;
            if (!updated || !drawn) {
                printf("GetNextEvent: the window's update events are wrong\n");
                failures++;
            }
            OSErr keyDownPosted = PostEvent(keyDown, 0x0061), keyUpRefused = PostEvent(keyUp, 0x0061);
            Boolean gotKey = GetNextEvent(keyDownMask, &record) && record.what == keyDown && record.message == 0x0061;
            SetEventMask(everyEvent);
            OSErr keyUpPosted = PostEvent(keyUp, 0x0062);
            Boolean waiting = EventAvail(keyUpMask, &record) && record.what == keyUp;
            Boolean taken = GetNextEvent(keyUpMask, &record) && record.message == 0x0062;
            Boolean gone = !GetNextEvent(keyUpMask, &record) && record.what == nullEvent;
            if (keyDownPosted != noError || keyUpRefused != 1 || keyUpPosted != noError || !gotKey || !waiting
                || !taken || !gone) {
                printf("PostEvent: the posted keys are wrong\n");
                failures++;
            }
            // FlushEvents removes posted events of the mask's kinds, up to the first of the stop mask's.
            PostEvent(keyDown, 0x0063);
            PostEvent(keyUp, 0x0064);
            PostEvent(keyDown, 0x0065);
            FlushEvents(keyDownMask, keyUpMask);
            Boolean stopped = EventAvail(keyDownMask, &record) && record.message == 0x0065;
            FlushEvents(keyDownMask, 0);
            Boolean flushed = !EventAvail(keyDownMask, &record);
            Boolean kept = GetNextEvent(keyUpMask, &record) && record.message == 0x0064;
            if (!stopped || !flushed || !kept) {
                printf("FlushEvents: the posted events left are wrong\n");
                failures++;
            }
            EventRef click = NULL;
            HIPoint location = { 30, 40 };
            Boolean converted = false, inMask = false;
            if (CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, 0, &click) == noError) {
                SetEventParameter(click, kEventParamMouseLocation, typeHIPoint, sizeof location, &location);
                converted = ConvertEventRefToEventRecord(click, &record) && record.what == mouseDown
                    && record.where.h == 30 && record.where.v == 40 && (record.modifiers & btnState) == 0;
                inMask = IsEventInMask(click, mDownMask) && !IsEventInMask(click, keyDownMask);
                ReleaseEvent(click);
            }
            if (!converted || !inMask) {
                printf("ConvertEventRefToEventRecord: the click's record is wrong\n");
                failures++;
            }
            if (WaitNextEvent(0, &record, 2, NULL) || record.what != nullEvent || GetDblTime() == 0) {
                printf("WaitNextEvent: an empty mask gave an event\n");
                failures++;
            }
            DisposeWindow(front);
        }
        // The Appearance Manager in a window's port: colors, the drawing
        // state, buttons, tabs and menu items with their procedures.
        {
            Rect themeBounds = { 80, 80, 280, 380 };
            WindowRef themed = NewCWindow(NULL, &themeBounds, (ConstStr255Param)"\005Theme", true, documentProc,
                                          (WindowRef)-1L, false, 0);
            SetPortWindowPort(themed);
            RGBColor brushColor = { 0, 0, 0 }, pen = { 1, 1, 1 };
            Boolean colored = GetThemeBrushAsColor(kThemeBrushFocusHighlight, 32, true, &brushColor) == noError
                && SetThemePen(kThemeBrushFocusHighlight, 32, true) == noError;
            GetForeColor(&pen);
            if (!colored || pen.red != brushColor.red || pen.green != brushColor.green || pen.blue != brushColor.blue
                || GetThemeBrushAsColor(9999, 32, true, &brushColor) == noError) {
                printf("SetThemePen: the pen is not the brush's color\n");
                failures++;
            }
            ThemeDrawingState saved = NULL;
            GrafPtr port = NULL;
            GetPort(&port);
            TextSize(12);
            Boolean savedState = GetThemeDrawingState(&saved) == noError && saved != NULL;
            TextSize(24);
            TextMode(0);  // srcCopy
            Boolean normal = NormalizeThemeDrawingState() == noError && GetPortTextMode(port) == 1;  // srcOr
            Boolean restored = SetThemeDrawingState(saved, true) == noError && GetPortTextSize(port) == 12;
            if (!savedState || !normal || !restored) {
                printf("GetThemeDrawingState: the port's state is not kept\n");
                failures++;
            }
            Rect push = { 20, 20, 40, 120 }, content = { 0, 0, 0, 0 };
            ThemeButtonDrawInfo info = { kThemeStateActive, kThemeButtonOff, kThemeAdornmentNone };
            RgnHandle shape = NewRgn();
            Rect shapeBounds = { 0, 0, 0, 0 };
            Boolean drawn = DrawThemeButton(&push, kThemePushButton, &info, NULL, NULL, CountButtonLabel, (URefCon)1) == noError
                && GetThemeButtonContentBounds(&push, kThemePushButton, &info, &content) == noError
                && GetThemeButtonRegion(&push, kThemePushButton, &info, shape) == noError;
            GetRegionBounds(shape, &shapeBounds);
            if (!drawn || themeLabels != 1 || content.left < push.left || content.right > push.right
                || shapeBounds.right <= shapeBounds.left
                || DrawThemeButton(&push, 999, &info, NULL, NULL, NULL, 0) == noError) {
                printf("DrawThemeButton: the button's bounds or label are wrong\n");
                failures++;
            }
            Rect tab = { 60, 20, 84, 120 }, menu = { 0, 0, 100, 150 }, item = { 10, 0, 28, 150 };
            SetEmptyRgn(shape);
            Boolean tabbed = DrawThemeTab(&tab, kThemeTabFront, kThemeTabNorth, CountTabTitle, (URefCon)1) == noError
                && GetThemeTabRegion(&tab, kThemeTabNonFront, kThemeTabNorth, shape) == noError
                && DrawThemeTab(&tab, 99, kThemeTabNorth, NULL, 0) != noError;
            GetRegionBounds(shape, &shapeBounds);
            Boolean itemized = DrawThemeMenuItem(&menu, &item, 0, 100, kThemeMenuSelected, kThemeMenuItemPlain,
                                                 CountMenuItem, (SRefCon)1) == noError;
            if (!tabbed || themeTitles != 1 || shapeBounds.bottom <= shapeBounds.top || !itemized || themeItems != 1) {
                printf("DrawThemeTab: the tab or the menu item is wrong\n");
                failures++;
            }
            DisposeRgn(shape);
            ThemeScrollBarThumbStyle thumb = 99;
            if (DrawThemePrimaryGroup(&push, kThemeStateActive) != noError || DrawThemeFocusRect(&push, true) != noError
                || GetThemeScrollBarThumbStyle(&thumb) != noError || thumb == 99 || RegisterAppearanceClient() != noError
                || !IsAppearanceClient(NULL)) {
                printf("DrawThemePrimaryGroup: the pieces fail\n");
                failures++;
            }
            // A scroll bar's thumb and arrows, and a document window's frame.
            ThemeTrackDrawInfo bar;
            memset(&bar, 0, sizeof bar);
            bar.kind = kThemeScrollBarMedium;
            bar.bounds = (Rect){ 0, 0, 160, 16 };
            bar.max = 100;
            bar.value = 50;
            bar.attributes = kThemeTrackShowThumb;
            bar.enableState = kThemeTrackActive;
            bar.trackInfo.scrollbar.viewsize = 10;
            RgnHandle thumbShape = NewRgn();
            Rect thumbBounds = { 0, 0, 0, 0 }, barTrack = { 0, 0, 0, 0 };
            AppearancePartCode onThumb = 0, onArrow = 0;
            Boolean tracked = DrawThemeTrack(&bar, NULL, NULL, NULL) == noError
                && GetThemeTrackThumbRgn(&bar, thumbShape) == noError;
            GetRegionBounds(thumbShape, &thumbBounds);
            Point thumbCenter = { (short)((thumbBounds.top + thumbBounds.bottom) / 2), 8 };
            Boolean hitThumb = HitTestThemeTrack(&bar, thumbCenter, &onThumb) && onThumb == kAppearancePartIndicator;
            Boolean hitArrow = HitTestThemeScrollBarArrows(&bar.bounds, kThemeTrackActive, 0, false, (Point){ 155, 8 },
                                                           &barTrack, &onArrow) && onArrow == kAppearancePartDownButton;
            Boolean noArrow = !HitTestThemeScrollBarArrows(&bar.bounds, kThemeTrackNothingToScroll, 0, false,
                                                           (Point){ 155, 8 }, &barTrack, &onArrow);
            if (!tracked || thumbBounds.bottom <= thumbBounds.top || !hitThumb || !hitArrow || !noArrow) {
                printf("HitTestThemeTrack: the scroll bar's parts are wrong\n");
                failures++;
            }
            DisposeRgn(thumbShape);
            Rect frameContent = { 40, 20, 140, 220 }, closeBounds = { 0, 0, 0, 0 };
            ThemeWindowMetrics metrics = { sizeof metrics, 0, 40, 0, 0, 0 };
            ThemeWindowAttributes framed = kThemeWindowHasCloseBox | kThemeWindowHasTitleText;
            RgnHandle close = NewRgn();
            AppearanceRegionCode where = 99;
            Boolean frameDrawn = DrawThemeWindowFrame(kThemeDocumentWindow, &frameContent, kThemeStateActive, &metrics,
                                                      framed, CountWindowTitle, (URefCon)1) == noError
                && GetThemeWindowRegion(kThemeDocumentWindow, &frameContent, kThemeStateActive, &metrics, framed,
                                        kWindowCloseBoxRgn, close) == noError;
            GetRegionBounds(close, &closeBounds);
            Point inClose = { (short)((closeBounds.top + closeBounds.bottom) / 2),
                              (short)((closeBounds.left + closeBounds.right) / 2) };
            Boolean hitClose = GetThemeWindowRegionHit(kThemeDocumentWindow, &frameContent, kThemeStateActive, &metrics,
                                                       framed, inClose, &where) && where == kWindowCloseBoxRgn;
            if (!frameDrawn || themeWindowTitles != 1 || closeBounds.right <= closeBounds.left || !hitClose
                || DrawThemeWindowFrame(99, &frameContent, kThemeStateActive, &metrics, framed, NULL, NULL) == noError) {
                printf("DrawThemeWindowFrame: the frame's regions are wrong\n");
                failures++;
            }
            DisposeRgn(close);
            DisposeWindow(themed);
        }
        // The program's dialog, 'DLOG' 129: its items, their handles and
        // text, a user item drawn, and its controls gone with it.
        {
            const OSErr itemNotControl = -30596;
            ParamText((ConstStr255Param)"\004Anna", (ConstStr255Param)"", (ConstStr255Param)"", (ConstStr255Param)"");
            DialogRef dialog = GetNewDialog(129, NULL, (WindowRef)-1L);
            DialogItemType type = 0;
            Handle handle = NULL;
            Rect box = { 0, 0, 0, 0 };
            ControlRef button = NULL, checkBox = NULL;
            ControlKind buttonKind = { 0, 0 };
            Str255 text, param;
            Point onButton = { 20, 20 }, onUser = { 100, 20 }, nowhere = { 300, 300 };
            if (dialog == NULL || CountDITL(dialog) != 5 || GetDialogWindow(dialog) != (WindowRef)dialog
                || GetDialogFromWindow(window) != NULL || GetDialogFromWindow((WindowRef)dialog) != dialog) {
                printf("GetNewDialog: the dialog is not the resource's\n");
                failures++;
            } else {
                GetDialogItem(dialog, 1, &type, &handle, &box);
                if (type != 4 || box.right != 80 || GetDialogItemAsControl(dialog, 1, &button) != noError
                    || (Handle)button != handle || GetControlKind(button, &buttonKind) != noError
                    || buttonKind.kind != 0x70757368
                    || GetDialogItemAsControl(dialog, 5, &checkBox) != noError || GetControlValue(checkBox) != 1
                    || GetDialogItemAsControl(dialog, 2, &checkBox) != itemNotControl) {
                    printf("GetDialogItem: the controls are wrong\n");
                    failures++;
                }
                GetDialogItem(dialog, 2, &type, &handle, &box);
                GetParamText(param, NULL, NULL, NULL);
                if (type != (8 | 128) || param[0] != 4 || memcmp(param + 1, "Anna", 4) != 0) {
                    printf("ParamText: the static text is wrong\n");
                    failures++;
                }
                GetDialogItem(dialog, 3, &type, &handle, &box);
                GetDialogItemText(handle, text);
                int read = type == 16 && text[0] == 3 && memcmp(text + 1, "abc", 3) == 0;
                SetDialogItemText(handle, (ConstStr255Param)"\002xy");
                GetDialogItemText(handle, text);
                SelectDialogItemText(dialog, 3, 0, 32767);
                if (!read || text[0] != 2 || memcmp(text + 1, "xy", 2) != 0 || GetDialogKeyboardFocusItem(dialog) != 3) {
                    printf("SetDialogItemText: the edit text is wrong\n");
                    failures++;
                }
                GetDialogItem(dialog, 4, &type, &handle, &box);
                SetDialogItem(dialog, 4, userItem | itemDisable, (Handle)DrawUserItem, &box);
                DrawDialog(dialog);
                Handle procedure = NULL;
                GetDialogItem(dialog, 4, &type, &procedure, &box);
                if (userItemDraws != 1 || lastUserItem != 4 || procedure != (Handle)DrawUserItem) {
                    printf("DrawDialog: the user item was not drawn\n");
                    failures++;
                }
                short found = FindDialogItem(dialog, onButton), user = FindDialogItem(dialog, onUser);
                HideDialogItem(dialog, 1);
                short hidden = FindDialogItem(dialog, onButton);
                ShowDialogItem(dialog, 1);
                if (found != 0 || user != 3 || FindDialogItem(dialog, nowhere) != -1 || hidden != -1
                    || FindDialogItem(dialog, onButton) != 0) {
                    printf("FindDialogItem: the items found are wrong\n");
                    failures++;
                }
                if (SetDialogDefaultItem(dialog, 1) != noError || GetDialogDefaultItem(dialog) != 1
                    || SetDialogCancelItem(dialog, 3) != noError || GetDialogCancelItem(dialog) != 3
                    || GetDialogPort(dialog) == NULL) {
                    printf("SetDialogDefaultItem: the items are wrong\n");
                    failures++;
                }
                // The modal loop and DialogSelect, over posted keys.
                SetEventMask(everyEvent);
                PostEvent(keyDown, 0x240D);
                DialogItemIndex hit = 0;
                ModalDialog(NULL, &hit);
                DialogItemIndex returned = hit;
                PostEvent(keyDown, 0x351B);
                ModalDialog(NULL, &hit);
                DialogItemIndex escaped = hit;
                ModalDialog(TakeFirstEvent, &hit);
                if (returned != 1 || escaped != 3 || hit != 4 || filterCalls != 1) {
                    printf("ModalDialog: the items hit are wrong\n");
                    failures++;
                }
                EventRecord typed = { keyDown, 0x0778, 0, { 0, 0 }, 0 }, none = { nullEvent, 0, 0, { 0, 0 }, 0 };
                EventRecord click = { mouseDown, 0, 0, { 128, 110 }, 0 };
                DialogRef selected = NULL;
                hit = 0;
                Boolean clicked = DialogSelect(&click, &selected, &hit) && selected == dialog && hit == 3
                    && GetDialogKeyboardFocusItem(dialog) == 3;
                Boolean keyed = DialogSelect(&typed, &selected, &hit) && hit == 3;
                Handle edit = NULL;
                Str255 edited;
                GetDialogItem(dialog, 3, &type, &edit, &box);
                GetDialogItemText(edit, edited);
                if (!clicked || !keyed || edited[0] == 0 || edited[edited[0]] != 'x' || !IsDialogEvent(&none)
                    || !StdFilterProc(dialog, &(EventRecord){ keyDown, 0x240D, 0, { 0, 0 }, 0 }, &hit) || hit != 1) {
                    printf("DialogSelect: the click and the key are handled wrong\n");
                    failures++;
                }
                // The Edit menu's commands work on the focused item's selection
                // and TextEdit's private scrap.
                Str255 before, after;
                GetDialogItemText(edit, before);
                SelectDialogItemText(dialog, 3, 0, 32767);
                DialogCopy(dialog);
                long copied = TEGetScrapLength();
                DialogCut(dialog);
                GetDialogItem(dialog, 3, &type, &edit, &box);
                GetDialogItemText(edit, after);
                int cut = after[0] == 0 && TEGetScrapLength() == before[0];
                DialogPaste(dialog);
                DialogPaste(dialog);
                GetDialogItem(dialog, 3, &type, &edit, &box);
                GetDialogItemText(edit, after);
                int pasted = after[0] == 2 * before[0] && memcmp(after + 1, before + 1, before[0]) == 0
                    && memcmp(after + 1 + before[0], before + 1, before[0]) == 0;
                SelectDialogItemText(dialog, 3, 0, before[0]);
                DialogDelete(dialog);
                GetDialogItem(dialog, 3, &type, &edit, &box);
                GetDialogItemText(edit, after);
                if (copied != before[0] || !cut || !pasted || after[0] != before[0]
                    || memcmp(after + 1, before + 1, before[0]) != 0 || TEGetScrapLength() != before[0]) {
                    printf("DialogCut: the selection or the scrap is wrong (%ld, %d, %d, %d)\n", copied, cut, pasted, after[0]);
                    failures++;
                }
                DialogCopy(NULL);
                DialogPaste(NULL);
                ModalFilterUPP standard = NULL;
                if (GetStdFilterProc(&standard) != noError || standard == NULL) {
                    printf("GetStdFilterProc: no filter\n");
                    failures++;
                }
                DisposeDialog(dialog);
                if (IsDialogEvent(&none)) {
                    printf("IsDialogEvent: a window that isn't a dialog takes the event\n");
                    failures++;
                }
                // Changing a dialog's list: items appended and taken off,
                // an item moved and sized with its control, and the
                // countdown and event mask kept.
                {
                    DialogRef longer = GetNewDialog(129, NULL, (WindowRef)-1L);
                    Rect first = { 0, 0, 0, 0 }, added = { 0, 0, 0, 0 }, before = { 0, 0, 0, 0 }, after = { 0, 0, 0, 0 };
                    Rect movedBox = { 0, 0, 0, 0 }, controlBox = { 0, 0, 0, 0 };
                    ControlRef movedButton = NULL;
                    DialogItemIndex toPress = 9;
                    UInt32 wait = 9, left = 9;
                    EventMask mask = 0;
                    GetDialogItem(longer, 1, &type, &handle, &first);
                    GetWindowPortBounds(GetDialogWindow(longer), &before);
                    OSErr appended = AppendDialogItemList(longer, 129, appendDITLBottom);
                    GetWindowPortBounds(GetDialogWindow(longer), &after);
                    GetDialogItem(longer, 6, &type, &handle, &added);
                    if (appended != noError || CountDITL(longer) != 10 || after.bottom <= before.bottom
                        || after.right != before.right || added.top != first.top + (before.bottom - before.top)
                        || added.left != first.left || AppendDialogItemList(longer, 999, overlayDITL) == noError) {
                        printf("AppendDialogItemList: the items were not added below\n");
                        failures++;
                    }
                    ShortenDITL(longer, 5);
                    AppendDITL(longer, GetResource('DITL', 129), overlayDITL);
                    GetDialogItem(longer, 6, &type, &handle, &added);
                    if (CountDITL(longer) != 10 || added.top != first.top || added.right != first.right) {
                        printf("AppendDITL: the items were not laid over the dialog\n");
                        failures++;
                    }
                    ShortenDITL(longer, 5);
                    if (CountDITL(longer) != 5) {
                        printf("ShortenDITL: the items were not taken off\n");
                        failures++;
                    }
                    // An item put in before the rest, and taken out again: the others keep their handles.
                    {
                        Handle words = NewHandle(3), firstHandle = NULL, wordsHandle = NULL, stillFirst = NULL, firstAgain = NULL;
                        Rect wordsBox = { 200, 10, 216, 110 }, wordsGot = { 0, 0, 0, 0 }, shifted = { 0, 0, 0, 0 };
                        DialogItemType wordsType = 0;
                        Str255 wordsText = { 0 };
                        memcpy(*words, "new", 3);
                        GetDialogItem(longer, 1, &type, &firstHandle, &added);
                        OSStatus inserted = InsertDialogItem(longer, 0, 8, words, &wordsBox);
                        DialogItemIndex withOneMore = CountDITL(longer);
                        GetDialogItem(longer, 1, &wordsType, &wordsHandle, &wordsGot);
                        GetDialogItem(longer, 2, &type, &stillFirst, &shifted);
                        if (wordsHandle) GetDialogItemText(wordsHandle, wordsText);
                        OSStatus pastEnd = InsertDialogItem(longer, 7, 8, NULL, &wordsBox), noBox = InsertDialogItem(longer, 0, 8, NULL, NULL);
                        OSStatus removed = RemoveDialogItems(longer, 1, 1, true);
                        GetDialogItem(longer, 1, &type, &firstAgain, &shifted);
                        if (inserted != noError || withOneMore != 6 || (wordsType & 0x7F) != 8 || wordsHandle != words || wordsGot.top != 200
                            || wordsText[0] != 3 || wordsText[1] != 'n' || stillFirst != firstHandle || pastEnd != parameterError
                            || noBox != parameterError || removed != noError || CountDITL(longer) != 5 || firstAgain != firstHandle
                            || shifted.top != first.top || RemoveDialogItems(longer, 5, 2, false) != parameterError
                            || RemoveDialogItems(longer, 0, 1, false) != parameterError || RemoveDialogItems(longer, 1, 0, false) != noError
                            || InsertDialogItem(NULL, 0, 8, NULL, &wordsBox) != parameterError) {
                            printf("InsertDialogItem: %d, %d items, type %d, text %d; %d, %d; removed %d, %d items\n", (int)inserted, withOneMore,
                                   wordsType, wordsText[0], (int)pastEnd, (int)noBox, (int)removed, CountDITL(longer));
                            failures++;
                        }
                        // The dialog's TextEdit record, the port of its frame, and a drag with the button up.
                        TEHandle record = GetDialogTextEditHandle(longer);
                        ControlRef dragged = NULL;
                        Rect draggedBefore = { 0, 0, 0, 0 }, draggedAfter = { 1, 1, 1, 1 }, dragLimit = { 0, 0, 500, 500 };
                        GetDialogItemAsControl(longer, 1, &dragged);
                        if (dragged) GetControlBounds(dragged, &draggedBefore);
                        DragControl(dragged, (Point){ 50, 50 }, &dragLimit, &dragLimit, 0);
                        DragControl(NULL, (Point){ 50, 50 }, NULL, NULL, 0);
                        if (dragged) GetControlBounds(dragged, &draggedAfter);
                        if (record == NULL || *record == NULL || GetDialogTextEditHandle(longer) != record || GetDialogTextEditHandle(NULL) != NULL
                            || GetWindowStructurePort(GetDialogWindow(longer)) != GetWindowPort(GetDialogWindow(longer))
                            || GetWindowStructurePort(NULL) != NULL || dragged == NULL || draggedAfter.top != draggedBefore.top
                            || draggedAfter.left != draggedBefore.left) {
                            printf("GetDialogTextEditHandle: %d; the control at %d, %d then %d, %d\n", record != NULL, draggedBefore.top,
                                   draggedBefore.left, draggedAfter.top, draggedAfter.left);
                            failures++;
                        }
                    }
                    if (MoveDialogItem(longer, 1, 30, 50) != noError || SizeDialogItem(longer, 1, 90, 24) != noError
                        || MoveDialogItem(longer, 77, 0, 0) == noError) {
                        printf("MoveDialogItem: the item was not moved\n");
                        failures++;
                    }
                    GetDialogItem(longer, 1, &type, &handle, &movedBox);
                    GetDialogItemAsControl(longer, 1, &movedButton);
                    if (movedButton) GetControlBounds(movedButton, &controlBox);
                    if (movedBox.left != 30 || movedBox.top != 50 || movedBox.right != 120 || movedBox.bottom != 74
                        || controlBox.left != 30 || controlBox.top != 50 || controlBox.right != 120
                        || controlBox.bottom != 74) {
                        printf("SizeDialogItem: the item and its control are not where they were put\n");
                        failures++;
                    }
                    if (GetDialogTimeout(longer, &toPress, &wait, &left) != noError || toPress != 0 || wait != 0 || left != 0
                        || SetDialogTimeout(longer, 1, 30) != noError
                        || GetDialogTimeout(longer, &toPress, &wait, &left) != noError || toPress != 1 || wait != 30
                        || left < 29 || left > 30 || SetDialogTimeout(longer, 1, 0) != noError
                        || GetDialogTimeout(longer, &toPress, &wait, NULL) != noError || wait != 0) {
                        printf("SetDialogTimeout: the countdown is wrong\n");
                        failures++;
                    }
                    if (GetModalDialogEventMask(longer, &mask) != noError || (mask & (mDownMask | keyDownMask)) == 0
                        || SetModalDialogEventMask(longer, everyEvent) != noError
                        || GetModalDialogEventMask(longer, &mask) != noError || mask != everyEvent) {
                        printf("SetModalDialogEventMask: the mask was not kept\n");
                        failures++;
                    }
                    DisposeDialog(longer);
                }
                // The alerts: 'ALRT' 130's stages, and a standard alert.
                PostEvent(keyDown, 0x240D);
                DialogItemIndex first = Alert(130, NULL);
                SInt16 firstStage = GetAlertStage();
                PostEvent(keyDown, 0x240D);
                DialogItemIndex second = CautionAlert(130, NULL);
                SInt16 secondStage = GetAlertStage();
                ResetAlertStage();
                if (first != 1 || second != 1 || firstStage != 0 || secondStage != 1 || GetAlertStage() != 0
                    || Alert(999, NULL) != -1) {
                    printf("Alert: the items or stages are wrong\n");
                    failures++;
                }
                AlertStdAlertParamRec parameters = { false, false, NULL, (ConstStringPtr)-1L, (ConstStringPtr)-1L, NULL,
                                                     kAlertStdAlertOKButton, kAlertStdAlertCancelButton, 0 };
                SInt16 plain = 0, cancelled = 0;
                PostEvent(keyDown, 0x240D);
                OSErr shown = StandardAlert(kAlertNoteAlert, (ConstStr255Param)"\004Note", NULL, NULL, &plain);
                PostEvent(keyDown, 0x351B);
                OSErr asked = StandardAlert(kAlertCautionAlert, (ConstStr255Param)"\003Ask", (ConstStr255Param)"\003Why",
                                            &parameters, &cancelled);
                if (shown != noError || asked != noError || plain != kAlertStdAlertOKButton
                    || cancelled != kAlertStdAlertCancelButton) {
                    printf("StandardAlert: the buttons chosen are wrong\n");
                    failures++;
                }
                // A standard alert in two steps: made hidden, then run.
                {
                    AlertStdCFStringAlertParamRec made;
                    DialogRef sheet = NULL;
                    DialogItemIndex chosen = 0;
                    memset(&made, 0xEE, sizeof made);
                    if (sizeof made != 32 || GetStandardAlertDefaultParams(&made, kStdCFStringAlertVersionOne) != noError
                        || made.version != kStdCFStringAlertVersionOne || made.movable || made.helpButton
                        || made.defaultText != (CFStringRef)kAlertDefaultOKText || made.cancelText != NULL
                        || made.otherText != NULL || made.defaultButton != kAlertStdAlertOKButton
                        || GetStandardAlertDefaultParams(&made, 7) == noError) {
                        printf("GetStandardAlertDefaultParams: the defaults are wrong\n");
                        failures++;
                    }
                    made.cancelText = (CFStringRef)kAlertDefaultCancelText;
                    made.cancelButton = kAlertStdAlertCancelButton;
                    if (CreateStandardAlert(kAlertCautionAlert, CFSTR("Save?"), CFSTR("Changes are lost."), &made, &sheet)
                            != noError
                        || sheet == NULL || IsWindowVisible(GetDialogWindow(sheet)) || CountDITL(sheet) < 3) {
                        printf("CreateStandardAlert: the alert was not made hidden\n");
                        failures++;
                    } else {
                        PostEvent(keyDown, 0x351B);
                        if (RunStandardAlert(sheet, NULL, &chosen) != noError || chosen != kAlertStdAlertCancelButton
                            || GetDialogFromWindow((WindowRef)sheet) != NULL
                            || RunStandardAlert((DialogRef)dialog, NULL, &chosen) == noError) {
                            printf("RunStandardAlert: the alert was not run and disposed of\n");
                            failures++;
                        }
                    }
                }
                if (IsValidControlHandle(button)) {
                    printf("DisposeDialog: the dialog's button is still a control\n");
                    failures++;
                }
            }
        }
        DisposeWindow(window);
        if (IsValidControlHandle(late)) {
            printf("DisposeWindow: its controls are left\n");
            failures++;
        }
        CFRelease(title);
    }
    {
        // A list: cells' bytes, the standard search, selection, a click
        // (the button is already up, so it ends at once), scrolling and rows.
        Rect listContent = { 60, 60, 260, 300 }, listView = { 10, 10, 58, 110 };
        ListBounds noRows = { 0, 0, 0, 1 };
        WindowRef listWindow = NULL;
        ListHandle names = NULL;
        if (CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &listContent, &listWindow) == noError)
            names = LNew(&listView, &noRows, (Point){ 16, 0 }, 0, listWindow, true, false, false, true);
        if (!names || !GetListVerticalScrollBar(names) || GetListHorizontalScrollBar(names)) {
            printf("LNew: no list, or the wrong scroll bars\n");
            failures++;
        } else {
            short first = LAddRow(5, 0, names);
            const char *fruit[] = { "apple", "Banana", "cherry", "date", "elder" };
            for (short row = 0; row < 5; row++)
                LSetCell(fruit[row], (short)strlen(fruit[row]), (Cell){ row, 0 }, names);
            LAddToCell("s", 1, (Cell){ 0, 0 }, names);
            char held[16];
            short heldLength = sizeof held;
            LGetCell(held, &heldLength, (Cell){ 0, 0 }, names);
            Cell found = { 0, 0 };
            Boolean searched = LSearch("BANANA", 6, NULL, &found, names) && found.v == 1;
            short offset = 0, length = 0;
            LGetCellDataLocation(&offset, &length, (Cell){ 2, 0 }, names);
            ListBounds rows;
            GetListDataBounds(names, &rows);
            if (first != 0 || rows.bottom != 5 || heldLength != 6 || memcmp(held, "apples", 6) != 0 || !searched
                || offset != 12 || length != 6) {
                printf("LSetCell: the list's cells are wrong\n");
                failures++;
            }
            Rect third;
            LRect(&third, (Cell){ 2, 0 }, names);
            Point inThird = { (short)(third.top + 2), (short)(third.left + 2) };
            LSetSelect(true, (Cell){ 4, 0 }, names);
            Boolean twice = LClick(inThird, 0, names);
            Cell selected = { 0, 0 }, last = LLastClick(names);
            Boolean picked = LGetSelect(true, &selected, names) && selected.v == 2;
            Cell after = { 3, 0 };
            Boolean onlyIt = !LGetSelect(true, &after, names);
            if (third.top != 42 || twice || !picked || !onlyIt || last.v != 2) {
                printf("LClick: the wrong cells are selected\n");
                failures++;
            }
            // 48 points of 16-point rows show three; five rows scroll by two.
            LScroll(0, 9, names);
            ListBounds shown;
            GetListVisibleCells(names, &shown);
            Cell next = { 4, 0 };
            if (shown.top != 2 || shown.bottom != 5 || LNextCell(true, true, &next, names)) {
                printf("LScroll: the list scrolled wrong\n");
                failures++;
            }
            LDelRow(0, 0, names);
            GetListDataBounds(names, &rows);
            if (rows.bottom != 0) {
                printf("LDelRow: rows are left\n");
                failures++;
            }
            LDispose(names);
        }
        if (listWindow) DisposeWindow(listWindow);
    }
    {
        // A monostyled TextEdit record: text, typing, lines, places and the
        // private scrap.
        Rect editContent = { 60, 60, 260, 300 }, editRect = { 10, 10, 110, 110 };
        WindowRef editWindow = NULL;
        TEHandle edit = NULL;
        if (CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &editContent, &editWindow) == noError) {
            SetPortWindowPort(editWindow);
            edit = TENew(&editRect, &editRect);
        }
        if (!edit || (**edit).lineHeight <= 0 || (**edit).teLength != 0) {
            printf("TENew: no record, or no line height\n");
            failures++;
        } else {
            TESetText("hello", 5, edit);
            TEActivate(edit);
            TEKey('!', edit);
            TEKey(8, edit);
            TEKey(0x1C, edit);
            TEKey('X', edit);
            CharsHandle text = TEGetText(edit);
            if ((**edit).teLength != 6 || memcmp(*text, "hellXo", 6) != 0 || (**edit).selStart != 5 || (**edit).selEnd != 5) {
                printf("TEKey: the record's text is wrong\n");
                failures++;
            }
            // A return makes a second line; the offset at its start is past it.
            TESetSelect(6, 6, edit);
            TEKey('\r', edit);
            TEInsert("ab", 2, edit);
            short height = (**edit).lineHeight;
            Point second = TEGetPoint(7, edit);
            short under = TEGetOffset((Point){ (short)(10 + height + 1), 10 }, edit);
            if ((**edit).nLines != 2 || (**edit).lineStarts[1] != 7 || second.v != 10 + 2 * height || second.h != 10
                || under != 7 || TEGetHeight(2, 1, edit) != 2 * height) {
                printf("TEGetPoint: the record's lines are wrong\n");
                failures++;
            }
            // Cut the first word and paste it at the end.
            TESetSelect(0, 4, edit);
            RgnHandle hilite = NewRgn();
            Rect hiliteBounds = { 0, 0, 0, 0 };
            TEGetHiliteRgn(hilite, edit);
            GetRegionBounds(hilite, &hiliteBounds);
            TECut(edit);
            long cut = TEGetScrapLength();
            TESetSelect(32767, 32767, edit);
            TEPaste(edit);
            text = TEGetText(edit);
            if (cut != 4 || (**edit).teLength != 9 || memcmp(*text + 5, "hell", 4) != 0 || hiliteBounds.top != 10
                || hiliteBounds.right <= hiliteBounds.left) {
                printf("TECut: the private scrap is wrong\n");
                failures++;
            }
            DisposeRgn(hilite);
            TEDispose(edit);
        }
        if (editWindow) DisposeWindow(editWindow);
    }
    {
        // The clipboard's scrap: flavors, a promise kept, and TextEdit's
        // private scrap through it.
        ScrapRef clipboard = NULL;
        ClearCurrentScrap();
        GetCurrentScrap(&clipboard);
        char scrapText[8] = { 0 };
        Size scrapSize = 0, scrapRoom = sizeof scrapText;
        OSStatus putText = PutScrapFlavor(clipboard, kScrapFlavorTypeText, kScrapFlavorMaskNone, 5, "hello");
        OSStatus putAgain = PutScrapFlavor(clipboard, kScrapFlavorTypeText, kScrapFlavorMaskNone, 2, "hi");
        GetScrapFlavorSize(clipboard, kScrapFlavorTypeText, &scrapSize);
        GetScrapFlavorData(clipboard, kScrapFlavorTypeText, &scrapRoom, scrapText);
        if (putText != noError || putAgain != -4989 || scrapSize != 5 || scrapRoom != 5 || memcmp(scrapText, "hello", 5) != 0
            || PutScrapFlavor(NULL, kScrapFlavorTypeText, 0, 1, "x") != -4990) {
            printf("PutScrapFlavor: the clipboard's text is wrong\n");
            failures++;
        }
        unsigned char picture[4] = { 1, 2, 3, 4 }, pictureOut[4] = { 0 };
        Size pictureRoom = sizeof pictureOut;
        PutScrapFlavor(clipboard, kScrapFlavorTypePicture, kScrapFlavorMaskNone, kScrapFlavorSizeUnknown, NULL);
        OSStatus unkept = GetScrapFlavorData(clipboard, kScrapFlavorTypePicture, &pictureRoom, pictureOut);
        SetScrapPromiseKeeper(clipboard, KeepPicture, picture);
        pictureRoom = sizeof pictureOut;
        GetScrapFlavorData(clipboard, kScrapFlavorTypePicture, &pictureRoom, pictureOut);
        UInt32 flavorCount = 0, listed = 4;
        ScrapFlavorInfo flavorList[4];
        GetScrapFlavorCount(clipboard, &flavorCount);
        GetScrapFlavorInfoList(clipboard, &listed, flavorList);
        if (unkept != -4993 || promiseCalls != 1 || pictureRoom != 4 || memcmp(pictureOut, picture, 4) != 0 || flavorCount != 2
            || listed != 2 || flavorList[0].flavorType != kScrapFlavorTypeText || flavorList[1].flavorType != kScrapFlavorTypePicture) {
            printf("SetScrapPromiseKeeper: the promise is wrong\n");
            failures++;
        }
        // TextEdit's private scrap goes out to the clipboard and comes back.
        TESetScrapLength(0);
        OSStatus fromScrap = TEFromScrap();
        long fromLength = TEGetScrapLength();
        Handle teScrap = TEScrapHandle();
        ClearCurrentScrap();
        OSStatus toScrap = TEToScrap();
        scrapSize = 0;
        GetCurrentScrap(&clipboard);
        GetScrapFlavorSize(clipboard, kScrapFlavorTypeText, &scrapSize);
        if (fromScrap != noError || fromLength != 5 || memcmp(*teScrap, "hello", 5) != 0 || toScrap != noError || scrapSize != 5) {
            printf("TEFromScrap: the private scrap is wrong\n");
            failures++;
        }
        ClearCurrentScrap();
        if (TEFromScrap() != -102) {
            printf("TEFromScrap: an empty clipboard is not noTypeErr\n");
            failures++;
        }
        // One clipboard: what the Scrap Manager puts is on the clipboard pasteboard, and the other way.
        {
            extern OSStatus PasteboardCreate(CFStringRef name, PasteboardRef *pasteboard);
            extern UInt32 PasteboardSynchronize(PasteboardRef pasteboard);
            extern OSStatus PasteboardClear(PasteboardRef pasteboard);
            extern OSStatus PasteboardGetItemCount(PasteboardRef pasteboard, ItemCount *count);
            extern OSStatus PasteboardGetItemIdentifier(PasteboardRef pasteboard, CFIndex index, void **item);
            extern OSStatus PasteboardCopyItemFlavorData(PasteboardRef pasteboard, void *item, CFStringRef flavor, CFDataRef *data);
            extern OSStatus PasteboardPutItemFlavor(PasteboardRef pasteboard, void *item, CFStringRef flavor, CFDataRef data, UInt32 flags);
            CFStringRef boardName = CFStringCreateWithCString(NULL, "com.apple.pasteboard.clipboard", kCFStringEncodingUTF8);
            CFStringRef textFlavor = CFStringCreateWithCString(NULL, "com.apple.traditional-mac-plain-text", kCFStringEncodingUTF8);
            PasteboardRef board = NULL;
            OSStatus madeBoard = PasteboardCreate(boardName, &board);
            GetCurrentScrap(&clipboard);
            PutScrapFlavor(clipboard, kScrapFlavorTypeText, kScrapFlavorMaskNone, 4, "copy");
            // kPasteboardModified is 1 and kPasteboardClientIsOwner 2: the scrap's change is someone else's.
            UInt32 synchronized = board ? PasteboardSynchronize(board) : 0;
            ItemCount boardItems = 0;
            void *boardItem = NULL;
            CFDataRef copied = NULL;
            if (board) {
                PasteboardGetItemCount(board, &boardItems);
                PasteboardGetItemIdentifier(board, 1, &boardItem);
                PasteboardCopyItemFlavorData(board, boardItem, textFlavor, &copied);
            }
            if (madeBoard != noError || synchronized != 1 || boardItems != 1 || copied == NULL || CFDataGetLength(copied) != 4
                || memcmp(CFDataGetBytePtr(copied), "copy", 4) != 0) {
                printf("PutScrapFlavor: the clipboard pasteboard has %d items after it, synchronized %u\n", (int)boardItems, (unsigned)synchronized);
                failures++;
            }
            if (copied) CFRelease(copied);
            if (board) {
                CFDataRef pasted = CFDataCreate(NULL, (const UInt8 *)"paste", 5);
                PasteboardClear(board);
                GetCurrentScrap(&clipboard);
                OSStatus cleared = GetScrapFlavorSize(clipboard, kScrapFlavorTypeText, &scrapSize);
                OSStatus putFlavor = PasteboardPutItemFlavor(board, (void *)7, textFlavor, pasted, 0);
                scrapRoom = sizeof scrapText;
                OSStatus gotFlavor = GetScrapFlavorData(clipboard, kScrapFlavorTypeText, &scrapRoom, scrapText);
                if (cleared != -102 || putFlavor != noError || gotFlavor != noError || scrapRoom != 5 || memcmp(scrapText, "paste", 5) != 0) {
                    printf("PasteboardPutItemFlavor: the scrap has %d, %d, %d and %d bytes after it\n", (int)cleared, (int)putFlavor, (int)gotFlavor, (int)scrapRoom);
                    failures++;
                }
                // The text is the scrap's as Unicode text too, translated: kScrapFlavorMaskTranslated is 2.
                UniChar scrapUnicode[8] = { 0 };
                Size unicodeRoom = sizeof scrapUnicode;
                ScrapFlavorFlags unicodeFlags = 99;
                OSStatus gotFlags = GetScrapFlavorFlags(clipboard, kScrapFlavorTypeUnicode, &unicodeFlags);
                OSStatus gotUnicode = GetScrapFlavorData(clipboard, kScrapFlavorTypeUnicode, &unicodeRoom, scrapUnicode);
                if (gotFlags != noError || unicodeFlags != 2 || gotUnicode != noError || unicodeRoom != 10 || scrapUnicode[0] != 'p' || scrapUnicode[4] != 'e') {
                    printf("GetScrapFlavorData: the text as Unicode is %d, %d, flags %u and %d bytes\n", (int)gotFlags, (int)gotUnicode, (unsigned)unicodeFlags, (int)unicodeRoom);
                    failures++;
                }
                PasteboardClear(board);
                CFRelease(pasted);
                CFRelease(board);
            }
            CFRelease(textFlavor);
            CFRelease(boardName);
        }
    }
    {
        // Theme text: fonts, measuring, wrapping, cutting and drawing.
        Rect themeContent = { 60, 60, 260, 300 };
        WindowRef themeWindow = NULL;
        Str255 themeFontName;
        SInt16 themeFontSize = 0;
        Style themeFontStyle = 9;
        OSStatus fontStatus = GetThemeFont(kThemeSystemFont, -1, themeFontName, &themeFontSize, &themeFontStyle);
        if (fontStatus != noError || themeFontSize != 13 || themeFontStyle != 0 || themeFontName[0] == 0
            || GetThemeFont(9999, -1, themeFontName, &themeFontSize, &themeFontStyle) != -50) {
            printf("GetThemeFont: the system font is wrong\n");
            failures++;
        }
        if (CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &themeContent, &themeWindow) == noError) {
            SetPortWindowPort(themeWindow);
            UseThemeFont(kThemeSmallSystemFont, -1);
            GrafPtr themePort = NULL;
            GetPort(&themePort);
            CFStringRef words = CFStringCreateWithCString(NULL, "one two three four five six", kCFStringEncodingUTF8);
            Point one = { 0, 0 }, wrapped = { 0, 60 };
            SInt16 oneBaseline = 0, wrappedBaseline = 0;
            GetThemeTextDimensions(words, kThemeSystemFont, kThemeStateActive, false, &one, &oneBaseline);
            GetThemeTextDimensions(words, kThemeSystemFont, kThemeStateActive, true, &wrapped, &wrappedBaseline);
            if (GetPortTextSize(themePort) != 11 || one.v <= 0 || one.h <= 60 || oneBaseline >= 0 || wrapped.h != 60
                || wrapped.v < 2 * one.v || wrappedBaseline >= oneBaseline) {
                printf("GetThemeTextDimensions: the sizes are wrong\n");
                failures++;
            }
            CFMutableStringRef cut = CFStringCreateMutableCopy(NULL, 0, words);
            Boolean wasCut = false, shortCut = true;
            TruncateThemeText(cut, kThemeSystemFont, kThemeStateActive, 50, 0, &wasCut);
            Point cutSize = { 0, 0 };
            GetThemeTextDimensions(cut, kThemeSystemFont, kThemeStateActive, false, &cutSize, NULL);
            CFMutableStringRef fits = CFStringCreateMutableCopy(NULL, 0, CFSTR("hi"));
            TruncateThemeText(fits, kThemeSystemFont, kThemeStateActive, 200, 0, &shortCut);
            if (!wasCut || cutSize.h > 50 || CFStringGetLength(cut) >= CFStringGetLength(words) || shortCut
                || CFStringGetLength(fits) != 2) {
                printf("TruncateThemeText: the cut is wrong\n");
                failures++;
            }
            Rect themeBox = { 10, 10, 60, 70 };
            if (DrawThemeTextBox(words, kThemeSystemFont, kThemeStateActive, true, &themeBox, teJustCenter, NULL) != noError
                || GetPortTextSize(themePort) != 11) {
                printf("DrawThemeTextBox: drawing changed the port's font\n");
                failures++;
            }
            CFRelease(cut);
            CFRelease(fits);
            CFRelease(words);
            DisposeWindow(themeWindow);
        }
    }
    {
        // Title bar widgets, backgrounds, accents and cursors.
        Rect widgetContent = { 60, 40, 200, 260 }, widgetBounds = { 10, 10, 50, 80 };
        ThemeWindowMetrics widgetMetrics = { sizeof(ThemeWindowMetrics), 0, 50, 0 };
        WindowRef widgetWindow = NULL;
        CTabHandle accents = NULL;
        RGBColor widgetBack = { 0, 0, 0 }, widgetText = { 0xFFFF, 0xFFFF, 0xFFFF }, windowColor = { 0, 0, 0 };
        if (CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &widgetContent, &widgetWindow) == noError) {
            SetPortWindowPort(widgetWindow);
            OSStatus widgetDrawn = DrawThemeTitleBarWidget(kThemeDocumentWindow, &widgetContent, kThemeStateActive, &widgetMetrics,
                                                           kThemeWindowHasCloseBox, kThemeWidgetCloseBox);
            OSStatus badWidget = DrawThemeTitleBarWidget(kThemeDocumentWindow, &widgetContent, kThemeStateActive, &widgetMetrics,
                                                         kThemeWindowHasCloseBox, 3);
            OSStatus applied = ApplyThemeBackground(kThemeBackgroundPlacard, &widgetBounds, kThemeStateActive, 32, true);
            GetBackColor(&widgetBack);
            OSStatus textColored = SetThemeTextColorForWindow(widgetWindow, true, 32, true);
            GetForeColor(&widgetText);
            OSStatus windowBrush = SetThemeWindowBackground(widgetWindow, kThemeBrushDocumentWindowBackground, false);
            GetWindowContentColor(widgetWindow, &windowColor);
            if (widgetDrawn != noError || badWidget != -50 || applied != noError || widgetBack.red == 0 || textColored != noError
                || widgetText.red != 0 || windowBrush != noError || windowColor.red == 0
                || ApplyThemeBackground(0, &widgetBounds, kThemeStateActive, 32, true) != -50
                || DrawThemeMenuBackground(&widgetBounds, kThemeMenuTypePullDown) != noError
                || DrawThemeStandaloneNoGrowBox((Point){ 100, 100 }, kThemeGrowRight | kThemeGrowDown, false, kThemeStateActive) != noError
                || DrawThemeScrollBarDelimiters(kThemeDocumentWindow, &widgetContent, kThemeStateActive, 0) != noError
                || GetThemeAccentColors(&accents) != -30564 || SetThemeCursor(kThemeArrowCursor) != noError
                || SetThemeCursor(99) != -30565 || SetThemeWindowBackground(NULL, 1, false) != -5600
                || SetAnimatedThemeCursor(kThemeWatchCursor, 3) != noError
                || SetAnimatedThemeCursor(kThemeSpinningCursor, 0) != noError
                || SetAnimatedThemeCursor(kThemeArrowCursor, 0) != -30565 || SetAnimatedThemeCursor(99, 0) != -30565
                || !IsThemeInColor(1, false) || !IsThemeInColor(32, true) || IsValidAppearanceFileType(0x7468656D)) {
                printf("DrawThemeTitleBarWidget: the widgets and backgrounds are wrong\n");
                failures++;
            }
            // Drag highlighting is drawn in the theme's drag highlight brush.
            RGBColor dragHilite = { 0, 0, 0 }, dragBrush = { 1, 1, 1 };
            if (GetThemeBrushAsColor(kThemeBrushDragHilite, 32, true, &dragBrush) != noError
                || GetDragHiliteColor(widgetWindow, &dragHilite) != noError || dragHilite.red != dragBrush.red
                || dragHilite.green != dragBrush.green || dragHilite.blue != dragBrush.blue
                || GetDragHiliteColor(NULL, &dragHilite) != -5600 || GetDragHiliteColor(widgetWindow, NULL) != -50) {
                printf("GetDragHiliteColor: the color is not the theme's\n");
                failures++;
            }
            DisposeWindow(widgetWindow);
        }
    }
    {
        // A styled TextEdit record: runs, the style record, continuous
        // styles, typing in the null style, and style scraps.
        Rect styledContent = { 60, 60, 260, 300 }, styledRect = { 10, 10, 110, 200 };
        WindowRef styledWindow = NULL;
        TEHandle styled = NULL;
        if (CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &styledContent, &styledWindow) == noError) {
            SetPortWindowPort(styledWindow);
            styled = TEStyleNew(&styledRect, &styledRect);
        }
        if (!styled || (**styled).txSize != -1 || TEGetStyleHandle(styled) == NULL) {
            printf("TEStyleNew: no styled record\n");
            failures++;
        } else {
            TESetText("plain bold", 10, styled);
            TESetSelect(6, 10, styled);
            TextStyle boldStyle = { 0, 1, 24, { 0, 0, 0 } };
            TESetStyle(doFace | doSize, &boldStyle, false, styled);
            TextStyle found;
            short foundHeight = 0, foundAscent = 0, plainHeight = 0;
            TEGetStyle(7, &found, &foundHeight, &foundAscent, styled);
            TEGetStyle(1, NULL, &plainHeight, NULL, styled);
            TEStyleHandle styleRecord = TEGetStyleHandle(styled);
            if (TENumStyles(0, 10, styled) != 2 || found.tsFace != 1 || found.tsSize != 24 || foundHeight <= plainHeight
                || (**styleRecord).nRuns != 2 || (**styleRecord).nStyles != 2 || (**styleRecord).runs[1].startChar != 6
                || (**styleRecord).runs[2].startChar != 11 || (*(**styleRecord).lhTab)[0].lhHeight != foundHeight) {
                printf("TESetStyle: the runs are wrong\n");
                failures++;
            }
            short continuousMode = doAll;
            TextStyle continuous;
            TESetSelect(0, 10, styled);
            Boolean allSame = TEContinuousStyle(&continuousMode, &continuous, styled);
            if (allSame || (continuousMode & doSize) || !(continuousMode & doFont)) {
                printf("TEContinuousStyle: the selection's styles are wrong\n");
                failures++;
            }
            // Typing at an insertion point after setting a style uses it.
            TESetSelect(0, 0, styled);
            TextStyle italicStyle = { 0, 2, 0, { 0, 0, 0 } };
            TESetStyle(doFace, &italicStyle, false, styled);
            TEKey('x', styled);
            TEGetStyle(0, &found, NULL, NULL, styled);
            StScrpHandle styleScrap = NULL;
            TESetSelect(0, 11, styled);
            styleScrap = TEGetStyleScrapHandle(styled);
            if (found.tsFace != 2 || TENumStyles(0, 11, styled) != 3 || !styleScrap || (**styleScrap).scrpNStyles != 3) {
                printf("TEKey: the null style is wrong\n");
                failures++;
            }
            // Styled text inserted at the end keeps its scrap's runs.
            TESetSelect(11, 11, styled);
            TEStyleInsert("xyz", 3, styleScrap, styled);
            TEGetStyle(11, &found, NULL, NULL, styled);
            if ((**styled).teLength != 14 || found.tsFace != 2) {
                printf("TEStyleInsert: the inserted runs are wrong\n");
                failures++;
            }
            DisposeHandle((Handle)styleScrap);
            TEDispose(styled);
        }
        if (styledWindow) DisposeWindow(styledWindow);
    }
    {
        // Text Services Manager documents: made, activated one at a time,
        // their properties, and deleted; and no text services to list.
        OSType tsmTypes[1] = { kUnicodeDocument };
        TSMDocumentID tsmFirst = NULL, tsmSecond = NULL;
        OSErr tsmMade = NewTSMDocument(1, tsmTypes, &tsmFirst, (SRefCon)0x1234);
        NewTSMDocument(0, NULL, &tsmSecond, NULL);
        SRefCon tsmRefCon = NULL;
        UInt32 tsmSize = 0;
        OSStatus tsmRead = TSMGetDocumentProperty(tsmFirst, kTSMDocumentRefconPropertyTag, sizeof tsmRefCon, &tsmSize, &tsmRefCon);
        if (tsmMade != noError || !tsmFirst || !tsmSecond || tsmFirst == tsmSecond || tsmRead != noError
            || tsmSize != sizeof tsmRefCon || tsmRefCon != (SRefCon)0x1234) {
            printf("NewTSMDocument: the documents are wrong\n");
            failures++;
        }
        ActivateTSMDocument(tsmFirst);
        TSMDocumentID tsmActive = TSMGetActiveDocument();
        ActivateTSMDocument(tsmSecond);
        if (tsmActive != tsmFirst || TSMGetActiveDocument() != tsmSecond || DeactivateTSMDocument(tsmSecond) != noError
            || TSMGetActiveDocument() != NULL || UseInputWindow(tsmFirst, true) != noError
            || FixTSMDocument(tsmFirst) != noError) {
            printf("ActivateTSMDocument: the active document is wrong\n");
            failures++;
        }
        if (DeleteTSMDocument(tsmFirst) != noError || DeleteTSMDocument(tsmFirst) != -2505
            || ActivateTSMDocument(tsmFirst) != -2505 || DeleteTSMDocument(tsmSecond) != noError) {
            printf("DeleteTSMDocument: a deleted document is still valid\n");
            failures++;
        }
        TextServiceListHandle tsmServices = NULL;
        SInt32 tsmSeed = 7;
        ScriptLanguageRecord tsmLanguage = { 9, 9 };
        Component tsmMethod = (Component)1;
        if (GetServiceList(1, tsmTypes, &tsmServices, &tsmSeed) != noError || !tsmServices
            || (**tsmServices).fTextServiceCount != 0 || GetTextServiceLanguage(&tsmLanguage) != noError
            || tsmLanguage.fScript != 0 || GetDefaultInputMethod(&tsmMethod, &tsmLanguage) != -2524 || tsmMethod != NULL
            || IsTextServiceSelected(NULL)) {
            printf("GetServiceList: text services are wrong\n");
            failures++;
        }
        if (tsmServices) DisposeHandle((Handle)tsmServices);
        // No instance is a text service's: badComponentInstance, 0x80008001.
        ScriptLanguageSupportHandle tsmScripts = NULL;
        CFArrayRef tsmPaletteMenu = NULL;
        if (GetScriptLanguageSupport(NULL, &tsmScripts) != (ComponentResult)0x80008001 || FixTextService(NULL) != (ComponentResult)0x80008001
            || InputModePaletteItemHit(NULL, 1, 0) != (ComponentResult)0x80008001
            || GetInputModePaletteMenu(NULL, 1, &tsmPaletteMenu) != (ComponentResult)0x80008001 || tsmScripts || tsmPaletteMenu) {
            printf("FixTextService: a call to no text service did not fail\n");
            failures++;
        }
    }
    {
        // An MLTE object: data, style runs, find, typing and undo, the
        // clipboard, and echo mode.
        Rect mlteContent = { 80, 80, 280, 360 };
        WindowRef mlteWindow = NULL;
        TXNObject mlte = NULL;
        TXNInitTextension(NULL, 0, 0);
        if (CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &mlteContent, &mlteWindow) == noError
            && TXNCreateObject(NULL, 0, &mlte) == noError) {
            TXNAttachObjectToWindowRef(mlte, mlteWindow);
        }
        if (!mlte || TXNGetWindowRef(mlte) != mlteWindow) {
            printf("TXNCreateObject: no object\n");
            failures++;
        } else {
            OSStatus setStatus = TXNSetData(mlte, kTXNTextData, "hello world", 11, kTXNStartOffset, kTXNEndOffset);
            TXNTypeAttributes boldFace = { kTXNQDFontStyleAttribute, kTXNQDFontStyleAttributeSize, { 0 } };
            boldFace.data.dataValue = 1;
            OSStatus styleStatus = TXNSetTypeAttributes(mlte, 1, &boldFace, 6, 11);
            ItemCount mlteRuns = 0;
            TXNCountRunsInRange(mlte, kTXNStartOffset, kTXNEndOffset, &mlteRuns);
            TXNOffset runStart = 0, runEnd = 0;
            TXNDataType runType = 0;
            TXNTypeAttributes runFace = { kTXNQDFontStyleAttribute, kTXNQDFontStyleAttributeSize, { 0 } };
            OSStatus runStatus = TXNGetIndexedRunInfoFromRange(mlte, 1, kTXNStartOffset, kTXNEndOffset, &runStart, &runEnd,
                                                               &runType, 1, &runFace);
            if (setStatus != noError || styleStatus != noError || TXNDataSize(mlte) != 22 || mlteRuns != 2
                || runStatus != noError || runStart != 6 || runEnd != 11 || runType != kTXNTextData || runFace.data.dataValue != 1) {
                printf("TXNSetTypeAttributes: the runs are wrong\n");
                failures++;
            }
            TXNSetSelection(mlte, kTXNStartOffset, kTXNEndOffset);
            TXNContinuousFlags mlteFlags = 0;
            TXNTypeAttributes asked[2] = {
                { kTXNQDFontFamilyIDAttribute, kTXNQDFontFamilyIDAttributeSize, { 0 } },
                { kTXNQDFontStyleAttribute, kTXNQDFontStyleAttributeSize, { 0 } },
            };
            TXNGetContinuousTypeAttributes(mlte, &mlteFlags, 2, asked);
            TXNMatchTextRecord wanted = { "WORLD", 5, 0 };
            TXNOffset matchStart = 0, matchEnd = 0;
            OSStatus findStatus = TXNFind(mlte, &wanted, kTXNTextData, kTXNIgnoreCaseMask, kTXNStartOffset, kTXNEndOffset,
                                          NULL, NULL, &matchStart, &matchEnd);
            OSStatus missStatus = TXNFind(mlte, &wanted, kTXNTextData, 0, kTXNStartOffset, kTXNEndOffset, NULL, NULL,
                                          &matchStart, &matchEnd);
            if (!(mlteFlags & kTXNFontContinuousMask) || (mlteFlags & kTXNStyleContinuousMask) || findStatus != noError
                || matchStart != 6 || matchEnd != 11 || missStatus != -22008) {
                printf("TXNFind: the matches are wrong\n");
                failures++;
            }
            // Typing at the end is one undoable step.
            TXNFocus(mlte, true);
            TXNSetSelection(mlte, kTXNEndOffset, kTXNEndOffset);
            EventRecord typed = { keyDown, '!', 0, { 0, 0 }, 0 };
            TXNKeyDown(mlte, &typed);
            TXNKeyDown(mlte, &typed);
            TXNActionKey undoKey = 99;
            Boolean undoable = TXNCanUndo(mlte, &undoKey);
            ByteCount typedSize = TXNDataSize(mlte);
            TXNUndo(mlte);
            if (!undoable || undoKey != kTXNTypingAction || typedSize != 26 || TXNDataSize(mlte) != 22
                || TXNGetChangeCount(mlte) != 1) {
                printf("TXNUndo: the typing is wrong\n");
                failures++;
            }
            // Copying the first word and pasting it at the end.
            TXNSetSelection(mlte, 0, 5);
            OSStatus copyStatus = TXNCopy(mlte);
            Boolean pastable = TXNIsScrapPastable();
            TXNSetSelection(mlte, kTXNEndOffset, kTXNEndOffset);
            TXNPaste(mlte);
            Handle mlteData = NULL;
            OSStatus dataStatus = TXNGetDataEncoded(mlte, kTXNStartOffset, kTXNEndOffset, &mlteData, kTXNTextData);
            if (copyStatus != noError || !pastable || dataStatus != noError || !mlteData || GetHandleSize(mlteData) != 16
                || memcmp(*mlteData, "hello worldhello", 16) != 0) {
                printf("TXNPaste: the text is wrong\n");
                failures++;
            }
            if (mlteData) DisposeHandle(mlteData);
            // One object stands for the text to accessibility, and takes handlers as any object does.
            HIObjectRef accessible = NULL, accessibleAgain = NULL, noAccessible = (HIObjectRef)mlte;
            if (TXNGetAccessibilityHIObject(mlte, &accessible) != 0 || accessible == NULL
                || TXNGetAccessibilityHIObject(mlte, &accessibleAgain) != 0 || accessibleAgain != accessible
                || HIObjectGetEventTarget(accessible) == NULL
                || TXNGetAccessibilityHIObject(NULL, &noAccessible) != -50 || noAccessible != NULL
                || TXNGetAccessibilityHIObject(mlte, NULL) != -50) {
                printf("TXNGetAccessibilityHIObject: the text has no object of its own\n");
                failures++;
            }
            // Echo mode hides the text from the clipboard.
            TXNEchoMode(mlte, 0x2022, 0, true);
            TXNSelectAll(mlte);
            ItemCount mlteLines = 0;
            TXNGetLineCount(mlte, &mlteLines);
            if (TXNCopy(mlte) != -22014 || mlteLines != 1) {
                printf("TXNEchoMode: copying isn't refused\n");
                failures++;
            }
            TXNDeleteObject(mlte);
        }
        if (mlteWindow) DisposeWindow(mlteWindow);
    }
    {
        // The Drag Manager: items and flavors, a promise, and a drag that
        // is dropped where it began, on a window with handlers.
        DragRef drag = NULL;
        UInt16 dragCount = 0;
        DragItemRef dragItem = NULL;
        FlavorType dragType = 0;
        FlavorFlags dragFlags = 0;
        char dragData[8] = { 0 };
        Size dragSize = 2;
        if (NewDrag(&drag) != noError || !drag || AddDragItemFlavor(drag, (DragItemRef)5, 'TEXT', "hello", 5, 0) != noError
            || AddDragItemFlavor(drag, (DragItemRef)9, 'PICT', NULL, 0, flavorSenderOnly) != noError
            || AddDragItemFlavor(drag, (DragItemRef)5, 'TEXT', "again", 5, 0) != -1853
            || CountDragItems(drag, &dragCount) != noError || dragCount != 2
            || GetDragItemReferenceNumber(drag, 2, &dragItem) != noError || dragItem != (DragItemRef)9
            || GetDragItemReferenceNumber(drag, 3, &dragItem) != -1851
            || GetFlavorType(drag, (DragItemRef)5, 1, &dragType) != noError || dragType != 'TEXT'
            || GetFlavorType(drag, (DragItemRef)5, 2, &dragType) != -1852
            || GetFlavorFlags(drag, (DragItemRef)9, 'PICT', &dragFlags) != noError || dragFlags != (flavorSenderOnly | flavorDataPromised)
            || GetFlavorData(drag, (DragItemRef)5, 'TEXT', dragData, &dragSize, 3) != noError || dragSize != 2 || memcmp(dragData, "lo", 2) != 0) {
            printf("AddDragItemFlavor: the items and flavors are wrong\n");
            failures++;
        }
        dragSize = 0;
        OSErr dragUnsent = GetFlavorDataSize(drag, (DragItemRef)9, 'PICT', &dragSize);
        SetDragSendProc(drag, SendPromised, NULL);
        if (dragUnsent != -1854 || GetFlavorDataSize(drag, (DragItemRef)9, 'PICT', &dragSize) != noError || dragSize != 4 || dragSends != 1
            || GetFlavorDataSize(drag, (DragItemRef)9, 'PICT', &dragSize) != noError || dragSends != 1) {
            printf("SetDragSendProc: promised data is wrong\n");
            failures++;
        }
        Rect dragContent = { 80, 80, 280, 360 };
        Rect dragBounds = { 100, 100, 120, 140 }, dragNow = { 0, 0, 0, 0 };
        WindowRef dragWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &dragContent, &dragWindow);
        ShowWindow(dragWindow);
        EventRecord dragDown;
        memset(&dragDown, 0, sizeof dragDown);
        dragDown.what = mouseDown;
        dragDown.where.v = 150;
        dragDown.where.h = 200;
        dragDown.modifiers = shiftKey;
        Point dragMouse = { 1, 1 }, dragOrigin = { 1, 1 };
        SInt16 dragDownModifiers = 0;
        DragActions dragAction = 0;
        SetDragItemBounds(drag, (DragItemRef)5, &dragBounds);
        OSErr dragUnhandled = TrackDrag(drag, &dragDown, NULL);
        if (InstallTrackingHandler(NoteDragMessage, dragWindow, NULL) != noError
            || InstallTrackingHandler(NoteDragMessage, dragWindow, NULL) != -1855
            || InstallReceiveHandler(TakeDrop, NULL, NULL) != noError
            || RemoveReceiveHandler(TakeDrop, dragWindow) != -1856) {
            printf("InstallTrackingHandler: the handlers are wrong\n");
            failures++;
        }
        OSErr dragTaken = TrackDrag(drag, &dragDown, NULL);
        GetDragMouse(drag, &dragMouse, NULL);
        GetDragOrigin(drag, &dragOrigin);
        GetDragModifiers(drag, NULL, &dragDownModifiers, NULL);
        GetDragDropAction(drag, &dragAction);
        GetDragItemBounds(drag, (DragItemRef)5, &dragNow);
        if (dragUnhandled != -1857 || dragTaken != noError || dragReceives != 1 || dragMessageCount < 5
            || dragMessages[0] != kDragTrackingEnterHandler || dragMessages[1] != kDragTrackingEnterWindow
            || dragMessages[2] != kDragTrackingInWindow || dragMessages[dragMessageCount - 2] != kDragTrackingLeaveWindow
            || dragMessages[dragMessageCount - 1] != kDragTrackingLeaveHandler
            || dragDropAttributes != (kDragInsideSenderApplication | kDragInsideSenderWindow)
            || dragMouse.v != 150 || dragMouse.h != 200 || dragOrigin.v != 150 || dragDownModifiers != shiftKey
            || dragAction != kDragActionCopy || dragNow.top != 100 || dragNow.right != 140) {
            printf("TrackDrag: the drop is wrong (%d, %d, %d receives, %d messages)\n", dragUnhandled, dragTaken,
                   dragReceives, dragMessageCount);
            failures++;
        }
        dragReceiveResult = -1;
        if (TrackDrag(drag, &dragDown, NULL) != -128 || RemoveTrackingHandler(NoteDragMessage, dragWindow) != noError
            || RemoveReceiveHandler(TakeDrop, NULL) != noError || DisposeDrag(drag) != noError || DisposeDrag(drag) != -1850
            || CountDragItems(drag, &dragCount) != -1850) {
            printf("DisposeDrag: a refused drop or a disposed drag is wrong\n");
            failures++;
        }
        if (dragWindow) DisposeWindow(dragWindow);
    }
    {
        // The controls that show something: their kinds, values and
        // settings, and that they draw.
        Rect showContent = { 80, 80, 280, 360 };
        WindowRef showWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &showContent, &showWindow);
        Rect showLine = { 10, 10, 13, 200 }, showBar = { 20, 10, 34, 200 }, showArrows = { 40, 10, 62, 23 };
        Rect showTriangle = { 40, 40, 52, 52 }, showPlacard = { 70, 10, 90, 100 }, showHeader = { 100, 10, 120, 200 };
        Rect showChasing = { 130, 10, 146, 26 };
        ControlRef showSeparator = NULL, showProgress = NULL, showLittle = NULL, showDisclosure = NULL, showPlate = NULL;
        ControlRef showHead = NULL, showSpin = NULL;
        ControlKind showKind = { 0, 0 };
        SInt32 showIncrement = 0;
        Boolean showIndeterminate = false;
        SInt16 showLast = 0;
        Size showSize = 0;
        if (CreateSeparatorControl(showWindow, &showLine, &showSeparator) != noError || !showSeparator
            || GetControlKind(showSeparator, &showKind) != noError || showKind.kind != kControlKindSeparator
            || CreatePlacardControl(showWindow, &showPlacard, &showPlate) != noError
            || CreateWindowHeaderControl(showWindow, &showHeader, true, &showHead) != noError
            || GetControlKind(showHead, &showKind) != noError || showKind.kind != kControlKindWindowHeader
            || CreateChasingArrowsControl(showWindow, &showChasing, &showSpin) != noError || !showSpin) {
            printf("CreateSeparatorControl: the controls are wrong\n");
            failures++;
        }
        if (CreateProgressBarControl(showWindow, &showBar, 40, 0, 100, true, &showProgress) != noError
            || GetControl32BitValue(showProgress) != 40 || GetControl32BitMaximum(showProgress) != 100
            || GetControlData(showProgress, 0, kControlProgressBarIndeterminateTag, sizeof showIndeterminate,
                              &showIndeterminate, &showSize) != noError || !showIndeterminate || showSize != 1
            || GetControlKind(showProgress, &showKind) != noError || showKind.kind != kControlKindProgressBar) {
            printf("CreateProgressBarControl: the bar is wrong\n");
            failures++;
        }
        if (CreateLittleArrowsControl(showWindow, &showArrows, 5, 0, 10, 2, &showLittle) != noError
            || GetControl32BitValue(showLittle) != 5
            || GetControlData(showLittle, 0, kControlLittleArrowsIncrementValueTag, sizeof showIncrement, &showIncrement,
                              &showSize) != noError || showIncrement != 2 || showSize != 4
            || GetControlData(showLittle, 0, kControlLittleArrowsIncrementValueTag, 2, &showIncrement, &showSize) != -30591
            || GetControlData(showLittle, 0, kControlProgressBarIndeterminateTag, 1, &showIndeterminate, &showSize) != -30581) {
            printf("CreateLittleArrowsControl: the arrows are wrong\n");
            failures++;
        }
        if (CreateDisclosureTriangleControl(showWindow, &showTriangle, kControlDisclosureTrianglePointRight, NULL, 1, false,
                                            true, &showDisclosure) != noError
            || GetControl32BitValue(showDisclosure) != 1 || SetDisclosureTriangleLastValue(showDisclosure, 1) != noError
            || GetControlData(showDisclosure, 0, kControlTriangleLastValueTag, sizeof showLast, &showLast, &showSize) != noError
            || showLast != 1 || SetDisclosureTriangleLastValue(showLittle, 1) != -30581
            || GetControlKind(showDisclosure, &showKind) != noError || showKind.kind != kControlKindDisclosureTriangle) {
            printf("CreateDisclosureTriangleControl: the triangle is wrong\n");
            failures++;
        }
        if (HIDisclosureTriangleGetDisplaysTitle(showDisclosure) || HIDisclosureTriangleSetDisplaysTitle(showDisclosure, 1) != noError
            || !HIDisclosureTriangleGetDisplaysTitle(showDisclosure) || HIDisclosureTriangleSetDisplaysTitle(showLittle, 1) == noError) {
            printf("HIDisclosureTriangleSetDisplaysTitle: not kept\n");
            failures++;
        }
        DrawControls(showWindow);
        if (showWindow) DisposeWindow(showWindow);
    }
    {
        // A slider and a pop-up arrow: their kinds and settings.
        Rect slideContent = { 80, 80, 280, 360 };
        WindowRef slideWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &slideContent, &slideWindow);
        Rect slideBounds = { 20, 20, 46, 220 }, arrowBounds = { 60, 20, 72, 32 };
        ControlRef slide = NULL, arrow = NULL, noArrow = NULL;
        ControlKind slideKind = { 0, 0 };
        if (CreateSliderControl(slideWindow, &slideBounds, 30, 0, 100, kControlSliderPointsUpOrLeft, 5, false, NULL, &slide) != noError
            || !slide || GetControl32BitValue(slide) != 30 || GetControl32BitMaximum(slide) != 100
            || HISliderGetThumbOrientation(slide) != kControlSliderPointsUpOrLeft || HISliderGetTickMarkCount(slide) != 5
            || HISliderSetThumbOrientation(slide, kControlSliderDoesNotPoint) != noError
            || HISliderGetThumbOrientation(slide) != kControlSliderDoesNotPoint
            || HISliderSetThumbOrientation(slide, 9) != parameterError
            || HISliderSetTickMarkCount(slide, 11) != noError || HISliderGetTickMarkCount(slide) != 11
            || GetControlKind(slide, &slideKind) != noError || slideKind.kind != kControlKindSlider) {
            printf("CreateSliderControl: the slider is wrong\n");
            failures++;
        }
        if (CreatePopupArrowControl(slideWindow, &arrowBounds, kControlPopupArrowOrientationSouth, kControlPopupArrowSizeSmall,
                                    &arrow) != noError || !arrow
            || GetControlKind(arrow, &slideKind) != noError || slideKind.kind != kControlKindPopupArrow
            || CreatePopupArrowControl(slideWindow, &arrowBounds, 7, 0, &noArrow) != parameterError
            || HISliderSetTickMarkCount(arrow, 3) != parameterError || HISliderGetTickMarkCount(arrow) != 0) {
            printf("CreatePopupArrowControl: the arrow is wrong\n");
            failures++;
        }
        DrawControls(slideWindow);
        if (slideWindow) DisposeWindow(slideWindow);
    }
    {
        // A radio group keeps one of its buttons on; a checkbox group box
        // has a value.
        Rect groupContent = { 80, 80, 320, 380 };
        WindowRef groupWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &groupContent, &groupWindow);
        ControlRef groupRoot = NULL, radios = NULL, radioOne = NULL, radioTwo = NULL, checkGroup = NULL, indexed = NULL;
        CreateRootControl(groupWindow, &groupRoot);
        Rect radiosBounds = { 10, 10, 60, 200 }, oneBounds = { 10, 10, 28, 200 }, twoBounds = { 30, 10, 48, 200 };
        Rect checkBounds = { 80, 10, 200, 280 };
        ControlKind groupKind = { 0, 0 };
        if (CreateRadioGroupControl(groupWindow, &radiosBounds, &radios) != noError || !radios
            || CreateRadioButtonControl(groupWindow, &oneBounds, CFSTR("One"), 0, false, &radioOne) != noError
            || CreateRadioButtonControl(groupWindow, &twoBounds, CFSTR("Two"), 0, false, &radioTwo) != noError
            || EmbedControl(radioOne, radios) != noError || EmbedControl(radioTwo, radios) != noError
            || GetControl32BitMaximum(radios) != 2 || GetControl32BitValue(radios) != 0) {
            printf("CreateRadioGroupControl: the group is wrong\n");
            failures++;
        } else {
            SetControl32BitValue(radios, 2);
            if (GetControl32BitValue(radioTwo) != 1 || GetControl32BitValue(radioOne) != 0
                || GetIndexedSubControl(radios, 2, &indexed) != noError || indexed != radioTwo
                || GetControlKind(radios, &groupKind) != noError || groupKind.kind != kControlKindRadioGroup) {
                printf("CreateRadioGroupControl: the chosen button is wrong\n");
                failures++;
            }
            SetControl32BitValue(radios, 1);
            DisposeControl(radioOne);
            if (GetControl32BitMaximum(radios) != 1 || GetControl32BitValue(radios) != 0) {
                printf("CreateRadioGroupControl: the group kept a button that left\n");
                failures++;
            }
        }
        if (CreateCheckGroupBoxControl(groupWindow, &checkBounds, CFSTR("Options"), 1, true, true, &checkGroup) != noError
            || !checkGroup || GetControl32BitValue(checkGroup) != 1 || GetControl32BitMaximum(checkGroup) != 1
            || GetControlKind(checkGroup, &groupKind) != noError || groupKind.kind != kControlKindCheckGroupBox) {
            printf("CreateCheckGroupBoxControl: the box is wrong\n");
            failures++;
        }
        DrawControls(groupWindow);
        if (groupWindow) DisposeWindow(groupWindow);
    }
    {
        // An image well, a picture control and an icon control: their
        // kinds, their content, and a picture drawn from a handle.
        static const unsigned char pictureBytes[] = {
            0, 0, 0, 0, 0, 0, 0, 10, 0, 20, 0x00, 0x11, 0x02, 0xFF, 0x0C, 0x00,
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
            0x00, 0x31, 0, 0, 0, 0, 0, 10, 0, 20, 0x00, 0xFF
        };
        Rect imageContent = { 80, 80, 320, 380 };
        WindowRef imageWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &imageContent, &imageWindow);
        Handle pictureData = NewHandle(sizeof pictureBytes);
        if (pictureData && *pictureData) memcpy(*pictureData, pictureBytes, sizeof pictureBytes);
        ControlButtonContentInfo pictureContent, iconContent, readContent;
        memset(&pictureContent, 0, sizeof pictureContent);
        memset(&iconContent, 0, sizeof iconContent);
        memset(&readContent, 0, sizeof readContent);
        pictureContent.contentType = kControlContentPictHandle;
        pictureContent.u.iconRef = (IconRef)pictureData;
        iconContent.contentType = kControlContentIconRef;
        Rect wellBounds = { 10, 10, 60, 60 }, pictureBounds = { 10, 80, 60, 180 }, iconBounds = { 80, 10, 112, 42 };
        ControlRef well = NULL, pictureControl = NULL, iconControl = NULL, noPicture = NULL;
        ControlKind imageKind = { 0, 0 };
        Handle readHandle = NULL;
        Size readSize = 0;
        if (CreateImageWellControl(imageWindow, &wellBounds, &pictureContent, &well) != noError || !well
            || GetControlKind(well, &imageKind) != noError || imageKind.kind != kControlKindImageWell
            || GetImageWellContentInfo(well, &readContent) != noError
            || readContent.contentType != kControlContentPictHandle || readContent.u.iconRef != (IconRef)pictureData
            || SetImageWellTransform(well, 1) != noError
            || SetImageWellContentInfo(well, &iconContent) != noError
            || GetImageWellContentInfo(well, &readContent) != noError || readContent.contentType != kControlContentIconRef
            || CreateImageWellControl(imageWindow, &wellBounds, NULL, &noPicture) != parameterError) {
            printf("CreateImageWellControl: the well is wrong\n");
            failures++;
        }
        if (CreatePictureControl(imageWindow, &pictureBounds, &pictureContent, false, &pictureControl) != noError
            || !pictureControl || GetControlKind(pictureControl, &imageKind) != noError
            || imageKind.kind != kControlKindPicture
            || GetControlData(pictureControl, 0, kControlPictureHandleTag, sizeof readHandle, &readHandle, &readSize) != noError
            || readHandle != pictureData || readSize != sizeof readHandle
            || CreatePictureControl(imageWindow, &pictureBounds, &iconContent, false, &noPicture) != parameterError
            || GetImageWellContentInfo(pictureControl, &readContent) != -30581) {
            printf("CreatePictureControl: the picture control is wrong\n");
            failures++;
        }
        if (CreateIconControl(imageWindow, &iconBounds, &iconContent, true, &iconControl) != noError || !iconControl
            || GetControlKind(iconControl, &imageKind) != noError || imageKind.kind != kControlKindIcon) {
            printf("CreateIconControl: the icon control is wrong\n");
            failures++;
        }
        DrawControls(imageWindow);
        if (imageWindow) DisposeWindow(imageWindow);
        if (pictureData) DisposeHandle(pictureData);
    }
    {
        // A bevel button: its kind, and the settings it keeps.
        Rect bevelContent = { 80, 80, 320, 380 };
        WindowRef bevelWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &bevelContent, &bevelWindow);
        Rect bevelBounds = { 10, 10, 50, 110 };
        ControlRef bevel = NULL, noBevel = NULL;
        ControlKind bevelKind = { 0, 0 };
        ControlButtonContentInfo bevelInfo, bevelRead;
        memset(&bevelInfo, 0, sizeof bevelInfo);
        memset(&bevelRead, 0xFF, sizeof bevelRead);
        bevelInfo.contentType = kControlContentIconRef;
        MenuItemIndex bevelItem = 9;
        MenuHandle bevelMenu = (MenuHandle)1;
        SInt16 bevelPlace = 0;
        Size bevelSize = 0;
        if (CreateBevelButtonControl(bevelWindow, &bevelBounds, CFSTR("Tool"), kControlBevelButtonNormalBevel,
                                     kControlBehaviorToggles, NULL, 0, 0, 0, &bevel) != noError || !bevel
            || GetControlKind(bevel, &bevelKind) != noError || bevelKind.kind != kControlKindBevelButton
            || GetControl32BitMaximum(bevel) != 1 || GetControl32BitValue(bevel) != 0
            || GetBevelButtonContentInfo(bevel, &bevelRead) != noError || bevelRead.contentType != kControlContentTextOnly
            || SetBevelButtonContentInfo(bevel, &bevelInfo) != noError
            || GetBevelButtonContentInfo(bevel, &bevelRead) != noError || bevelRead.contentType != kControlContentIconRef
            || GetBevelButtonMenuValue(bevel, &bevelItem) != noError || bevelItem != 0
            || SetBevelButtonMenuValue(bevel, 3) != noError
            || GetBevelButtonMenuValue(bevel, &bevelItem) != noError || bevelItem != 3
            || GetBevelButtonMenuHandle(bevel, &bevelMenu) != noError || bevelMenu != NULL
            || SetBevelButtonTransform(bevel, 1) != noError
            || SetBevelButtonGraphicAlignment(bevel, kControlBevelButtonAlignLeft, 2, 3) != noError
            || SetBevelButtonTextAlignment(bevel, kControlBevelButtonAlignTextCenter, 1) != noError
            || SetBevelButtonTextPlacement(bevel, kControlBevelButtonPlaceBelowGraphic) != noError
            || GetControlData(bevel, 0, kControlBevelButtonTextPlaceTag, sizeof bevelPlace, &bevelPlace, &bevelSize) != noError
            || bevelPlace != kControlBevelButtonPlaceBelowGraphic) {
            printf("CreateBevelButtonControl: the button is wrong\n");
            failures++;
        }
        if (CreateBevelButtonControl(bevelWindow, &bevelBounds, NULL, 7, 0, NULL, 0, 0, 0, &noBevel) != parameterError) {
            printf("CreateBevelButtonControl: a thickness that isn't one was taken\n");
            failures++;
        }
        DrawControls(bevelWindow);
        if (bevelWindow) DisposeWindow(bevelWindow);
    }
    {
        // A tabs control: its tabs, the one in front, and its content.
        Rect tabsContent = { 80, 80, 380, 480 };
        WindowRef tabsWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &tabsContent, &tabsWindow);
        Rect tabsBounds = { 10, 10, 210, 310 }, tabsInside = { 0, 0, 0, 0 };
        ControlTabEntry tabEntries[3] = {
            { NULL, CFSTR("One"), true }, { NULL, CFSTR("Two"), true }, { NULL, CFSTR("Three"), false }
        };
        ControlRef tabs = NULL, noTabs = NULL;
        ControlKind tabsKind = { 0, 0 };
        if (CreateTabsControl(tabsWindow, &tabsBounds, kControlTabSizeLarge, kControlTabDirectionNorth, 3, tabEntries,
                              &tabs) != noError || !tabs
            || GetControlKind(tabs, &tabsKind) != noError || tabsKind.kind != kControlKindTabs
            || GetControl32BitMaximum(tabs) != 3 || GetControl32BitValue(tabs) != 1
            || GetTabContentRect(tabs, &tabsInside) != noError
            || tabsInside.top <= tabsBounds.top || tabsInside.bottom > tabsBounds.bottom
            || tabsInside.left < tabsBounds.left || tabsInside.right > tabsBounds.right
            || SetTabEnabled(tabs, 3, true) != noError || SetTabEnabled(tabs, 4, true) != parameterError
            || SetTabEnabled(tabs, 0, true) != parameterError) {
            printf("CreateTabsControl: the tabs are wrong\n");
            failures++;
        } else {
            SetControl32BitValue(tabs, 3);
            SetControl32BitValue(tabs, 9);
            if (GetControl32BitValue(tabs) != 3) {
                printf("CreateTabsControl: the front tab is wrong\n");
                failures++;
            }
        }
        if (CreateTabsControl(tabsWindow, &tabsBounds, kControlTabSizeLarge, 9, 3, tabEntries, &noTabs) != parameterError
            || CreateTabsControl(tabsWindow, &tabsBounds, kControlTabSizeLarge, 0, 2, NULL, &noTabs) != parameterError) {
            printf("CreateTabsControl: bad arguments were taken\n");
            failures++;
        }
        DrawControls(tabsWindow);
        if (tabsWindow) DisposeWindow(tabsWindow);
    }
    {
        // A UPP is its procedure: making one gives it back, invoking one
        // calls it, and disposing of one leaves it callable. The names are in
        // parentheses to reach the library past the headers' macros.
        ControlActionUPP action = (NewControlActionUPP)(countAction);
        ModalFilterUPP filter = (NewModalFilterUPP)(takeItem);
        DialogItemIndex taken = 0;
        if (action != countAction || filter != takeItem) {
            printf("NewControlActionUPP: the UPP is not the procedure\n");
            failures++;
        } else {
            (InvokeControlActionUPP)(NULL, 20, action);
            (InvokeControlActionUPP)(NULL, 3, action);
            if (actionParts != 23 || !(InvokeModalFilterUPP)(NULL, NULL, &taken, filter) || taken != 7) {
                printf("InvokeControlActionUPP: the procedure was not called\n");
                failures++;
            }
            (DisposeControlActionUPP)(action);
            (DisposeModalFilterUPP)(filter);
        }
    }
    {
        // What a control can be asked: the control under a point, a part's
        // shape, its features and the settings it keeps.
        Rect queryContent = { 80, 80, 320, 380 };
        WindowRef queryWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &queryContent, &queryWindow);
        Rect queryBounds = { 10, 10, 30, 110 }, barBounds = { 40, 10, 56, 210 }, best = { 0, 0, 0, 0 };
        ControlRef queryButton = NULL, relevance = NULL, under = NULL;
        ControlPartCode underPart = 99;
        Point inButton = { 20, 30 }, outside = { 200, 250 };
        UInt32 features = 0;
        ClickActivationResult activation = 99;
        SInt16 baseline = 9;
        Boolean tracks = true;
        ControlKind queryKind = { 0, 0 };
        RgnHandle partShape = NewRgn();
        Rect shapeBounds = { 0, 0, 0, 0 };
        CreatePushButtonControl(queryWindow, &queryBounds, CFSTR("Ask"), &queryButton);
        if (CreateRelevanceBarControl(queryWindow, &barBounds, 40, 0, 100, &relevance) != noError || !relevance
            || GetControl32BitValue(relevance) != 40 || GetControl32BitMaximum(relevance) != 100
            || GetControlKind(relevance, &queryKind) != noError || queryKind.kind != kControlKindRelevanceBar) {
            printf("CreateRelevanceBarControl: the bar is wrong\n");
            failures++;
        }
        under = FindControlUnderMouse(inButton, queryWindow, &underPart);
        if (under != queryButton || underPart != kControlButtonPart
            || FindControlUnderMouse(outside, queryWindow, &underPart) != NULL || underPart != 0) {
            printf("FindControlUnderMouse: the control is wrong\n");
            failures++;
        }
        DeactivateControl(queryButton);
        if (FindControlUnderMouse(inButton, queryWindow, &underPart) != queryButton) {
            printf("FindControlUnderMouse: an inactive control was not found\n");
            failures++;
        }
        ActivateControl(queryButton);
        if (GetControlRegion(queryButton, kControlStructureMetaPart, partShape) != noError
            || (GetRegionBounds(partShape, &shapeBounds), shapeBounds.top != 10 || shapeBounds.right != 110)
            || GetControlRegion(queryButton, kControlIndicatorPart, partShape) != noError
            || (GetRegionBounds(partShape, &shapeBounds), shapeBounds.bottom > shapeBounds.top)
            || GetBestControlRect(queryButton, &best, &baseline) != noError || best.bottom != 30 || baseline != 0
            || GetControlFeatures(queryButton, &features) != noError || !(features & kControlSupportsGetRegion)
            || GetControlClickActivation(queryButton, inButton, 0, &activation) != noError
            || activation != kActivateAndIgnoreClick
            || SetControlSupervisor(queryButton, relevance) != noError) {
            printf("GetControlRegion: the control's answers are wrong\n");
            failures++;
        }
        if (IsControlDragTrackingEnabled(queryButton, &tracks) != noError || tracks
            || SetControlDragTrackingEnabled(queryButton, true) != noError
            || IsControlDragTrackingEnabled(queryButton, &tracks) != noError || !tracks
            || IsAutomaticControlDragTrackingEnabledForWindow(queryWindow, &tracks) != noError || tracks
            || SetAutomaticControlDragTrackingEnabledForWindow(queryWindow, true) != noError
            || IsAutomaticControlDragTrackingEnabledForWindow(queryWindow, &tracks) != noError || !tracks) {
            printf("SetControlDragTrackingEnabled: the flags are wrong\n");
            failures++;
        }
        if (GetControlPopupMenuHandle(queryButton) != NULL || GetControlPopupMenuID(queryButton) != 0) {
            printf("GetControlPopupMenuHandle: a menu was there at first\n");
            failures++;
        }
        SetControlPopupMenuHandle(queryButton, (MenuRef)queryButton);
        SetControlPopupMenuID(queryButton, 131);
        if (GetControlPopupMenuHandle(queryButton) != (MenuRef)queryButton || GetControlPopupMenuID(queryButton) != 131) {
            printf("SetControlPopupMenuHandle: the menu was not kept\n");
            failures++;
        }
        if (partShape) DisposeRgn(partShape);
        if (queryWindow) DisposeWindow(queryWindow);
    }
    {
        // Help tags: what a control, a window and a menu item are given is
        // read back, and the settings are kept.
        Rect helpContent = { 90, 90, 300, 400 }, helpBounds = { 10, 10, 30, 110 };
        WindowRef helpWindow = NULL;
        ControlRef helpButton = NULL;
        MenuRef helpMenu = NewMenu(141, (ConstStr255Param)"\004Tags");
        HMHelpContentRec given, read;
        HMControlContentUPP installed = NULL;
        Duration delay = -1;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &helpContent, &helpWindow);
        CreatePushButtonControl(helpWindow, &helpBounds, CFSTR("Help"), &helpButton);
        AppendMenuItemTextWithCFString(helpMenu, CFSTR("First"), 0, 0, NULL);
        memset(&given, 0, sizeof given);
        memset(&read, 0xEE, sizeof read);
        given.version = kMacHelpVersion;
        given.tagSide = kHMOutsideBottomLeftAligned;
        given.content[kHMMinimumContentIndex].contentType = kHMPascalStrContent;
        memcpy(given.content[kHMMinimumContentIndex].u.tagString, "\010Press me", 9);
        given.content[kHMMaximumContentIndex].contentType = kHMNoContent;
        if (sizeof given != 534
            || HMGetControlHelpContent(helpButton, &read) != noError || read.version != kMacHelpVersion
            || read.content[kHMMinimumContentIndex].contentType != kHMNoContent
            || read.content[kHMMaximumContentIndex].contentType != kHMNoContent) {
            printf("HMGetControlHelpContent: a control with no tag has one\n");
            failures++;
        }
        if (HMSetControlHelpContent(helpButton, &given) != noError
            || HMGetControlHelpContent(helpButton, &read) != noError || memcmp(&given, &read, sizeof given) != 0
            || HMSetControlHelpContent(helpButton, NULL) != parameterError
            || HMSetControlHelpContent(NULL, &given) == noError) {
            printf("HMSetControlHelpContent: the tag was not kept\n");
            failures++;
        }
        given.tagSide = kHMOutsideTopCenterAligned;
        memset(&read, 0, sizeof read);
        if (HMSetWindowHelpContent(helpWindow, &given) != noError
            || HMGetWindowHelpContent(helpWindow, &read) != noError || read.tagSide != kHMOutsideTopCenterAligned
            || HMGetControlHelpContent(helpButton, &read) != noError || read.tagSide != kHMOutsideBottomLeftAligned) {
            printf("HMSetWindowHelpContent: the tag was not kept\n");
            failures++;
        }
        given.tagSide = kHMOutsideRightCenterAligned;
        if (HMSetMenuItemHelpContent(helpMenu, 1, &given) != noError
            || HMGetMenuItemHelpContent(helpMenu, 1, &read) != noError || read.tagSide != kHMOutsideRightCenterAligned
            || HMGetMenuItemHelpContent(helpMenu, 0, &read) != noError
            || read.content[kHMMinimumContentIndex].contentType != kHMNoContent
            || HMSetMenuItemHelpContent(helpMenu, 2, &given) != parameterError) {
            printf("HMSetMenuItemHelpContent: the tag was not kept\n");
            failures++;
        }
        if (HMGetControlContentCallback(helpButton, &installed) != noError || installed != NULL
            || HMInstallControlContentCallback(helpButton, noHelp) != noError
            || HMGetControlContentCallback(helpButton, &installed) != noError || installed != noHelp) {
            printf("HMInstallControlContentCallback: the procedure was not kept\n");
            failures++;
        }
        // Balloon help resources never became help tags.
        if (HMSetMenuHelpFromBalloonRsrc(NULL, 128) != -4 || HMSetDialogHelpFromBalloonRsrc(NULL, 128, 1) != -4) {
            printf("HMSetMenuHelpFromBalloonRsrc and the like: balloon resources are taken\n");
            failures++;
        }
        if (!HMAreHelpTagsDisplayed() || HMSetHelpTagsDisplayed(false) != noError || HMAreHelpTagsDisplayed()
            || HMSetHelpTagsDisplayed(true) != noError || !HMAreHelpTagsDisplayed()
            || HMSetTagDelay(750) != noError || HMGetTagDelay(&delay) != noError || delay != 750
            || HMDisplayTag(&given) != noError || HMHideTag() != noError
            || HMHideTagWithOptions(kHMHideTagImmediately) != noError) {
            printf("HMSetHelpTagsDisplayed: the settings are wrong\n");
            failures++;
        }
        DisposeMenu(helpMenu);
        if (helpWindow) DisposeWindow(helpWindow);
    }
    {
        // Waiting for the mouse: each wait ends at the next mouse event of
        // the main queue, with its place in the port's coordinates.
        Rect trackContent = { 100, 100, 300, 400 };
        WindowRef trackWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &trackContent, &trackWindow);
        SetPortWindowPort(trackWindow);
        Point tracked = { 0, 0 };
        MouseTrackingResult trackResult = 0;
        UInt32 trackModifiers = 99;
        Boolean wasIn = false;
        RgnHandle hot = NewRgn();
        Rect hotBounds = { 0, 0, 40, 40 };
        RectRgn(hot, &hotBounds);
        const UInt32 kinds[] = { kEventMouseUp, kEventMouseUp, kEventMouseMoved, kEventMouseDragged };
        const HIPoint places[] = { { 130, 150 }, { 131, 151 }, { 110, 110 }, { 300, 250 } };
        EventRef posted[4] = { NULL, NULL, NULL, NULL };
        if (TrackMouseLocationWithOptions(NULL, 0, 0.05, &tracked, &trackModifiers, &trackResult) != noError
            || trackResult != kMouseTrackingTimedOut) {
            printf("TrackMouseLocationWithOptions: a wait with no mouse event did not time out\n");
            failures++;
        }
        for (int index = 0; index < 4; index++) {
            if (CreateEvent(NULL, kEventClassMouse, kinds[index], 0, 0, &posted[index]) == noError) {
                SetEventParameter(posted[index], kEventParamMouseLocation, typeHIPoint, sizeof places[index], &places[index]);
            }
        }
        PostEventToQueue(GetMainEventQueue(), posted[0], kEventPriorityStandard);
        if (TrackMouseLocation(NULL, &tracked, &trackResult) != noError || trackResult != kMouseTrackingMouseUp
            || tracked.h != 30 || tracked.v != 50) {
            printf("TrackMouseLocation: the mouse-up is wrong\n");
            failures++;
        }
        PostEventToQueue(GetMainEventQueue(), posted[1], kEventPriorityStandard);
        OSStatus left = TrackMouseLocationWithOptions(NULL, kTrackMouseLocationOptionDontConsumeMouseUp, 0.05, &tracked,
                                                      NULL, &trackResult);
        MouseTrackingResult first = trackResult;
        OSStatus taken = TrackMouseLocationWithOptions(NULL, 0, 0.05, &tracked, NULL, &trackResult);
        MouseTrackingResult second = trackResult;
        TrackMouseLocationWithOptions(NULL, 0, 0.05, &tracked, NULL, &trackResult);
        if (left != noError || taken != noError || first != kMouseTrackingMouseUp || second != kMouseTrackingMouseUp
            || trackResult != kMouseTrackingTimedOut) {
            printf("TrackMouseLocationWithOptions: the mouse-up was not left in the queue\n");
            failures++;
        }
        PostEventToQueue(GetMainEventQueue(), posted[2], kEventPriorityStandard);
        if (TrackMouseRegion(NULL, hot, &wasIn, &trackResult) != noError || trackResult != kMouseTrackingMouseEntered
            || !wasIn) {
            printf("TrackMouseRegion: the mouse did not enter the region\n");
            failures++;
        }
        PostEventToQueue(GetMainEventQueue(), posted[2], kEventPriorityStandard);
        PostEventToQueue(GetMainEventQueue(), posted[3], kEventPriorityStandard);
        if (TrackMouseRegion(NULL, hot, &wasIn, &trackResult) != noError || trackResult != kMouseTrackingMouseExited
            || wasIn || TrackMouseRegion(NULL, NULL, &wasIn, &trackResult) != parameterError) {
            printf("TrackMouseRegion: the mouse did not leave the region\n");
            failures++;
        }
        for (int index = 0; index < 4; index++) if (posted[index]) ReleaseEvent(posted[index]);
        DisposeRgn(hot);
        DisposeWindow(trackWindow);
    }
    {
        // MenuSelect and PopUpMenuSelect track the mouse events in the main
        // queue: a release on an item chooses it, one elsewhere nothing.
        MenuBarHandle savedBar = GetMenuBar();
        ClearMenuBar();
        MenuRef pick = NewMenu(150, (ConstStr255Param)"\004Pick");
        AppendMenu(pick, (ConstStr255Param)"\015One;Two;Three");
        InsertMenu(pick, 0);
        DrawMenuBar();
        const UInt32 pickKinds[] = { kEventMouseDragged, kEventMouseUp, kEventMouseUp, kEventMouseDragged, kEventMouseUp };
        // The title starts 10 pixels in; the bar is 22 tall and an item 16.
        const HIPoint pickPlaces[] = { { 20, 46 }, { 20, 46 }, { 400, 300 }, { 110, 108 }, { 110, 108 } };
        EventRef pickEvents[5] = { NULL, NULL, NULL, NULL, NULL };
        for (int index = 0; index < 5; index++) {
            if (CreateEvent(NULL, kEventClassMouse, pickKinds[index], 0, 0, &pickEvents[index]) == noError) {
                SetEventParameter(pickEvents[index], kEventParamMouseLocation, typeHIPoint, sizeof pickPlaces[index],
                                  &pickPlaces[index]);
            }
        }
        Point onTitle = { 10, 20 };
        PostEventToQueue(GetMainEventQueue(), pickEvents[0], kEventPriorityStandard);
        PostEventToQueue(GetMainEventQueue(), pickEvents[1], kEventPriorityStandard);
        SInt32 picked = MenuSelect(onTitle);
        if (picked != ((150 << 16) | 2) || MenuChoice() != picked || LMGetTheMenu() != 150) {
            printf("MenuSelect: a release on the second item answered %ld\n", (long)picked);
            failures++;
        }
        HiliteMenu(0);
        PostEventToQueue(GetMainEventQueue(), pickEvents[2], kEventPriorityStandard);
        picked = MenuSelect(onTitle);
        if (picked != 0 || LMGetTheMenu() != 0) {
            printf("MenuSelect: a release away from the menu answered %ld\n", (long)picked);
            failures++;
        }
        Point offBar = { 200, 200 };
        if (MenuSelect(offBar) != 0) {
            printf("MenuSelect: a press off the menu bar chose something\n");
            failures++;
        }
        // The third item's corner at (100, 100): the first is 32 above.
        PostEventToQueue(GetMainEventQueue(), pickEvents[3], kEventPriorityStandard);
        PostEventToQueue(GetMainEventQueue(), pickEvents[4], kEventPriorityStandard);
        picked = PopUpMenuSelect(pick, 100, 100, 3);
        if (picked != ((150 << 16) | 3)) {
            printf("PopUpMenuSelect: a release on the item at the point answered %ld\n", (long)picked);
            failures++;
        }
        PostEventToQueue(GetMainEventQueue(), pickEvents[2], kEventPriorityStandard);
        UInt32 selectionType = 9;
        MenuID contextMenu = 9;
        MenuItemIndex contextItem = 9;
        Point click = { 100, 100 };
        if (ContextualMenuSelect(pick, click, 0, 0, NULL, NULL, &selectionType, &contextMenu, &contextItem) != -128
            || selectionType != kCMNothingSelected || contextItem != 0) {
            printf("ContextualMenuSelect: a release away from the menu chose something\n");
            failures++;
        }
        PostEventToQueue(GetMainEventQueue(), pickEvents[3], kEventPriorityStandard);
        PostEventToQueue(GetMainEventQueue(), pickEvents[4], kEventPriorityStandard);
        Point above = { 68, 100 };
        if (ContextualMenuSelect(pick, above, 0, 0, NULL, NULL, &selectionType, &contextMenu, &contextItem) != noError
            || selectionType != kCMMenuItemSelected || contextMenu != 150 || contextItem != 3) {
            printf("ContextualMenuSelect: a release on the third item answered %d, %d\n", contextMenu, contextItem);
            failures++;
        }
        for (int index = 0; index < 5; index++) {
            if (pickEvents[index] != NULL) ReleaseEvent(pickEvents[index]);
        }
        DeleteMenu(150);
        DisposeMenu(pick);
        if (savedBar != NULL) {
            SetMenuBar(savedBar);
            DisposeHandle((Handle)savedBar);
        }
        DrawMenuBar();
    }
    {
        // A pop-up button's values number its menu's items, and a click
        // opens the menu with the chosen item over the button.
        Rect popContent = { 80, 80, 320, 380 };
        WindowRef popWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &popContent, &popWindow);
        MenuRef sizes = NewMenu(151, (ConstStr255Param)"\005Sizes");
        AppendMenu(sizes, (ConstStr255Param)"\022Small;Medium;Large");
        InsertMenu(sizes, kInsertHierarchicalMenu);
        Rect popBounds = { 70, 10, 90, 150 }, laterBounds = { 100, 10, 120, 150 }, iconBounds = { 130, 10, 150, 110 };
        ControlRef popup = NULL, later = NULL, iconButton = NULL;
        ControlKind popKind = { 0, 0 };
        MenuRef held = NULL;
        Size heldSize = 0;
        if (CreatePopupButtonControl(popWindow, &popBounds, CFSTR("Size"), 151, false, 0, 0, 0, &popup) != noError || !popup
            || GetControl32BitMinimum(popup) != 1 || GetControl32BitMaximum(popup) != 3 || GetControl32BitValue(popup) != 1
            || GetControlKind(popup, &popKind) != noError || popKind.kind != kControlKindPopupButton
            || GetControlPopupMenuHandle(popup) != sizes || GetControlPopupMenuID(popup) != 151
            || GetControlData(popup, 0, kControlPopupButtonMenuRefTag, sizeof held, &held, &heldSize) != noError
            || held != sizes) {
            printf("CreatePopupButtonControl: the button or its menu is wrong\n");
            failures++;
        }
        if (CreatePopupButtonControl(popWindow, &laterBounds, NULL, -12345, false, 0, 0, 0, &later) != noError || !later
            || GetControl32BitMaximum(later) != 0 || GetControlPopupMenuHandle(later) != NULL
            || SetControlData(later, 0, kControlPopupButtonMenuRefTag, sizeof sizes, &sizes) != noError
            || GetControlPopupMenuHandle(later) != sizes || GetControlPopupMenuID(later) != 151) {
            printf("CreatePopupButtonControl: a menu given later is not taken\n");
            failures++;
        }
        Draw1Control(later);
        if (GetControl32BitMaximum(later) != 3 || GetControl32BitValue(later) != 1) {
            printf("CreatePopupButtonControl: a menu given later does not give the range\n");
            failures++;
        }
        if (popup) {
            // The button is at (150, 90) on the screen; with the second item
            // chosen the menu's third item is 16 pixels below the button's top.
            SetControl32BitValue(popup, 2);
            const UInt32 popKinds[] = { kEventMouseDragged, kEventMouseUp, kEventMouseUp };
            const HIPoint popPlaces[] = { { 100, 174 }, { 100, 174 }, { 500, 400 } };
            EventRef popEvents[3] = { NULL, NULL, NULL };
            for (int index = 0; index < 3; index++) {
                if (CreateEvent(NULL, kEventClassMouse, popKinds[index], 0, 0, &popEvents[index]) == noError) {
                    SetEventParameter(popEvents[index], kEventParamMouseLocation, typeHIPoint, sizeof popPlaces[index],
                                      &popPlaces[index]);
                }
            }
            Point inPopup = { 80, 30 };
            PostEventToQueue(GetMainEventQueue(), popEvents[0], kEventPriorityStandard);
            PostEventToQueue(GetMainEventQueue(), popEvents[1], kEventPriorityStandard);
            ControlPartCode popPart = TrackControl(popup, inPopup, NULL);
            if (popPart == 0 || GetControl32BitValue(popup) != 3) {
                printf("TrackControl: a pop-up button's choice answered part %d, value %ld\n", popPart,
                       (long)GetControl32BitValue(popup));
                failures++;
            }
            PostEventToQueue(GetMainEventQueue(), popEvents[2], kEventPriorityStandard);
            if (TrackControl(popup, inPopup, NULL) != 0 || GetControl32BitValue(popup) != 3) {
                printf("TrackControl: a release away from a pop-up button's menu changed it\n");
                failures++;
            }
            for (int index = 0; index < 3; index++) {
                if (popEvents[index] != NULL) ReleaseEvent(popEvents[index]);
            }
        }
        ControlButtonContentInfo iconContent;
        memset(&iconContent, 0, sizeof iconContent);
        iconContent.contentType = kControlContentCIconRes;
        if (CreatePushButtonWithIconControl(popWindow, &iconBounds, CFSTR("Go"), &iconContent, kControlPushButtonIconOnLeft,
                                            &iconButton) != noError || !iconButton
            || GetControlKind(iconButton, &popKind) != noError || popKind.kind != kControlKindPushButton
            || CreatePushButtonWithIconControl(popWindow, &iconBounds, NULL, NULL, 0, NULL) != parameterError) {
            printf("CreatePushButtonWithIconControl: the button is wrong\n");
            failures++;
        }
        DisposeWindow(popWindow);
        DeleteMenu(151);
        DisposeMenu(sizes);
    }
    {
        // Disclosure and round buttons: their kinds, a disclosure button's
        // two values, and a round button's size and content.
        Rect moreContent = { 80, 80, 320, 380 };
        WindowRef moreWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &moreContent, &moreWindow);
        Rect discloseBounds = { 10, 10, 40, 40 }, roundBounds = { 50, 10, 90, 50 };
        ControlRef disclose = NULL, round = NULL;
        ControlKind moreKind = { 0, 0 };
        if (CreateDisclosureButtonControl(moreWindow, &discloseBounds, kControlDisclosureButtonDisclosed, true, &disclose)
                != noError || !disclose
            || GetControl32BitValue(disclose) != kControlDisclosureButtonDisclosed
            || GetControl32BitMinimum(disclose) != kControlDisclosureButtonClosed || GetControl32BitMaximum(disclose) != 1
            || GetControlKind(disclose, &moreKind) != noError || moreKind.kind != kControlKindDisclosureButton) {
            printf("CreateDisclosureButtonControl: the button is wrong\n");
            failures++;
        }
        if (disclose) {
            // A click that ends in the button, here with no mouse reported, turns it over.
            Point inDisclose = { 20, 20 };
            ControlPartCode disclosePart = TrackControl(disclose, inDisclose, NULL);
            if (disclosePart != kControlButtonPart || GetControl32BitValue(disclose) != kControlDisclosureButtonClosed) {
                printf("TrackControl: a disclosure button answered part %d, value %ld\n", disclosePart,
                       (long)GetControl32BitValue(disclose));
                failures++;
            }
            Draw1Control(disclose);
        }
        ControlButtonContentInfo roundContent, roundRead;
        memset(&roundContent, 0, sizeof roundContent);
        memset(&roundRead, 0xFF, sizeof roundRead);
        roundContent.contentType = kControlContentIconRef;
        ControlSize roundSize = 99;
        Size roundActual = 0;
        if (CreateRoundButtonControl(moreWindow, &roundBounds, kControlRoundButtonLargeSize, &roundContent, &round) != noError
            || !round || GetControlKind(round, &moreKind) != noError || moreKind.kind != kControlKindRoundButton
            || GetControlData(round, 0, kControlRoundButtonSizeTag, sizeof roundSize, &roundSize, &roundActual) != noError
            || roundSize != kControlRoundButtonLargeSize
            || GetControlData(round, 0, kControlRoundButtonContentTag, sizeof roundRead, &roundRead, &roundActual) != noError
            || roundRead.contentType != kControlContentIconRef
            || CreateRoundButtonControl(moreWindow, &roundBounds, 7, NULL, &round) != parameterError) {
            printf("CreateRoundButtonControl: the button is wrong\n");
            failures++;
        }
        if (round) Draw1Control(round);
        DisposeWindow(moreWindow);
    }
    {
        // The application's event loop: events posted to the main queue
        // reach the application's handlers, and a Quit command nobody
        // handles ends the loop.
        Rect loopContent = { 80, 80, 320, 380 }, loopBounds = { 10, 10, 30, 110 };
        WindowRef loopWindow = NULL;
        ControlRef loopButton = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &loopContent, &loopWindow);
        CreatePushButtonControl(loopWindow, &loopBounds, CFSTR("Loop"), &loopButton);
        if (GetWindowEventTarget(loopWindow) == NULL
            || GetWindowEventTarget(loopWindow) != HIObjectGetEventTarget((HIObjectRef)loopWindow)
            || GetControlEventTarget(loopButton) == NULL
            || GetControlEventTarget(loopButton) != HIObjectGetEventTarget((HIObjectRef)loopButton)
            || GetControlEventTarget(loopButton) == GetWindowEventTarget(loopWindow)
            || GetWindowEventTarget(NULL) != NULL || GetControlEventTarget(NULL) != NULL
            || GetUserFocusEventTarget() == NULL || GetUserFocusEventTarget() == GetApplicationEventTarget()) {
            printf("GetWindowEventTarget: the targets are wrong\n");
            failures++;
        }
        const EventTypeSpec firstKind = { 'tst1', 1 }, secondKind = { 'tst1', 2 };
        EventHandlerRef countHandler = NULL, modalHandler = NULL;
        EventLoopTimerRef stuck = NULL;
        EventRef first = NULL, second = NULL, quitCommand = NULL, click = NULL;
        InstallEventHandler(GetApplicationEventTarget(), CountAndQuit, 1, &firstKind, &loopEvents, &countHandler);
        InstallEventHandler(GetApplicationEventTarget(), QuitModal, 1, &secondKind, loopWindow, &modalHandler);
        InstallEventLoopTimer(GetMainEventLoop(), 5.0, 0, EndStuckLoop, NULL, &stuck);
        CreateEvent(NULL, 'tst1', 1, 0, 0, &first);
        CreateEvent(NULL, 'tst1', 2, 0, 0, &second);
        CreateEvent(NULL, kEventClassCommand, kEventCommandProcess, 0, 0, &quitCommand);
        CreateEvent(NULL, kEventClassMouse, kEventMouseMoved, 0, 0, &click);
        HICommand quit;
        memset(&quit, 0, sizeof quit);
        quit.commandID = kHICommandQuit;
        SetEventParameter(quitCommand, kEventParamDirectObject, typeHICommand, sizeof quit, &quit);
        // The Apple event the program launches with: a high-level event's record once, which AEProcessAppleEvent
        // sends to the program's handler; the loop doesn't send it again. A program started with files, which its
        // environment names, gets the open documents event with those that are there, in place of open application.
        {
            extern OSErr AEProcessAppleEvent(const EventRecord *theEventRecord);
            EventRecord launch, none;
            memset(&launch, 0, sizeof launch);
            OSType launchID = 0;
            char started[2200], whole[1024];
            if (realpath(argv[0], whole) == NULL) whole[0] = 0;
            snprintf(started, sizeof started, "%s:/nowhere/at all:%s", whole, whole);
            setenv("CARBON_OPEN_DOCUMENTS", started, 1);
            AEInstallEventHandler('aevt', 'oapp', openedApplication, NULL, false);
            AEInstallEventHandler('aevt', 'odoc', openedDocuments, NULL, false);
            Boolean given = WaitNextEvent(highLevelEventMask, &launch, 0, NULL);
            memcpy(&launchID, &launch.where, sizeof launchID);
            Boolean again = WaitNextEvent(highLevelEventMask, &none, 0, NULL);
            OSErr processed = AEProcessAppleEvent(&launch);
            OSErr processedAgain = AEProcessAppleEvent(&launch);
            if (!given || launch.what != kHighLevelEvent || launch.message != 'aevt' || launchID != 'odoc' || again
                || processed != noError || launchesHandled != 1 || processedAgain != -608) {
                printf("the launch Apple event: given %d, what %d, ID %x, again %d, processed %d, handled %d, again %d\n",
                       given, launch.what, (unsigned)launchID, again, processed, launchesHandled, processedAgain);
                failures++;
            }
            if (documentsOpened != 2 || whole[0] == 0 || strcmp(documentOpened, whole) != 0) {
                printf("the open documents Apple event: %ld files, the first %s, not %s\n", documentsOpened, documentOpened, whole);
                failures++;
            }
            const char *leaf = strrchr(whole, '/');
            size_t urlLength = strlen(documentURL);
            if (strncmp(documentURL, "file:///", 8) != 0 || urlLength < strlen(whole) + 7 || leaf == NULL || strchr(documentURL, ' ') != NULL
                || documentURL[urlLength - 1] == '/') {
                printf("the open documents Apple event: the first file as a URL is \"%s\"\n", documentURL);
                failures++;
            }
        }
        QuitApplicationEventLoop();
        PostEventToQueue(GetMainEventQueue(), first, kEventPriorityStandard);
        RunApplicationEventLoop();
        if (loopEvents != 1 || loopTimedOut) {
            printf("RunApplicationEventLoop: a posted event did not reach its handler, or the quit did not end the loop\n");
            failures++;
        }
        loopTimedOut = 0;
        PostEventToQueue(GetMainEventQueue(), quitCommand, kEventPriorityStandard);
        RunApplicationEventLoop();
        if (loopTimedOut) {
            printf("RunApplicationEventLoop: a Quit command nobody handled did not end the loop\n");
            failures++;
        }
        // A program's own quit Apple event handler answers the Quit command in place of the loop's.
        {
            EventRef quitAgain = NULL;
            CreateEvent(NULL, kEventClassCommand, kEventCommandProcess, 0, 0, &quitAgain);
            SetEventParameter(quitAgain, kEventParamDirectObject, typeHICommand, sizeof quit, &quit);
            AEInstallEventHandler('aevt', 'quit', quitApplication, NULL, false);
            loopTimedOut = 0;
            PostEventToQueue(GetMainEventQueue(), quitAgain, kEventPriorityStandard);
            RunApplicationEventLoop();
            if (loopTimedOut || quitsHandled != 1 || launchesHandled != 1) {
                printf("the quit Apple event: timed out %d, handled %d, launches %d\n", loopTimedOut, quitsHandled, launchesHandled);
                failures++;
            }
            ReleaseEvent(quitAgain);
        }
        loopTimedOut = 0;
        loopModalWindow = loopWindow;
        if (QuitAppModalLoopForWindow(loopWindow) != parameterError
            || BeginAppModalStateForWindow(loopWindow) != noError || BeginAppModalStateForWindow(loopWindow) != parameterError
            || EndAppModalStateForWindow(loopWindow) != noError || EndAppModalStateForWindow(loopWindow) != parameterError
            || BeginAppModalStateForWindow(NULL) == noError) {
            printf("BeginAppModalStateForWindow: the modal state is wrong\n");
            failures++;
        }
        PostEventToQueue(GetMainEventQueue(), second, kEventPriorityStandard);
        if (RunAppModalLoopForWindow(loopWindow) != noError || loopEvents != 11 || loopTimedOut
            || EndAppModalStateForWindow(loopWindow) != parameterError) {
            printf("RunAppModalLoopForWindow: the loop did not end when its window's was quit\n");
            failures++;
        }
        loopModalWindow = NULL;
        EventTime before = GetLastUserEventTime();
        PostEventToQueue(GetMainEventQueue(), first, kEventPriorityStandard);
        EventTime between = GetLastUserEventTime();
        PostEventToQueue(GetMainEventQueue(), click, kEventPriorityStandard);
        if (between != before || GetLastUserEventTime() <= before || GetLastUserEventTime() > GetCurrentEventTime()) {
            printf("GetLastUserEventTime: the time of the last mouse event is wrong\n");
            failures++;
        }
        RemoveEventFromQueue(GetMainEventQueue(), first);
        RemoveEventFromQueue(GetMainEventQueue(), click);
        Boolean coalesced = false;
        if (!IsMouseCoalescingEnabled() || SetMouseCoalescingEnabled(false, &coalesced) != noError || !coalesced
            || IsMouseCoalescingEnabled() || SetMouseCoalescingEnabled(true, NULL) != noError || !IsMouseCoalescingEnabled()) {
            printf("SetMouseCoalescingEnabled: the setting is wrong\n");
            failures++;
        }
        RemoveEventLoopTimer(stuck);
        RemoveEventHandler(countHandler);
        RemoveEventHandler(modalHandler);
        ReleaseEvent(first);
        ReleaseEvent(second);
        ReleaseEvent(quitCommand);
        ReleaseEvent(click);
        DisposeWindow(loopWindow);
    }
    {
        // The standard window handler: a mouse down the dispatcher gets
        // goes to the window under it, whose standard handler tracks the
        // button there; the hit nobody takes becomes the button's command.
        Rect standardContent = { 100, 100, 300, 400 }, standardBounds = { 20, 20, 40, 120 };
        WindowRef standardWindow = NULL;
        ControlRef standardButton = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &standardContent, &standardWindow);
        ShowWindow(standardWindow);
        SelectWindow(standardWindow);
        if (!IsWindowActive(standardWindow)) ActivateWindow(standardWindow, true);
        CreatePushButtonControl(standardWindow, &standardBounds, CFSTR("Hit"), &standardButton);
        SetControlCommandID(standardButton, 'tcmd');
        const EventTypeSpec hitKind = { kEventClassControl, kEventControlHit }, commandKind = { kEventClassCommand, kEventCommandProcess },
            contentKind = { kEventClassWindow, kEventWindowHandleContentClick }, downKind = { kEventClassMouse, kEventMouseDown };
        EventHandlerRef hitHandler = NULL, commandHandler = NULL, contentHandler = NULL, downHandler = NULL;
        InstallEventHandler(GetControlEventTarget(standardButton), NoteStandard, 1, &hitKind, NULL, &hitHandler);
        InstallEventHandler(GetWindowEventTarget(standardWindow), NoteStandard, 1, &commandKind, NULL, &commandHandler);
        InstallEventHandler(GetApplicationEventTarget(), NoteStandard, 1, &downKind, NULL, &downHandler);
        EventRef onButton = NULL, beside = NULL, closing = NULL;
        HIPoint buttonPoint = { 170, 130 }, besidePoint = { 170, 165 };
        CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, 0, &onButton);
        SetEventParameter(onButton, kEventParamMouseLocation, typeHIPoint, sizeof buttonPoint, &buttonPoint);
        CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, 0, &beside);
        SetEventParameter(beside, kEventParamMouseLocation, typeHIPoint, sizeof besidePoint, &besidePoint);
        // Without the handler, the window does nothing with the click.
        OSStatus plain = SendEventToEventTarget(onButton, GetEventDispatcherTarget());
        if (plain != eventNotHandledErr || standardHits != 0 || standardMouseDowns != 1) {
            printf("SendEventToEventTarget: a click in a window with no standard handler did not go on to the application (%d, %d, %d)\n",
                   (int)plain, standardHits, standardMouseDowns);
            failures++;
        }
        if (InstallStandardEventHandler(GetWindowEventTarget(standardWindow)) != noError
            || InstallStandardEventHandler(GetControlEventTarget(standardButton)) != parameterError
            || InstallStandardEventHandler(GetApplicationEventTarget()) != noError
            || InstallStandardEventHandler(NULL) != parameterError) {
            printf("InstallStandardEventHandler: the results are wrong\n");
            failures++;
        }
        OSStatus clicked = SendEventToEventTarget(onButton, GetEventDispatcherTarget());
        if (clicked != noError || standardHits != 1 || standardCommand != 'tcmd' || standardCommandAttributes != kHICommandFromControl
            || standardCommandSource != standardButton || standardMouseDowns != 1) {
            printf("InstallStandardEventHandler: a click on a button did not send its hit and its command (%d, %d, %08lx, %lu, %d)\n",
                   (int)clicked, standardHits, (unsigned long)standardCommand, (unsigned long)standardCommandAttributes, standardMouseDowns);
            failures++;
        }
        // Beside the button: the program's to take, and the application's
        // mouse down if it doesn't.
        Point besideQD = { 165, 170 };
        WindowRef underBeside = NULL;
        if (FindWindow(besideQD, &underBeside) != inContent || underBeside != standardWindow) {
            printf("FindWindow: the point beside the button is not in the window's content\n");
            failures++;
        }
        OSStatus missed = SendEventToEventTarget(beside, GetEventDispatcherTarget());
        // A handler is one function with one user data, so this one has its own.
        if (InstallEventHandler(GetWindowEventTarget(standardWindow), NoteStandard, 1, &contentKind, &standardContentClicks, &contentHandler) != noError) {
            printf("InstallEventHandler: a second handler with other user data was refused\n");
            failures++;
        }
        OSStatus taken = SendEventToEventTarget(beside, GetEventDispatcherTarget());
        if (missed != eventNotHandledErr || taken != noError || standardContentClicks != 1 || standardMouseDowns != 2 || standardHits != 1) {
            printf("InstallStandardEventHandler: a click beside the button is wrong (%d, %d, %d, %d)\n",
                   (int)missed, (int)taken, standardContentClicks, standardMouseDowns);
            failures++;
        }
        // TrackControl sends the hit and the command itself.
        Point inStandardButton = { 30, 70 };
        standardCommand = 0;
        if (TrackControl(standardButton, inStandardButton, NULL) != kControlButtonPart || standardHits != 2 || standardCommand != 'tcmd') {
            printf("TrackControl: the hit or the command was not sent (%d, %08lx)\n", standardHits, (unsigned long)standardCommand);
            failures++;
        }
        if (RemoveStandardEventHandler(GetWindowEventTarget(standardWindow)) != noError
            || SendEventToEventTarget(onButton, GetEventDispatcherTarget()) != eventNotHandledErr || standardHits != 2
            || RemoveStandardEventHandler(GetControlEventTarget(standardButton)) != parameterError) {
            printf("RemoveStandardEventHandler: the window still answers clicks\n");
            failures++;
        }
        // A close nobody takes disposes of the window.
        RemoveEventHandler(downHandler);
        CreateEvent(NULL, kEventClassWindow, kEventWindowClose, 0, 0, &closing);
        SetEventParameter(closing, kEventParamDirectObject, typeWindowRef, sizeof standardWindow, &standardWindow);
        if (SendEventToEventTarget(closing, GetWindowEventTarget(standardWindow)) != noError || IsValidWindowPtr(standardWindow)) {
            printf("kEventWindowClose: the window was not disposed of\n");
            failures++;
        }
        ReleaseEvent(onButton);
        ReleaseEvent(beside);
        ReleaseEvent(closing);
    }
    {
        // An idle timer: with no input for its delay the period starts and
        // then continues; input stops it.
        EventLoopTimerRef idleTimer = NULL;
        EventRef idleInput = NULL;
        if (InstallEventLoopIdleTimer(NULL, 0.05, 0.05, NoteIdle, NULL, &idleTimer) != parameterError
            || InstallEventLoopIdleTimer(GetMainEventLoop(), -1, 0.05, NoteIdle, NULL, &idleTimer) != parameterError
            || InstallEventLoopIdleTimer(GetMainEventLoop(), 0.05, 0.05, NoteIdle, NULL, &idleTimer) != noError || idleTimer == NULL) {
            printf("InstallEventLoopIdleTimer: the results are wrong\n");
            failures++;
        }
        RunCurrentEventLoop(10.0);
        if (idleCount != 2 || idleMessages[0] != kEventLoopIdleTimerStarted || idleMessages[1] != kEventLoopIdleTimerIdling) {
            printf("InstallEventLoopIdleTimer: the idle period did not start and continue (%d: %d, %d)\n",
                   idleCount, idleMessages[0], idleMessages[1]);
            failures++;
        }
        CreateEvent(NULL, kEventClassMouse, kEventMouseMoved, 0, 0, &idleInput);
        PostEventToQueue(GetMainEventQueue(), idleInput, kEventPriorityStandard);
        RunCurrentEventLoop(10.0);
        if (idleCount != 3 || idleMessages[2] != kEventLoopIdleTimerStopped) {
            printf("InstallEventLoopIdleTimer: input did not stop the idle period (%d: %d)\n", idleCount, idleMessages[2]);
            failures++;
        }
        if (RemoveEventLoopTimer(idleTimer) != noError) {
            printf("RemoveEventLoopTimer: an idle timer was not removed\n");
            failures++;
        }
        RemoveEventFromQueue(GetMainEventQueue(), idleInput);
        ReleaseEvent(idleInput);
    }
    {
        // The standard application handler tracks a mouse down in the menu
        // bar: the item the button comes up on sends its command.
        MenuBarHandle barBefore = GetMenuBar();
        ClearMenuBar();
        MenuRef commands = NewMenu(151, (ConstStr255Param)"\004Pick");
        AppendMenu(commands, (ConstStr255Param)"\015One;Two;Three");
        SetMenuItemCommandID(commands, 2, 'mcmd');
        InsertMenu(commands, 0);
        DrawMenuBar();
        const EventTypeSpec menuCommandKind = { kEventClassCommand, kEventCommandProcess };
        EventHandlerRef menuCommandHandler = NULL;
        InstallEventHandler(GetApplicationEventTarget(), NoteStandard, 1, &menuCommandKind, &standardCommand, &menuCommandHandler);
        InstallStandardEventHandler(GetApplicationEventTarget());
        // The title starts 10 pixels in; the bar is 22 tall and an item 16.
        const HIPoint onTitle = { 20, 10 }, onSecond = { 20, 46 };
        EventRef press = NULL, drag = NULL, release = NULL;
        CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, 0, &press);
        SetEventParameter(press, kEventParamMouseLocation, typeHIPoint, sizeof onTitle, &onTitle);
        CreateEvent(NULL, kEventClassMouse, kEventMouseDragged, 0, 0, &drag);
        SetEventParameter(drag, kEventParamMouseLocation, typeHIPoint, sizeof onSecond, &onSecond);
        CreateEvent(NULL, kEventClassMouse, kEventMouseUp, 0, 0, &release);
        SetEventParameter(release, kEventParamMouseLocation, typeHIPoint, sizeof onSecond, &onSecond);
        PostEventToQueue(GetMainEventQueue(), drag, kEventPriorityStandard);
        PostEventToQueue(GetMainEventQueue(), release, kEventPriorityStandard);
        standardCommand = 0;
        standardCommandSource = NULL;
        OSStatus chosen = SendEventToEventTarget(press, GetEventDispatcherTarget());
        if (chosen != noError || standardCommand != 'mcmd' || standardCommandAttributes != kHICommandFromMenu
            || (MenuRef)standardCommandSource != commands || standardCommandItem != 2 || LMGetTheMenu() != 0) {
            printf("RunApplicationEventLoop: a menu item chosen from the menu bar did not send its command (%d, %08lx, %lu, %d)\n",
                   (int)chosen, (unsigned long)standardCommand, (unsigned long)standardCommandAttributes, standardCommandItem);
            failures++;
        }
        RemoveEventHandler(menuCommandHandler);
        ReleaseEvent(press);
        ReleaseEvent(drag);
        ReleaseEvent(release);
        DeleteMenu(151);
        DisposeMenu(commands);
        if (barBefore != NULL) SetMenuBar(barBefore);
        DrawMenuBar();
    }
    {
        // Mouse tracking regions: the mouse the dispatcher sees entering
        // and leaving a region of a window tells the window.
        Rect regionContent = { 100, 100, 300, 400 };
        WindowRef regionWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &regionContent, &regionWindow);
        ShowWindow(regionWindow);
        SelectWindow(regionWindow);
        RgnHandle area = NewRgn(), elsewhere = NewRgn();
        // Local (60...80, 20...40): the screen's (160...180, 120...140).
        Rect areaBounds = { 20, 60, 40, 80 }, elsewhereBounds = { 0, 0, 5, 5 };
        RectRgn(area, &areaBounds);
        RectRgn(elsewhere, &elsewhereBounds);
        // The record keeps the 32-bit SDK's layout now that our header declares it.
        _Static_assert(sizeof(MouseTrackingRegionID) == 8 && _Alignof(MouseTrackingRegionID) == 2, "MouseTrackingRegionID");
        MouseTrackingRegionID regionID = { 0x74657374, 5 }, readRegionID = { 0, 0 };
        MouseTrackingRef tracking = NULL, second = NULL;
        void *readRefCon = NULL;
        if (CreateMouseTrackingRegion(regionWindow, area, NULL, kMouseTrackingOptionsLocalClip, regionID, &trackingEntered, NULL, &tracking) != noError
            || tracking == NULL || GetMouseTrackingRegionID(tracking, &readRegionID) != noError
            || readRegionID.signature != 0x74657374 || readRegionID.id != 5
            || GetMouseTrackingRegionRefCon(tracking, &readRefCon) != noError || readRefCon != &trackingEntered
            || CreateMouseTrackingRegion(NULL, area, NULL, kMouseTrackingOptionsLocalClip, regionID, NULL, NULL, &second) == noError
            || CreateMouseTrackingRegion(regionWindow, NULL, NULL, kMouseTrackingOptionsLocalClip, regionID, NULL, NULL, &second) != parameterError
            || GetMouseTrackingRegionID(NULL, &readRegionID) != parameterError) {
            printf("CreateMouseTrackingRegion: the region, its ID or its value is wrong\n");
            failures++;
        }
        const EventTypeSpec trackingKinds[] = { { kEventClassMouse, kEventMouseEntered }, { kEventClassMouse, kEventMouseExited } };
        EventHandlerRef trackingHandler = NULL;
        InstallEventHandler(GetWindowEventTarget(regionWindow), NoteTracking, 2, trackingKinds, NULL, &trackingHandler);
        EventRef inside = NULL, below = NULL;
        HIPoint insidePoint = { 170, 130 }, belowPoint = { 170, 165 };
        CreateEvent(NULL, kEventClassMouse, kEventMouseMoved, 0, 0, &inside);
        SetEventParameter(inside, kEventParamMouseLocation, typeHIPoint, sizeof insidePoint, &insidePoint);
        CreateEvent(NULL, kEventClassMouse, kEventMouseMoved, 0, 0, &below);
        SetEventParameter(below, kEventParamMouseLocation, typeHIPoint, sizeof belowPoint, &belowPoint);
        SendEventToEventTarget(inside, GetEventDispatcherTarget());
        SendEventToEventTarget(inside, GetEventDispatcherTarget());
        if (trackingEntered != 1 || trackingExited != 0 || trackingSeen != tracking) {
            printf("CreateMouseTrackingRegion: the mouse coming in was not told once (%d, %d)\n", trackingEntered, trackingExited);
            failures++;
        }
        SendEventToEventTarget(below, GetEventDispatcherTarget());
        if (trackingEntered != 1 || trackingExited != 1) {
            printf("CreateMouseTrackingRegion: the mouse leaving was not told (%d, %d)\n", trackingEntered, trackingExited);
            failures++;
        }
        // Disabled, it tells nothing; enabled with the mouse inside, an entry.
        SetMouseTrackingRegionEnabled(tracking, false);
        SendEventToEventTarget(inside, GetEventDispatcherTarget());
        int whileDisabled = trackingEntered;
        SetMouseTrackingRegionEnabled(tracking, true);
        SendEventToEventTarget(inside, GetEventDispatcherTarget());
        if (whileDisabled != 1 || trackingEntered != 2 || trackingExited != 1) {
            printf("SetMouseTrackingRegionEnabled: a disabled region told, or an enabled one did not (%d, %d, %d)\n",
                   whileDisabled, trackingEntered, trackingExited);
            failures++;
        }
        // Moved 35 down, it is under the second point and no longer the first.
        MoveMouseTrackingRegion(tracking, 0, 35, NULL);
        SendEventToEventTarget(inside, GetEventDispatcherTarget());
        int exitsAfterMove = trackingExited;
        SendEventToEventTarget(below, GetEventDispatcherTarget());
        if (exitsAfterMove != 2 || trackingEntered != 3) {
            printf("MoveMouseTrackingRegion: the region did not move (%d, %d)\n", exitsAfterMove, trackingEntered);
            failures++;
        }
        // Clipped away, then to the standard clipping, then back where it was made.
        ClipMouseTrackingRegion(tracking, elsewhere);
        SendEventToEventTarget(below, GetEventDispatcherTarget());
        int exitsAfterClip = trackingExited;
        ClipMouseTrackingRegion(tracking, NULL);
        SendEventToEventTarget(below, GetEventDispatcherTarget());
        int entriesAfterUnclip = trackingEntered;
        ChangeMouseTrackingRegion(tracking, area, NULL);
        SendEventToEventTarget(below, GetEventDispatcherTarget());
        if (exitsAfterClip != 3 || entriesAfterUnclip != 4 || trackingExited != 4) {
            printf("ClipMouseTrackingRegion: the clip or the new area is wrong (%d, %d, %d)\n",
                   exitsAfterClip, entriesAfterUnclip, trackingExited);
            failures++;
        }
        if (SetWindowMouseTrackingRegionsEnabled(regionWindow, 0x74657374, true) != noError
            || ClipWindowMouseTrackingRegions(regionWindow, 0x74657374, NULL) != noError
            || MoveWindowMouseTrackingRegions(regionWindow, 0x74657374, 0, 0, NULL) != noError
            || SetWindowMouseTrackingRegionsEnabled(NULL, 0x74657374, true) == noError
            || RetainMouseTrackingRegion(tracking) != noError || ReleaseMouseTrackingRegion(tracking) != noError
            || GetMouseTrackingRegionID(tracking, &readRegionID) != noError
            || ReleaseWindowMouseTrackingRegions(regionWindow, 0x74657374) != noError
            || GetMouseTrackingRegionID(tracking, &readRegionID) != parameterError
            || ReleaseMouseTrackingRegion(tracking) != parameterError || RetainMouseTrackingRegion(tracking) != parameterError) {
            printf("ReleaseWindowMouseTrackingRegions: the region's owners are wrong\n");
            failures++;
        }
        // A window's regions go with it.
        regionID.id = 6;
        CreateMouseTrackingRegion(regionWindow, area, elsewhere, kMouseTrackingOptionsGlobalClip, regionID, NULL, NULL, &second);
        DisposeWindow(regionWindow);
        if (second == NULL || GetMouseTrackingRegionRefCon(second, &readRefCon) != parameterError) {
            printf("DisposeWindow: a mouse tracking region outlived its window\n");
            failures++;
        }
        ReleaseEvent(inside);
        ReleaseEvent(below);
        DisposeRgn(area);
        DisposeRgn(elsewhere);
    }
    {
        // The Keyboard Layout API: one layout, the U.S. one, found by its
        // place, identifier and name, and KeyTranslate with it.
        CFIndex layoutCount = 0;
        KeyboardLayoutRef current = NULL, byIndex = NULL, byIdentifier = NULL, byName = NULL, none = NULL;
        CFStringRef usName = CFStringCreateWithCString(NULL, "U.S.", kCFStringEncodingASCII);
        CFStringRef otherName = CFStringCreateWithCString(NULL, "Elsewhere", kCFStringEncodingASCII);
        if (KLGetKeyboardLayoutCount(&layoutCount) != noError || layoutCount != 1
            || KLGetCurrentKeyboardLayout(&current) != noError || current == NULL
            || KLGetKeyboardLayoutAtIndex(0, &byIndex) != noError || byIndex != current
            || KLGetKeyboardLayoutWithIdentifier(kKLUSKeyboard, &byIdentifier) != noError || byIdentifier != current
            || KLGetKeyboardLayoutWithName(usName, &byName) != noError || byName != current
            || KLGetKeyboardLayoutAtIndex(1, &none) != parameterError || none != NULL
            || KLGetKeyboardLayoutWithIdentifier(77, &none) != parameterError
            || KLGetKeyboardLayoutWithName(otherName, &none) != parameterError
            || KLGetKeyboardLayoutCount(NULL) != parameterError
            || KLSetCurrentKeyboardLayout(current) != noError || KLSetCurrentKeyboardLayout(NULL) != parameterError) {
            printf("KLGetCurrentKeyboardLayout: the U.S. layout is not found (%ld)\n", (long)layoutCount);
            failures++;
        }
        const void *identifier = &layoutCount, *kind = NULL, *unicodeData = NULL, *oldData = &layoutCount, *name = NULL;
        if (KLGetKeyboardLayoutProperty(current, kKLIdentifier, &identifier) != noError || identifier != NULL
            || KLGetKeyboardLayoutProperty(current, kKLKind, &kind) != noError || (SInt32)(long)kind != kKLuchrKind
            || KLGetKeyboardLayoutProperty(current, kKLuchrData, &unicodeData) != noError || unicodeData == NULL
            || KLGetKeyboardLayoutProperty(current, kKLKCHRData, &oldData) != noError || oldData != NULL
            || KLGetKeyboardLayoutProperty(current, kKLName, &name) != noError || name == NULL
            || CFStringCompare((CFStringRef)name, usName, 0) != kCFCompareEqualTo
            || KLGetKeyboardLayoutProperty(current, 100, &name) != parameterError
            || KLGetKeyboardLayoutProperty(NULL, kKLName, &name) != parameterError) {
            printf("KLGetKeyboardLayoutProperty: a property is wrong\n");
            failures++;
        }
        // Key code 0 types "a", "A" with shift (0x02 in the high byte),
        // and the up stroke's bit changes nothing; the shift key types none.
        UInt32 keyState = 0;
        if (KeyTranslate(NULL, 0x00, &keyState) != 'a' || KeyTranslate(NULL, 0x0200, &keyState) != 'A'
            || KeyTranslate(NULL, 0x0080, &keyState) != 'a' || KeyTranslate(NULL, 0x12, NULL) != '1'
            || KeyTranslate(NULL, 0x38, &keyState) != 0 || keyState != 0) {
            printf("KeyTranslate: the characters are wrong\n");
            failures++;
        }
        CFRelease(usName);
        CFRelease(otherName);
    }
    {
        // The debugging calls describe what they are given, in our own
        // words: the window list and groups on standard output, the rest
        // on standard error.
        static char listed[32768];
        Rect debugBounds = { 120, 120, 220, 320 };
        ControlRef debugRoot = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &debugBounds, &debugWindow);
        SetWTitle(debugWindow, (ConstStr255Param) "\010Debugged");
        CreateRootControl(debugWindow, &debugRoot);
        // An empty queue, so its description stays within the pipe.
        FlushEventQueue(GetMainEventQueue());
        if (Captured(1, DebugListWindows, listed, sizeof listed) <= 0 || strncmp(listed, "Window list: ", 13) != 0
            || strstr(listed, "\"Debugged\"") == NULL) {
            printf("DebugPrintWindowList: the window is not listed\n");
            failures++;
        }
        if (Captured(1, DebugListGroups, listed, sizeof listed) <= 0 || strncmp(listed, "Window group 0x", 15) != 0
            || strstr(listed, "\"Debugged\"") == NULL) {
            printf("DebugPrintAllWindowGroups: the window's group is not listed\n");
            failures++;
        }
        if (Captured(2, DebugDescribe, listed, sizeof listed) <= 0 || strncmp(listed, "Window 0x", 9) != 0
            || strstr(listed, "Control 0x") == NULL || strstr(listed, "Event queue: ") == NULL
            || strstr(listed, "Event tracing is off: 0 traced") == NULL) {
            printf("DebugPrintWindow: the window, its controls, the queue or the trace is not described\n");
            failures++;
        }
        if (Captured(2, DebugDescribeNothing, listed, sizeof listed) <= 0 || strstr(listed, "not a window") == NULL
            || strstr(listed, "not a dialog") == NULL) {
            printf("DebugPrintWindow: nothing was said of what is not there\n");
            failures++;
        }
        // A traced event is described as the dispatcher gets it, only
        // while tracing is on and only its own kind.
        DebugTraceEvent(0x64627567, 7, true);
        DebugTraceEventByName("kEventMouseDown", true);
        debugKind = 7;
        int quiet = Captured(2, DebugSendEvent, listed, sizeof listed);
        DebugSetEventTraceEnabled(true);
        int traced = Captured(2, DebugSendEvent, listed, sizeof listed);
        int described = strncmp(listed, "Event 'dbug' kind 7", 19) == 0;
        debugKind = 8;
        int other = Captured(2, DebugSendEvent, listed, sizeof listed);
        Captured(2, DebugPrintTracedEvents, listed, sizeof listed);
        if (quiet != 0 || traced <= 0 || !described || other != 0
            || strncmp(listed, "Event tracing is on: 2 traced", 29) != 0 || strstr(listed, "'dbug' kind 7") == NULL
            || strstr(listed, "kEventMouseDown") == NULL) {
            printf("DebugTraceEvent: the trace is wrong (%d, %d, %d, %d)\n", quiet, traced, described, other);
            failures++;
        }
        DebugTraceEvent(0x64627567, 7, false);
        DebugTraceEventByName("kEventMouseDown", false);
        DebugSetEventTraceEnabled(false);
        DisposeWindow(debugWindow);
    }
    {
        // Edit text controls and the keyboard focus: set, moved in the
        // order the controls were made, typed into and clicked.
        Rect focusContent = { 100, 100, 300, 400 }, firstBounds = { 20, 20, 40, 220 }, secondBounds = { 50, 20, 70, 220 };
        WindowRef focusWindow = NULL, otherWindow = NULL;
        ControlRef focusRoot = NULL, first = NULL, second = NULL, focused = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &focusContent, &focusWindow);
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &focusContent, &otherWindow);
        CreateRootControl(focusWindow, &focusRoot);
        ShowWindow(focusWindow);
        SelectWindow(focusWindow);
        if (!IsWindowActive(focusWindow)) ActivateWindow(focusWindow, true);
        ControlKind firstKind = { 0, 0 }, secondKind = { 0, 0 };
        if (CreateEditTextControl(focusWindow, &firstBounds, CFSTR("ab"), false, false, NULL, &first) != noError
            || CreateEditUnicodeTextControl(focusWindow, &secondBounds, CFSTR("key"), true, NULL, &second) != noError
            || CreateEditTextControl(focusWindow, NULL, NULL, false, false, NULL, &focused) != parameterError
            || GetControlKind(first, &firstKind) != noError || firstKind.kind != 0x65747874
            || GetControlKind(second, &secondKind) != noError || secondKind.kind != 0x65757478) {
            printf("CreateEditTextControl: the controls are wrong\n");
            failures++;
        }
        if (SetKeyboardFocus(focusWindow, first, kControlEditTextPart) != noError
            || GetKeyboardFocus(focusWindow, &focused) != noError || focused != first
            || SetKeyboardFocus(otherWindow, first, kControlEditTextPart) != -30584
            || AdvanceKeyboardFocus(otherWindow) != -30586
            || AdvanceKeyboardFocus(focusWindow) != noError
            || GetKeyboardFocus(focusWindow, &focused) != noError || focused != second
            || ReverseKeyboardFocus(focusWindow) != noError
            || GetKeyboardFocus(focusWindow, &focused) != noError || focused != first
            || ClearKeyboardFocus(focusWindow) != noError
            || GetKeyboardFocus(focusWindow, &focused) != noError || focused != NULL) {
            printf("SetKeyboardFocus: the focus is not where it was put\n");
            failures++;
        }
        // Typing, with a filter that blocks x and capitalises y.
        char typed[16] = { 0 };
        Size typedSize = 0;
        ControlEditTextSelectionRec chosen = { 0, 1 };
        ControlKeyFilterProcPtr filter = FilterKey;
        SetControlData(first, kControlEntireControl, kControlEditTextKeyFilterTag, sizeof filter, &filter);
        SetControlData(first, kControlEntireControl, kControlEditTextSelectionTag, sizeof chosen, &chosen);
        if (HandleControlKey(first, 0, 'x', 0) != 0 || HandleControlKey(first, 0, 'y', 0) != kControlEditTextPart
            || HandleControlKey(first, 0, '\t', 0) != 0 || filteredKeys != 3
            || GetControlData(first, kControlEntireControl, kControlEditTextTextTag, sizeof typed, typed, &typedSize) != noError
            || typedSize != 2 || memcmp(typed, "Yb", 2) != 0
            || GetControlData(first, kControlEntireControl, kControlEditTextSelectionTag, sizeof chosen, &chosen, NULL) != noError
            || chosen.selStart != 1 || chosen.selEnd != 1) {
            printf("HandleControlKey: the text is '%.*s' (%d keys, %d to %d)\n", (int)typedSize, typed, filteredKeys,
                   chosen.selStart, chosen.selEnd);
            failures++;
        }
        // A password's own characters are only its own tag's to give.
        if (GetControlData(second, kControlEntireControl, kControlEditTextPasswordTag, sizeof typed, typed, &typedSize) != noError
            || typedSize != 3 || memcmp(typed, "key", 3) != 0
            || GetControlData(second, kControlEntireControl, kControlEditTextTextTag, sizeof typed, typed, &typedSize) != noError
            || typedSize != 3 || memcmp(typed, "\245\245\245", 3) != 0
            || GetControlData(first, kControlEntireControl, kControlEditTextPasswordTag, sizeof typed, typed, &typedSize) != -30581) {
            printf("GetControlData: the password's text is wrong\n");
            failures++;
        }
        // With the standard handler a click takes the focus and the keys
        // that follow are typed; Command's are not.
        InstallStandardEventHandler(GetWindowEventTarget(focusWindow));
        const HIPoint onSecond = { 310, 160 };
        EventRef pressed = NULL, released = NULL, key = NULL;
        CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, 0, &pressed);
        SetEventParameter(pressed, kEventParamMouseLocation, typeHIPoint, sizeof onSecond, &onSecond);
        CreateEvent(NULL, kEventClassMouse, kEventMouseUp, 0, 0, &released);
        SetEventParameter(released, kEventParamMouseLocation, typeHIPoint, sizeof onSecond, &onSecond);
        PostEventToQueue(GetMainEventQueue(), released, kEventPriorityStandard);
        OSStatus pressedStatus = SendEventToEventTarget(pressed, GetEventDispatcherTarget());
        GetKeyboardFocus(focusWindow, &focused);
        const char letter = 's';
        const UInt32 letterCode = 1, plainKeys = 0, commandKeys = cmdKey;
        CreateEvent(NULL, kEventClassKeyboard, kEventRawKeyDown, 0, 0, &key);
        SetEventParameter(key, kEventParamKeyMacCharCodes, 'TEXT', sizeof letter, &letter);
        SetEventParameter(key, kEventParamKeyCode, 'magn', sizeof letterCode, &letterCode);
        SetEventParameter(key, kEventParamKeyModifiers, 'magn', sizeof commandKeys, &commandKeys);
        SendEventToEventTarget(key, GetEventDispatcherTarget());
        SetEventParameter(key, kEventParamKeyModifiers, 'magn', sizeof plainKeys, &plainKeys);
        OSStatus keyStatus = SendEventToEventTarget(key, GetEventDispatcherTarget());
        GetControlData(second, kControlEntireControl, kControlEditTextPasswordTag, sizeof typed, typed, &typedSize);
        if (pressedStatus != noError || focused != second || keyStatus != noError || typedSize != 4 || memcmp(typed, "keys", 4) != 0) {
            printf("InstallStandardEventHandler: the click or the key did not reach the edit text (%d, %d, %d, '%.*s')\n",
                   (int)pressedStatus, focused == second, (int)keyStatus, (int)typedSize, typed);
            failures++;
        }
        ReleaseEvent(pressed);
        ReleaseEvent(released);
        ReleaseEvent(key);
        DisposeWindow(focusWindow);
        DisposeWindow(otherWindow);
    }
    {
        // A user pane's other procedures, each called for its feature.
        Rect ownerContent = { 100, 100, 300, 400 }, ownBounds = { 20, 20, 60, 120 }, plainBounds = { 80, 20, 120, 120 };
        WindowRef paneWindow = NULL;
        ControlRef paneRoot = NULL, own = NULL, plainPane = NULL, focused = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &ownerContent, &paneWindow);
        CreateRootControl(paneWindow, &paneRoot);
        ShowWindow(paneWindow);
        const UInt32 paneFeatures = kControlSupportsFocus | kControlWantsIdle | kControlWantsActivate | kControlHandlesTracking;
        CreateUserPaneControl(paneWindow, &ownBounds, paneFeatures, &own);
        CreateUserPaneControl(paneWindow, &plainBounds, 0, &plainPane);
        ControlUserPaneIdleProcPtr idle = PaneIdle;
        ControlUserPaneActivateProcPtr activate = PaneActivate;
        ControlUserPaneFocusProcPtr focus = PaneFocus;
        ControlUserPaneKeyDownProcPtr keyDownProc = PaneKeyDown;
        ControlUserPaneTrackingProcPtr trackProc = PaneTrack;
        ControlRef panes[2] = { own, plainPane };
        for (int index = 0; index < 2; index++) {
            SetControlData(panes[index], 0, kControlUserPaneIdleProcTag, sizeof idle, &idle);
            SetControlData(panes[index], 0, kControlUserPaneActivateProcTag, sizeof activate, &activate);
            SetControlData(panes[index], 0, kControlUserPaneFocusProcTag, sizeof focus, &focus);
            SetControlData(panes[index], 0, kControlUserPaneKeyDownProcTag, sizeof keyDownProc, &keyDownProc);
            SetControlData(panes[index], 0, kControlUserPaneTrackingProcTag, sizeof trackProc, &trackProc);
        }
        IdleControls(paneWindow);
        DeactivateControl(own);
        DeactivateControl(own);
        ActivateControl(own);
        DeactivateControl(plainPane);
        Point paneStart = { 30, 30 };
        if (paneIdles != 1 || paneActivations != 11 || TrackControl(own, paneStart, (ControlActionUPP)-1) != 2
            || TrackControl(plainPane, paneStart, (ControlActionUPP)-1) != 0) {
            printf("IdleControls: a pane's idle, activation or tracking procedure is wrong (%d, %d)\n", paneIdles, paneActivations);
            failures++;
        }
        OSErr refused = SetKeyboardFocus(paneWindow, own, 9);
        if (refused != -30585 || SetKeyboardFocus(paneWindow, plainPane, 1) != -30582
            || SetKeyboardFocus(paneWindow, own, 1) != noError || GetKeyboardFocus(paneWindow, &focused) != noError || focused != own
            || HandleControlKey(own, 0, 'k', 0) != 1 || paneCharacter != 'k' || HandleControlKey(plainPane, 0, 'p', 0) != 0
            || AdvanceKeyboardFocus(paneWindow) != noError || paneFocused != 2 || paneFocusAsked != kControlFocusNextPart
            || ClearKeyboardFocus(paneWindow) != noError || paneFocused != 0 || paneFocusAsked != kControlFocusNoPart
            || paneFocusCalls != 4 || GetKeyboardFocus(paneWindow, &focused) != noError || focused != NULL) {
            printf("SetKeyboardFocus: a pane's focus or key procedure is wrong (%d, %d, %d, %d)\n", refused, paneFocusCalls,
                   paneFocused, paneCharacter);
            failures++;
        }
        DisposeWindow(paneWindow);
    }
    {
        // A clock's fields, its date's tags and its event, and a group box
        // with a pop-up button for its title.
        Rect clockContent = { 100, 100, 300, 400 }, clockBounds = { 10, 10, 32, 160 }, dayBounds = { 40, 10, 62, 160 };
        Rect boxBounds = { 70, 10, 180, 280 };
        WindowRef clockWindow = NULL;
        ControlRef clockRoot = NULL, timer = NULL, day = NULL, popBox = NULL, wrong = NULL;
        ControlKind clockKind = { 0, 0 }, boxKind = { 0, 0 };
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &clockContent, &clockWindow);
        CreateRootControl(clockWindow, &clockRoot);
        ShowWindow(clockWindow);
        if (CreateClockControl(clockWindow, &clockBounds, kControlClockTypeHourMinuteSecond, kControlClockNoFlags, &timer) != noError
            || CreateClockControl(clockWindow, &dayBounds, kControlClockTypeMonthDayYear, kControlClockIsDisplayOnly, &day) != noError
            || CreateClockControl(clockWindow, &dayBounds, 4, 0, &wrong) != parameterError
            || GetControlKind(timer, &clockKind) != noError || clockKind.kind != kControlKindClock) {
            printf("CreateClockControl: the clocks are wrong\n");
            failures++;
        }
        const EventTypeSpec clockEvent = { kEventClassClockView, kEventClockDateOrTimeChanged };
        InstallEventHandler(GetControlEventTarget(timer), ClockChanged, 1, &clockEvent, &timer, NULL);
        // A LongDateRec's fourteen fields: the era, year, month, day, hour,
        // minute, second, day of the week and the rest.
        SInt16 when[14] = { 0, 2005, 4, 29, 18, 59 }, read[14] = { 0 };
        if (SetControlData(timer, 0, kControlClockLongDateTag, sizeof when, when) != noError
            || GetControlData(timer, 0, kControlClockLongDateTag, sizeof read, read, NULL) != noError
            || read[1] != 2005 || read[2] != 4 || read[3] != 29 || read[4] != 18 || read[5] != 59
            || read[7] != 6 || clockChanges != 0) {
            printf("SetControlData: the clock reads %d/%d/%d %d:%d\n", read[2], read[3], read[1], read[4],
                   read[5]);
            failures++;
        }
        // The up arrow key steps the minute alone; typing changes the hour.
        if (SetKeyboardFocus(clockWindow, day, kControlClockPart) != -30582
            || SetKeyboardFocus(clockWindow, timer, kControlClockMinuteMonthPart) != noError
            || HandleControlKey(timer, 0, 0x1E, 0) != kControlClockMinuteMonthPart
            || SetKeyboardFocus(clockWindow, timer, kControlClockHourDayPart) != noError
            || HandleControlKey(timer, 0, '7', 0) != kControlClockHourDayPart
            || HandleControlKey(timer, 0, 'x', 0) != 0
            || GetControlData(timer, 0, kControlClockLongDateTag, sizeof read, read, NULL) != noError
            || read[4] != 19 || read[5] != 0 || clockChanges != 2) {
            printf("HandleControlKey: the clock reads %d:%d after %d changes\n", read[4], read[5], clockChanges);
            failures++;
        }
        // The upper arrow at the clock's right steps the focused hour.
        Point onArrow = { 14, 152 };
        ControlPartCode arrowPart = TrackControl(timer, onArrow, NULL);
        GetControlData(timer, 0, kControlClockLongDateTag, sizeof read, read, NULL);
        if (arrowPart != kControlUpButtonPart || read[4] != 20 || clockChanges != 3) {
            printf("TrackControl: a clock's arrow answered %d, the hour is %d\n", arrowPart, read[4]);
            failures++;
        }
        MenuRef units = NewMenu(152, (ConstStr255Param)"\005Units");
        AppendMenu(units, (ConstStr255Param)"\015Inches;Points");
        InsertMenu(units, kInsertHierarchicalMenu);
        MenuRef boxMenu = NULL;
        UInt32 boxFeatures = 0;
        if (CreatePopupGroupBoxControl(clockWindow, &boxBounds, CFSTR("Units"), true, 152, true, 0, 0, 0, &popBox) != noError
            || GetControlKind(popBox, &boxKind) != noError || boxKind.kind != kControlKindPopupGroupBox
            || GetControl32BitMaximum(popBox) != 2 || GetControl32BitValue(popBox) != 1
            || GetControlData(popBox, 0, kControlGroupBoxMenuRefTag, sizeof boxMenu, &boxMenu, NULL) != noError || boxMenu != units
            || GetControlFeatures(popBox, &boxFeatures) != noError || !(boxFeatures & kControlSupportsEmbedding)) {
            printf("CreatePopupGroupBoxControl: the group box or its menu is wrong\n");
            failures++;
        }
        DrawControls(clockWindow);
        IdleControls(clockWindow);
        DisposeWindow(clockWindow);
        DeleteMenu(152);
        DisposeMenu(units);
    }
    {
        // Scrolling text boxes over 'TEXT' 140, made both ways.
        Rect textContent = { 100, 100, 300, 400 }, barBounds = { 10, 10, 190, 150 }, selfBounds = { 10, 160, 70, 290 };
        WindowRef textWindow = NULL;
        ControlRef withBar = NULL, itself = NULL;
        ControlKind textKind = { 0, 0 };
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &textContent, &textWindow);
        ShowWindow(textWindow);
        OSStatus textStatus = CreateScrollingTextBoxControl(textWindow, &barBounds, 140, false, 0, 0, 0, &withBar);
        itself = NewControl(textWindow, &selfBounds, (ConstStr255Param)"\0", true, 140, 60, 5, kControlScrollTextBoxAutoScrollProc, 0);
        UInt32 before = 0, between = 0;
        UInt16 amount = 0;
        SInt16 contents = 140;
        Boolean animating = false;
        if (textStatus != noError || !itself || GetControlKind(withBar, &textKind) != noError
            || textKind.kind != kControlKindScrollingTextBox || GetControl32BitValue(itself) != 0
            || GetControlData(itself, 0, kControlScrollTextBoxDelayBeforeAutoScrollTag, sizeof before, &before, NULL) != noError
            || GetControlData(itself, 0, kControlScrollTextBoxDelayBetweenAutoScrollTag, sizeof between, &between, NULL) != noError
            || GetControlData(itself, 0, kControlScrollTextBoxAutoScrollAmountTag, sizeof amount, &amount, NULL) != noError
            || GetControlData(itself, 0, kControlScrollTextBoxAnimatingTag, sizeof animating, &animating, NULL) != noError
            || GetControlData(itself, 0, kControlScrollTextBoxContentsTag, sizeof contents, &contents, NULL) != -30581
            || before != 60 || between != 5 || amount != 1 || !animating) {
            printf("CreateScrollingTextBoxControl: the boxes are wrong (%d, %lu, %lu, %u, %d)\n", (int)textStatus,
                   (unsigned long)before, (unsigned long)between, amount, animating);
            failures++;
        }
        // The thumb is under the upper arrow until the text scrolls: its
        // region moves only if the resource's text was read. The box is
        // tall enough for one line to move it.
        Rect thumbBefore = { 0, 0, 0, 0 }, thumbAfter = { 0, 0, 0, 0 };
        RgnHandle thumb = NewRgn();
        GetControlRegion(withBar, kControlIndicatorPart, thumb);
        GetRegionBounds(thumb, &thumbBefore);
        Point onDown = { 184, 142 };
        ControlPartCode downPart = TrackControl(withBar, onDown, NULL);
        GetControlRegion(withBar, kControlIndicatorPart, thumb);
        GetRegionBounds(thumb, &thumbAfter);
        DisposeRgn(thumb);
        if (downPart != kControlDownButtonPart || thumbBefore.top != 26 || thumbAfter.top <= thumbBefore.top) {
            printf("TrackControl: a text box's arrow answered %d, its thumb went from %d to %d\n", downPart, thumbBefore.top,
                   thumbAfter.top);
            failures++;
        }
        if (SetControlData(withBar, 0, kControlScrollTextBoxContentsTag, sizeof contents, &contents) != noError) {
            printf("SetControlData: a text box's contents were not taken\n");
            failures++;
        }
        IdleControls(textWindow);
        DrawControls(textWindow);
        DisposeWindow(textWindow);
    }
    {
        // List boxes: one from the call, sized to whole rows, and one from
        // 'ldes' 141, drawn by a registered definition.
        Rect boxContent = { 100, 100, 300, 400 }, boxBounds = { 10, 10, 112, 130 }, otherBounds = { 10, 150, 112, 290 };
        WindowRef boxWindow = NULL;
        ControlRef box = NULL, other = NULL, under = NULL;
        ControlKind boxKind = { 0, 0 };
        ListHandle inBox = NULL, inOther = NULL;
        Rect sized = { 0, 0, 0, 0 };
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &boxContent, &boxWindow);
        ShowWindow(boxWindow);
        OSStatus boxStatus = CreateListBoxControl(boxWindow, &boxBounds, true, 9, 1, false, true, 16, 0, false, NULL, &box);
        OSErr boxError = GetControlData(box, 0, kControlListBoxListHandleTag, sizeof inBox, &inBox, NULL);
        GetControlBounds(box, &sized);
        if (boxStatus != noError || boxError != noError || !inBox || GetControlKind(box, &boxKind) != noError
            || boxKind.kind != kControlKindListBox || sized.bottom != 108 || (**inBox).rView.top != 11
            || (**inBox).rView.right != 114 || (**inBox).rView.bottom != 107 || (**inBox).dataBounds.bottom != 9
            || !(**inBox).vScroll || (**inBox).hScroll) {
            printf("CreateListBoxControl: the box or its list is wrong (%d, %d, %d)\n", (int)boxStatus, boxError, sized.bottom);
            failures++;
        } else {
            Point onBar = { 14, 120 }, inSecond = { 30, 20 };
            ControlPartCode barPart = FindControl(onBar, boxWindow, &under);
            ControlRef barOwner = under;
            ControlPartCode once = HandleControlClick(box, inSecond, 0, NULL);
            ControlPartCode twice = HandleControlClick(box, inSecond, 0, NULL);
            Boolean doubled = false;
            GetControlData(box, 0, kControlListBoxDoubleClickTag, sizeof doubled, &doubled, NULL);
            Cell chosen = { 0, 0 };
            Boolean any = LGetSelect(true, &chosen, inBox);
            if (barPart != kControlListBoxPart || barOwner != box || once != kControlListBoxPart
                || twice != kControlListBoxDoubleClickPart || !doubled || !any || chosen.v != 1) {
                printf("HandleControlClick: a list box answered %d, %d and %d, with row %d\n", barPart, once, twice, chosen.v);
                failures++;
            }
            // Down seven rows: the ninth shows only once the list scrolls.
            ControlPartCode key = 0;
            for (int press = 0; press < 7; press++) key = HandleControlKey(box, 125, 0x1F, 0);
            chosen.v = 0;
            LGetSelect(true, &chosen, inBox);
            if (key != kControlListBoxPart || chosen.v != 8 || (**inBox).visible.top != 3 || HandleControlKey(box, 0, 'a', 0) != 0) {
                printf("HandleControlKey: a list box's arrow answered %d, with row %d\n", key, chosen.v);
                failures++;
            }
            MoveControl(box, 20, 30);
            if ((**inBox).rView.top != 31 || (**inBox).rView.left != 21) {
                printf("MoveControl: a list box's list did not move\n");
                failures++;
            }
        }
        ListDefSpec counting;
        counting.defType = kListDefUserProcType;
        counting.u.userProc = CountingListDefinition;
        RegisterListDefinition(77, &counting);
        other = NewControl(boxWindow, &otherBounds, (ConstStr255Param)"\0", true, 141, 0, 0, kControlListBoxProc, 0);
        GetControlData(other, 0, kControlListBoxListHandleTag, sizeof inOther, &inOther, NULL);
        if (!inOther || (**inOther).dataBounds.bottom != 3 || (**inOther).dataBounds.right != 2 || (**inOther).cellSize.v != 20
            || (**inOther).cellSize.h != 40 || !(**inOther).vScroll || listStarts != 1 || listDraws != 0) {
            printf("NewControl: a list box is wrong (%d, %d)\n", listStarts, listDraws);
            failures++;
        }
        // A font style: the list's cells are drawn in it, and the port keeps
        // its own font.
        ControlFontStyleRec fontStyle, readStyle;
        memset(&fontStyle, 0, sizeof fontStyle);
        fontStyle.flags = kControlUseSizeMask;
        fontStyle.size = 9;
        short portSize = GetPortTextSize(GetWindowPort(boxWindow));
        OSErr styleError = SetControlFontStyle(other, &fontStyle);
        if (styleError != noError || listDraws != 6 || listFontSize != 9 || GetPortTextSize(GetWindowPort(boxWindow)) != portSize) {
            printf("SetControlFontStyle: a list box answered %d, with %d draws at size %d\n", styleError, listDraws, listFontSize);
            failures++;
        }
        fontStyle.flags = 0;
        SetControlFontStyle(other, &fontStyle);
        if (listDraws != 12 || listFontSize != portSize || SetControlFontStyle(NULL, &fontStyle) != -30584
            || SetControlFontStyle(other, NULL) != parameterError) {
            printf("SetControlFontStyle: a cleared style left size %d, after %d draws\n", listFontSize, listDraws);
            failures++;
        }
        listDraws = 0;
        // Static text has the colors too, from when it is made.
        ControlRef colored = NULL;
        Rect coloredBounds = { 150, 10, 180, 60 };
        Size styleSize = 0;
        fontStyle.flags = kControlUseBackColorMask | kControlUseJustMask;
        fontStyle.just = 1;
        fontStyle.backColor.blue = 0xFFFF;
        OSStatus coloredStatus = CreateStaticTextControl(boxWindow, &coloredBounds, NULL, &fontStyle, &colored);
        memset(&readStyle, 0, sizeof readStyle);
        OSErr readError = GetControlData(colored, 0, kControlFontStyleTag, sizeof readStyle, &readStyle, &styleSize);
        Draw1Control(colored);
        if (coloredStatus != noError || readError != noError || styleSize != 24 || memcmp(&readStyle, &fontStyle, 24) != 0) {
            printf("CreateStaticTextControl: the style is wrong: %d, %ld bytes\n", readError, (long)styleSize);
            failures++;
        }
        DisposeControl(colored);
        Draw1Control(other);
        SInt16 standard = 0;
        OSErr standardError = SetControlData(other, 0, kControlListBoxLDEFTag, sizeof standard, &standard);
        if (listDraws != 6 || standardError != noError || listCloses != 1) {
            printf("RegisterListDefinition: %d draws and %d closes\n", listDraws, listCloses);
            failures++;
        }
        RegisterListDefinition(77, NULL);
        // A dialog's control item takes its initial value too: 'CNTL' 128,
        // changed in memory to a list box described by 'ldes' 141.
        Handle controlResource = GetResource('CNTL', 128);
        if (controlResource && *controlResource) {
            unsigned char kept[18];
            memcpy(kept, *controlResource, sizeof kept);
            put16((unsigned char *)*controlResource + 8, 141);
            put16((unsigned char *)*controlResource + 16, kControlListBoxProc);
            DialogRef listDialog = GetNewDialog(129, NULL, (WindowRef)-1L);
            ControlRef inDialog = NULL;
            ListHandle dialogList = NULL;
            GetDialogItemAsControl(listDialog, 5, &inDialog);
            GetControlData(inDialog, 0, kControlListBoxListHandleTag, sizeof dialogList, &dialogList, NULL);
            if (!dialogList || (**dialogList).dataBounds.bottom != 3) {
                printf("GetNewDialog: a list box item has no list, or the wrong one\n");
                failures++;
            }
            DisposeDialog(listDialog);
            memcpy(*controlResource, kept, sizeof kept);
        } else {
            printf("GetResource: 'CNTL' 128 is missing\n");
            failures++;
        }
        DisposeControl(box);
        DisposeWindow(boxWindow);
    }
    {
        // Controls with the program's own definition.
        _Static_assert(sizeof(ControlTrackingRec) == 10 && sizeof(ControlKeyDownRec) == 6 && sizeof(ControlDataAccessRec) == 16
                       && sizeof(ControlCalcSizeRec) == 6 && sizeof(ControlBackgroundRec) == 4 && sizeof(ControlApplyTextColorRec) == 4,
                       "control definition records");
        _Static_assert(sizeof(ControlGetRegionRec) == 6 && sizeof(ControlSetCursorRec) == 8 && sizeof(ControlContextualMenuClickRec) == 6
                       && sizeof(ControlClickActivationRec) == 10 && sizeof(ControlDefSpec) == 8, "control definition records");
        Rect knobContent = { 100, 100, 300, 400 }, knobBounds = { 10, 10, 40, 110 }, sliderBounds = { 50, 10, 70, 110 };
        WindowRef knobWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &knobContent, &knobWindow);
        ShowWindow(knobWindow);
        ControlRef knobRoot = NULL, knob = NULL, refused = NULL, inside = NULL;
        CreateRootControl(knobWindow, &knobRoot);
        ControlDefSpec spec = { kControlDefProcPtr, { .defProc = NewControlDefUPP(KnobDefinition) } };
        ControlDefSpec classSpec = { kControlDefObjectClass, { .classRef = &spec } };
        Collection values = NewCollection();
        SInt32 mine = 99, minimum = -5, maximum = 100000, value = 70000;
        SInt16 variation = 6;
        AddCollectionItem(values, 'mine', 0, sizeof mine, &mine);
        OSStatus knobRefusal = CreateCustomControl(knobWindow, &knobBounds, &spec, values, &refused);
        UInt16 knobCount = 9;
        CountSubControls(knobRoot, &knobCount);
        if (knobRefusal != 1234 || refused || knobCount != 0 || knobTold[dispCntl] != 0
            || CreateCustomControl(knobWindow, &knobBounds, &classSpec, NULL, &refused) == noError
            || CreateCustomControl(knobWindow, &knobBounds, NULL, NULL, &refused) != parameterError) {
            printf("CreateCustomControl: a refused control was made (%d, %d)\n", (int)knobRefusal, knobCount);
            failures++;
        }
        mine = 7;
        AddCollectionItem(values, 'mine', 0, sizeof mine, &mine);
        AddCollectionItem(values, kControlCollectionTagMinimum, 0, sizeof minimum, &minimum);
        AddCollectionItem(values, kControlCollectionTagMaximum, 0, sizeof maximum, &maximum);
        AddCollectionItem(values, kControlCollectionTagValue, 0, sizeof value, &value);
        AddCollectionItem(values, kControlCollectionTagVarCode, 0, sizeof variation, &variation);
        AddCollectionItem(values, kControlCollectionTagTitle, 0, 4, "Knob");
        OSStatus knobStatus = CreateCustomControl(knobWindow, &knobBounds, &spec, values, &knob);
        DisposeCollection(values);
        Str255 knobTitle = { 0 };
        GetControlTitle(knob, knobTitle);
        ControlKind knobKind = { 1, 1 };
        UInt32 knobFeatures = 0;
        if (knobStatus != noError || !knob || knobStored != 7 || knobVariation != 6 || GetControlVariant(knob) != 6
            || GetControl32BitValue(knob) != 70000 || GetControl32BitMinimum(knob) != -5 || GetControl32BitMaximum(knob) != 100000
            || knobTitle[0] != 4 || memcmp(knobTitle + 1, "Knob", 4) != 0
            || GetControlKind(knob, &knobKind) != noError || knobKind.signature != 0 || knobKind.kind != 0
            || GetControlFeatures(knob, &knobFeatures) != noError || !(knobFeatures & kControlSupportsDragAndDrop)) {
            printf("CreateCustomControl: the control is wrong (%d, %ld, %d, %ld)\n", (int)knobStatus, (long)knobStored, knobVariation,
                   (long)GetControl32BitValue(knob));
            failures++;
        }
        int draws = knobTold[drawCntl];
        Draw1Control(knob);
        HideControl(knob);
        Draw1Control(knob);
        if (knobTold[drawCntl] != draws + 1) {
            printf("Draw1Control: a definition was told to draw %d times\n", knobTold[drawCntl] - draws);
            failures++;
        }
        ShowControl(knob);
        // Finding, tracking, focus, keys, idle time and activation.
        Point inKnob = { 20, 30 };
        ControlRef foundKnob = NULL, focused = NULL;
        ControlPartCode knobFound = FindControl(inKnob, knobWindow, &foundKnob);
        ControlPartCode knobTracked = HandleControlClick(knob, inKnob, 0x0200, NULL);
        OSErr knobFocus = SetKeyboardFocus(knobWindow, knob, kControlFocusNextPart);
        GetKeyboardFocus(knobWindow, &focused);
        if (knobFound != 77 || foundKnob != knob || TestControl(knob, inKnob) != 77 || knobTracked != 30 + 0x0200
            || knobFocus != noError || focused != knob || HandleControlKey(knob, 0, 'k', 0) != 3 || HandleControlKey(knob, 0, 'j', 0) != 0) {
            printf("CreateCustomControl: the part, the tracking or the focus is wrong (%d, %d, %d)\n", knobFound, knobTracked, knobFocus);
            failures++;
        }
        IdleControls(knobWindow);
        DeactivateControl(knob);
        SInt32 afterDeactivation = knobActivated;
        ActivateControl(knob);
        if (knobTold[kControlMsgIdle] != 1 || knobTold[kControlMsgActivate] != 2 || afterDeactivation != 0 || knobActivated != 1) {
            printf("IdleControls, ActivateControl: a definition was told %d and %d times\n", knobTold[kControlMsgIdle], knobTold[kControlMsgActivate]);
            failures++;
        }
        // Data, regions, the best size and the other records.
        SInt32 stored = 4321, readStored = 0;
        Size storedSize = 0, askedSize = 0;
        if (SetControlData(knob, 3, 'stor', sizeof stored, &stored) != noError || knobStored != 4321
            || GetControlDataSize(knob, 3, 'stor', &askedSize) != noError || askedSize != sizeof stored
            || GetControlData(knob, 3, 'stor', sizeof readStored, &readStored, &storedSize) != noError || readStored != 4321
            || storedSize != sizeof stored || SetControlData(knob, 0, 'none', sizeof stored, &stored) != -30581) {
            printf("SetControlData: a definition's data did not round-trip\n");
            failures++;
        }
        RgnHandle knobRegion = NewRgn();
        Rect partBounds = { 0, 0, 0, 0 }, bestBounds = { 0, 0, 0, 0 };
        SInt16 bestBaseline = 0;
        OSStatus regionStatus = GetControlRegion(knob, 12, knobRegion);
        GetRegionBounds(knobRegion, &partBounds);
        GetBestControlRect(knob, &bestBounds, &bestBaseline);
        if (regionStatus != noError || partBounds.top != 5 || partBounds.right != 15 || bestBounds.top != 10 || bestBounds.left != 10
            || bestBounds.bottom != 41 || bestBounds.right != 42 || bestBaseline != -4) {
            printf("GetControlRegion, GetBestControlRect: a definition's answer is wrong\n");
            failures++;
        }
        Boolean cursorSet = false, menuShown = false, likesDrag = true, receivedLikes = false;
        ClickActivationResult activation = 0;
        OSStatus unlikedStatus = HandleControlDragTracking(knob, kDragTrackingEnterControl, NULL, &likesDrag);
        SetControlDragTrackingEnabled(knob, true);
        HandleControlDragTracking(knob, kDragTrackingEnterControl, NULL, &receivedLikes);
        if (HandleControlSetCursor(knob, inKnob, 0, &cursorSet) != noError || !cursorSet
            || HandleControlContextualMenuClick(knob, inKnob, &menuShown) != noError || !menuShown
            || GetControlClickActivation(knob, inKnob, 0, &activation) != noError || activation != kActivateAndHandleClick
            || unlikedStatus != noError || likesDrag || !receivedLikes || HandleControlDragReceive(knob, NULL) != 55
            || HandleControlSetCursor(NULL, inKnob, 0, &cursorSet) != -30584 || cursorSet) {
            printf("HandleControlSetCursor and the like: a definition's answer is wrong\n");
            failures++;
        }
        int messagesBefore = knobTold[60];
        SInt32 sent = SendControlMessage(knob, testCntl, NULL);
        SendControlMessage(knob, 60, NULL);
        Handle knobHandle = NewHandle(4);
        SetControlDataHandle(knob, knobHandle);
        if (sent != 77 || knobTold[60] != messagesBefore + 1 || SendControlMessage(knobRoot, testCntl, NULL) != 0
            || GetControlDataHandle(knob) != knobHandle || GetControlDataHandle(knobRoot) != NULL) {
            printf("SendControlMessage, SetControlDataHandle: the control is wrong\n");
            failures++;
        }
        DisposeHandle(knobHandle);
        // Embedding, and the colors it sets up for what is inside.
        Rect insideBounds = { 15, 20, 35, 60 };
        inside = NewControl(knobWindow, &insideBounds, (ConstStr255Param)"\0", true, 0, 0, 1, pushButProc, 0);
        CGrafPtr savedPort = NULL;
        GetPort(&savedPort);
        SetPort(GetWindowPort(knobWindow));
        RGBColor behind = { 1, 1, 1 }, plain = { 1, 1, 1 }, byProc = { 1, 1, 1 };
        SetUpControlBackground(inside, 32, true);
        GetBackColor(&plain);
        OSErr embedStatus = EmbedControl(inside, knob);
        SetUpControlBackground(inside, 32, true);
        GetBackColor(&behind);
        ControlRef embedded = knobSub;
        SetControlColorProc(inside, NewControlColorUPP(KnobColor));
        SetUpControlBackground(inside, 32, true);
        GetBackColor(&byProc);
        OSErr textColorStatus = SetUpControlTextColor(inside, 32, true);
        if (embedStatus != noError || embedded != inside || plain.red != 0xFFFF || behind.red != 0 || behind.blue != 0xFFFF
            || byProc.red != 0xFFFF || byProc.blue != 0 || textColorStatus != noError || colorCalls != 2
            || knobTold[kControlMsgApplyTextColor] != 1 || SetControlColorProc(NULL, NULL) != -30599
            || SetUpControlBackground(NULL, 32, true) != -30599) {
            printf("SetUpControlBackground: the colors are wrong (%d, %x, %x, %x, %d)\n", embedStatus, plain.red, behind.blue,
                   byProc.red, colorCalls);
            failures++;
        }
        // A window's port converts to and from where the window is.
        Point converted = { 10, 20 };
        LocalToGlobal(&converted);
        MoveWindow(knobWindow, 150, 160, false);
        Point movedPoint = converted;
        GlobalToLocal(&movedPoint);
        MoveWindow(knobWindow, 100, 100, false);
        if (converted.v != 110 || converted.h != 120 || movedPoint.v != -50 || movedPoint.h != -30) {
            printf("LocalToGlobal: a window's point is (%d, %d), then (%d, %d)\n", converted.v, converted.h, movedPoint.v, movedPoint.h);
            failures++;
        }
        SetPort(savedPort);
        DisposeControl(inside);
        if (knobSub != NULL || knobTold[kControlMsgSubControlRemoved] != 1) {
            printf("DisposeControl: a container's definition was not told of its control\n");
            failures++;
        }
        DisposeControl(knob);
        if (knobTold[dispCntl] != 1 || IsValidControlHandle(knob)) {
            printf("DisposeControl: a definition was told %d times\n", knobTold[dispCntl]);
            failures++;
        }
        // Registered definitions, for NewControl and a 'CNTL' resource.
        OSStatus registered = RegisterControlDefinition(200, &spec, NewControlCNTLToCollectionUPP(KnobValues));
        ControlRef fromID = NewControl(knobWindow, &knobBounds, (ConstStr255Param)"\2Hi", false, 4, 1, 50, 200 * 16 + 2, (SRefCon)31);
        if (registered != noError || !fromID || knobStored != (200 * 16 + 2) * 10 + 2 || GetControlVariant(fromID) != 2
            || GetControlValue(fromID) != 8 || GetControlMaximum(fromID) != 50 || GetControlReference(fromID) != (SRefCon)31
            || IsControlVisible(fromID)) {
            printf("RegisterControlDefinition: NewControl's control is wrong (%d, %ld, %d)\n", (int)registered, (long)knobStored,
                   GetControlValue(fromID));
            failures++;
        }
        Handle knobResource = GetResource('CNTL', 128);
        if (knobResource && *knobResource) {
            unsigned char kept[18];
            memcpy(kept, *knobResource, sizeof kept);
            put16((unsigned char *)*knobResource + 16, 200 * 16 + 5);
            ControlRef fromFile = GetNewControl(128, knobWindow);
            if (!fromFile || GetControlVariant(fromFile) != 5 || GetControlReference(fromFile) != (SRefCon)9) {
                printf("GetNewControl: a registered definition's control is wrong\n");
                failures++;
            }
            memcpy(*knobResource, kept, sizeof kept);
        }
        RegisterControlDefinition(200, NULL, NULL);
        if (NewControl(knobWindow, &knobBounds, (ConstStr255Param)"\0", true, 0, 0, 1, 200 * 16, 0) != NULL) {
            printf("RegisterControlDefinition: a forgotten definition made a control\n");
            failures++;
        }
        // One that knows the classic messages only: its parts act while
        // held, and its indicator is dragged by its constraints.
        ControlRef classic = NULL;
        ControlDefSpec classicSpec = { kControlDefProcPtr, { .defProc = NewControlDefUPP(ClassicDefinition) } };
        CreateCustomControl(knobWindow, &sliderBounds, &classicSpec, NULL, &classic);
        UInt32 noFeatures = 1;
        Point inPart = { 60, 60 }, inIndicator = { 60, 12 };
        SetControlAction(classic, (ControlActionUPP)-1L);
        ControlPartCode classicPart = TrackControl(classic, inPart, (ControlActionUPP)-1L);
        if (GetControlFeatures(classic, &noFeatures) != -30580 || classicPart != 40 || classicTold[autoTrack] < 1) {
            printf("TrackControl: a classic definition's part is wrong (%d, %d)\n", classicPart, classicTold[autoTrack]);
            failures++;
        }
        HIPoint release = { 100 + 32, 100 + 65 };
        EventRef mouseUp = NULL;
        CreateEvent(NULL, kEventClassMouse, kEventMouseUp, 0, 0, &mouseUp);
        SetEventParameter(mouseUp, kEventParamMouseLocation, typeHIPoint, sizeof release, &release);
        PostEventToQueue(GetMainEventQueue(), mouseUp, kEventPriorityStandard);
        ControlPartCode dragged = TrackControl(classic, inIndicator, NULL);
        ReleaseEvent(mouseUp);
        if (dragged != kControlIndicatorPart || classicTold[dragCntl] != 1 || classicTold[thumbCntl] != 1 || classicMoved != 20) {
            printf("TrackControl: an indicator was dragged by %lx (part %d)\n", (unsigned long)classicMoved, dragged);
            failures++;
        }
        GetControlRegion(classic, kControlIndicatorPart, knobRegion);
        GetRegionBounds(knobRegion, &partBounds);
        if (partBounds.left != 10 || partBounds.right != 20 || partBounds.top != 50) {
            printf("GetControlRegion: a classic definition's indicator is wrong\n");
            failures++;
        }
        DisposeRgn(knobRegion);
        int knobsGone = knobTold[dispCntl];
        DisposeWindow(knobWindow);
        if (classicTold[dispCntl] != 1 || knobTold[dispCntl] != knobsGone + 2) {
            printf("DisposeWindow: definitions were told %d and %d times\n", classicTold[dispCntl], knobTold[dispCntl] - knobsGone);
            failures++;
        }
    }
    {
        // A window's content: its pattern, its paint procedure, scrolling.
        _Static_assert(sizeof(Pattern) == 8 && sizeof(PixPat) == 28 && _Alignof(PixPat) == 2, "pattern records");
        extern void GetCPixel(short h, short v, RGBColor *color);
        extern void SetCPixel(short h, short v, RGBColor *color);
        extern void MakeRGBPat(PixPatHandle pattern, RGBColor *color);
        Rect paintContent = { 100, 100, 200, 300 };
        WindowRef painted = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &paintContent, &painted);
        ShowWindow(painted);
        GrafPtr paintSaved = NULL;
        GetPort(&paintSaved);
        SetPort((GrafPtr)GetWindowPort(painted));
        RGBColor green = { 0, 0xFFFF, 0 }, red = { 0xFFFF, 0, 0 }, blue = { 0, 0, 0xFFFF };
        RGBColor inside = { 1, 1, 1 }, outside = { 1, 1, 1 }, foreground = { 1, 1, 1 };
        Rect clobberedBounds = { 110, 110, 130, 130 };
        RgnHandle clobbered = NewRgn(), exposed = NewRgn();
        RectRgn(clobbered, &clobberedBounds);
        SetWindowContentColor(painted, &green);
        PaintOne(painted, clobbered);
        GetCPixel(15, 15, &inside);
        GetCPixel(35, 35, &outside);
        GetForeColor(&foreground);
        if (inside.red != 0 || inside.green != 0xFFFF || inside.blue != 0 || (outside.red == 0 && outside.green == 0xFFFF)
            || foreground.green != 0) {
            printf("PaintOne: the content is not erased with its color (%x, %x, %x)\n", inside.red, inside.green, inside.blue);
            failures++;
        }
        PixPatHandle redPattern = NewPixPat(), readPattern = NewPixPat();
        MakeRGBPat(redPattern, &red);
        OSStatus patternStatus = SetWindowContentPattern(painted, redPattern);
        // The window keeps its own copy.
        MakeRGBPat(redPattern, &blue);
        PaintBehind(painted, clobbered);
        GetCPixel(15, 15, &inside);
        if (patternStatus != noError || inside.red != 0xFFFF || inside.green != 0 || inside.blue != 0
            || GetWindowContentPattern(painted, readPattern) != noError || GetWindowContentPattern(painted, NULL) != parameterError
            || SetWindowContentPattern(NULL, redPattern) == noError) {
            printf("SetWindowContentPattern: the content is not erased with it (%x, %x, %x)\n", inside.red, inside.green, inside.blue);
            failures++;
        }
        SetWindowContentPattern(painted, readPattern);
        SetWindowContentPattern(painted, NULL);
        // The program's procedure leaves the lower half to the system.
        SetCPixel(12, 12, &blue);
        SetCPixel(12, 25, &blue);
        contentLeft = (Rect){ 20, 10, 30, 30 };
        InstallWindowContentPaintProc(painted, NewWindowPaintUPP(PaintContent), kWindowPaintProcOptionsNone, &contentPaints);
        PaintOne(painted, clobbered);
        RGBColor upper = { 1, 1, 1 }, lower = { 1, 1, 1 };
        GetCPixel(12, 12, &upper);
        GetCPixel(12, 25, &lower);
        if (contentPaints != 1 || contentAsked.top != 10 || contentAsked.left != 10 || contentAsked.bottom != 30 || contentAsked.right != 30
            || upper.blue != 0xFFFF || upper.green != 0 || lower.green != 0xFFFF || lower.blue != 0) {
            printf("InstallWindowContentPaintProc: painted %d times, (%x, %x)\n", contentPaints, upper.blue, lower.green);
            failures++;
        }
        // A failure leaves everything to it.
        contentStatus = -50;
        PaintOne(painted, clobbered);
        GetCPixel(12, 12, &upper);
        InstallWindowContentPaintProc(painted, NULL, kWindowPaintProcOptionsNone, NULL);
        PaintOne(painted, clobbered);
        if (contentPaints != 2 || upper.green != 0xFFFF || upper.blue != 0) {
            printf("InstallWindowContentPaintProc: a failed procedure's content is not erased\n");
            failures++;
        }
        // Scrolling an L: what is outside it stays.
        Rect upright = { 40, 40, 60, 50 }, foot = { 50, 50, 60, 60 }, exposedBounds = { 0, 0, 0, 0 };
        RgnHandle ell = NewRgn(), footRegion = NewRgn();
        RectRgn(ell, &upright);
        RectRgn(footRegion, &foot);
        UnionRgn(ell, footRegion, ell);
        SetCPixel(42, 55, &blue);
        SetCPixel(52, 45, &red);
        RGBColor scrolled = { 1, 1, 1 }, kept = { 1, 1, 1 };
        ValidWindowRect(painted, &(Rect){ 0, 0, 100, 200 });
        OSStatus scrollStatus = ScrollWindowRegion(painted, ell, 10, 0, kScrollWindowNoOptions, exposed);
        GetCPixel(52, 55, &scrolled);
        GetCPixel(52, 45, &kept);
        GetRegionBounds(exposed, &exposedBounds);
        Boolean quietScroll = !IsWindowUpdatePending(painted);
        ScrollWindowRegion(painted, ell, 10, 0, kScrollWindowNoOptions, NULL);
        if (scrollStatus != noError || scrolled.blue != 0xFFFF || scrolled.red != 0 || kept.red != 0xFFFF || kept.blue != 0
            || exposedBounds.top != 40 || exposedBounds.left != 40 || exposedBounds.bottom != 60 || exposedBounds.right != 50
            || !quietScroll || !IsWindowUpdatePending(painted)
            || ScrollWindowRegion(painted, NULL, 1, 1, 0, NULL) != parameterError) {
            printf("ScrollWindowRegion: the pixels or the region are wrong (%x, %x, %d, %d, %d)\n", scrolled.blue, kept.red,
                   exposedBounds.left, exposedBounds.right, quietScroll);
            failures++;
        }
        DisposeRgn(ell);
        DisposeRgn(footRegion);
        DisposeRgn(exposed);
        DisposeRgn(clobbered);
        DisposePixPat(redPattern);
        DisposePixPat(readPattern);
        SetPort(paintSaved);
        ItemCount references = GetWindowRetainCount(painted);
        if (CloneWindow(painted) != noError || GetWindowRetainCount(painted) != references + 1 || CloneWindow(NULL) == noError) {
            printf("CloneWindow: the window has no new reference\n");
            failures++;
        }
        ReleaseWindow(painted);
        DisposeWindow(painted);

        // A definition registered for a procID that isn't a standard one.
        WindowDefSpec frameSpec;
        memset(&frameSpec, 0, sizeof frameSpec);
        frameSpec.defType = kWindowDefProcPtr;
        frameSpec.u.defProc = NewWindowDefUPP(RegisteredFrame);
        OSStatus frameStatus = RegisterWindowDefinition(300, &frameSpec);
        WindowRef framed = NewCWindow(NULL, &paintContent, (ConstStr255Param)"\1F", false, 300 * 16 + 5, (WindowRef)-1L, true, (SRefCon)9);
        Rect framedStructure = { 0, 0, 0, 0 };
        if (framed) GetWindowBounds(framed, kWindowStructureRgn, &framedStructure);
        if (frameStatus != noError || !framed || registeredVariation != 5 || framedStructure.top != 84 || framedStructure.left != 96
            || GetWRefCon(framed) != (SRefCon)9) {
            printf("RegisterWindowDefinition: the window is not the definition's (%d, %d)\n", (int)frameStatus, registeredVariation);
            failures++;
        }
        if (framed) DisposeWindow(framed);
        RegisterWindowDefinition(300, NULL);
        if (NewCWindow(NULL, &paintContent, (ConstStr255Param)"\0", false, 300 * 16, (WindowRef)-1L, false, 0) != NULL) {
            printf("RegisterWindowDefinition: a forgotten definition made a window\n");
            failures++;
        }

        // Low memory.
        LMSetKeyThresh(12);
        LMSetKeyRepThresh(3);
        LMSetKbdType(41);
        LMSetKbdLast(42);
        LMSetWordRedraw(1);
        if (LMGetKeyThresh() != 12 || LMGetKeyRepThresh() != 3 || LMGetKbdType() != 41 || LMGetKbdLast() != 42 || LMGetWordRedraw() != 1) {
            printf("LMSetKeyThresh and the like: the settings are not kept\n");
            failures++;
        }
    }
    {
        // Controls as views.
        CFStringRef viewWord = CFStringCreateWithCString(NULL, "View", kCFStringEncodingUTF8);
        CFStringRef oldWord = CFStringCreateWithCString(NULL, "Old", kCFStringEncodingUTF8);
        CFStringRef newWord = CFStringCreateWithCString(NULL, "Newer", kCFStringEncodingUTF8);
        Rect viewContent = { 100, 100, 300, 400 }, paneRect = { 10, 10, 150, 200 }, buttonRect = { 20, 20, 40, 100 };
        WindowRef viewed = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &viewContent, &viewed);
        ShowWindow(viewed);
        ControlRef rootView = NULL, paneView = NULL, views[3] = { NULL, NULL, NULL }, foundView = NULL;
        CreateRootControl(viewed, &rootView);
        CreateUserPaneControl(viewed, &paneRect, kControlSupportsEmbedding, &paneView);
        for (int each = 0; each < 3; each++) {
            CreatePushButtonControl(viewed, &buttonRect, viewWord, &views[each]);
            EmbedControl(views[each], paneView);
        }
        if (HIViewGetSuperview(views[0]) != paneView || HIViewGetSuperview(paneView) != rootView
            || HIViewGetSuperview(rootView) != HIViewGetRoot(viewed)
            || HIViewGetFirstSubview(paneView) != views[2] || HIViewGetLastSubview(paneView) != views[0]
            || HIViewGetNextView(views[2]) != views[1] || HIViewGetNextView(views[0]) != NULL || HIViewGetPreviousView(views[0]) != views[1]
            || HIViewCountSubviews(paneView) != 3 || HIViewGetIndexedSubview(paneView, 1, &foundView) != noError || foundView != views[0]
            || HIViewGetIndexedSubview(paneView, 4, &foundView) != parameterError || HIViewGetIndexedSubview(NULL, 1, &foundView) != -30599
            || HIViewGetWindow(views[0]) != viewed || !HIViewIsValid(paneView) || HIViewIsValid(NULL)) {
            printf("HIViewGetSuperview and the like: the hierarchy is wrong\n");
            failures++;
        }
        // The frame draws a window's grow box, so no view is a grow box view.
        HIViewRef growBox = views[0];
        if (HIViewFindByID(rootView, kHIViewWindowGrowBoxID, &growBox) != -30584 || growBox != NULL
            || HIGrowBoxViewIsTransparent(views[0]) || HIGrowBoxViewIsTransparent(NULL)
            || HIGrowBoxViewSetTransparent(views[0], true) != parameterError || HIGrowBoxViewSetTransparent(NULL, true) != -30599) {
            printf("HIGrowBoxViewIsTransparent and the like: a view that is no grow box is taken for one\n");
            failures++;
        }
        // No view gives a record of how it draws its text, and the one passed is left alone.
        HIThemeTextInfo textInfo;
        memset(&textInfo, 0x5A, sizeof textInfo);
        if (HIViewGetThemeTextInfo(views[0], kControlEntireControl, kHIThemeTextInfoVersionZero, &textInfo) != parameterError
            || HIViewGetThemeTextInfo(paneView, kControlEntireControl, kHIThemeTextInfoVersionOne, &textInfo) != parameterError
            || HIViewGetThemeTextInfo(NULL, kControlEntireControl, kHIThemeTextInfoVersionZero, &textInfo) != -30599
            || textInfo.version != 0x5A5A5A5A || textInfo.truncationMaxLines != 0x5A5A5A5A) {
            printf("HIViewGetThemeTextInfo: a view gave a text record\n");
            failures++;
        }
        HIViewID wantedID = { 'view', 7 }, readID = { 0, 0 };
        HIViewKind viewKindRead = { 0, 0 };
        UInt32 viewCommand = 0;
        OptionBits viewOptions = 0;
        if (HIViewSetID(views[1], wantedID) != noError || HIViewGetID(views[1], &readID) != noError || readID.signature != 'view' || readID.id != 7
            || HIViewFindByID(rootView, wantedID, &foundView) != noError || foundView != views[1]
            || HIViewFindByID(views[0], wantedID, &foundView) != -30584 || foundView != NULL
            || HIViewSetCommandID(views[1], 'cmnd') != noError || HIViewGetCommandID(views[1], &viewCommand) != noError || viewCommand != 'cmnd'
            || HIViewGetKind(views[1], &viewKindRead) != noError || viewKindRead.signature != 'appl' || viewKindRead.kind != 'push'
            || HIViewGetEventTarget(views[1]) != GetControlEventTarget(views[1])
            || HIViewChangeAttributes(views[1], kHIViewAttributeIsFieldEditor, 0) != noError || HIViewChangeAttributes(views[1], 0x80, 0) != parameterError
            || HIViewGetAttributes(views[1], &viewOptions) != noError || viewOptions != kHIViewAttributeIsFieldEditor) {
            printf("HIViewFindByID and the like: a view is not known by what it was given\n");
            failures++;
        }
        Boolean latentlyEnabled = false, latentlyActive = false;
        HIViewSetVisible(paneView, false);
        Boolean hiddenViews = !HIViewIsVisible(views[0]) && HIViewIsLatentlyVisible(views[0]) && !HIViewIsLatentlyVisible(paneView);
        HIViewSetVisible(paneView, true);
        HIViewSetEnabled(paneView, false);
        HIViewSetActivated(paneView, false);
        Boolean stoppedViews = !HIViewIsEnabled(views[0], &latentlyEnabled) && !HIViewIsActive(views[0], &latentlyActive);
        HIViewSetEnabled(paneView, true);
        HIViewSetActivated(paneView, true);
        if (!hiddenViews || !HIViewIsVisible(views[0]) || !stoppedViews || !latentlyEnabled || !latentlyActive
            || !HIViewIsEnabled(views[0], &latentlyEnabled) || latentlyEnabled || !HIViewIsActive(views[0], NULL) || HIViewIsActive(NULL, NULL)
            || HIViewSetHilite(views[0], kControlButtonPart) != noError || GetControlHilite(views[0]) != kControlButtonPart
            || HIViewSetHilite(views[0], 254) != noError || HIViewIsEnabled(views[0], NULL)
            || HIViewSetHilite(views[0], 0) != noError || GetControlHilite(views[0]) != kControlButtonPart || HIViewSetHilite(NULL, 0) != -30599) {
            printf("HIViewSetVisible and the like: a view's state is wrong\n");
            failures++;
        }
        HIViewSetMaximum(views[0], 100000);
        HIViewSetMinimum(views[0], 5);
        HIViewSetValue(views[0], 70000);
        HIViewSetViewSize(views[0], 9);
        if (HIViewGetValue(views[0]) != 70000 || HIViewGetMinimum(views[0]) != 5 || HIViewGetMaximum(views[0]) != 100000
            || HIViewGetViewSize(views[0]) != 9 || HIViewSetValue(NULL, 1) != -30599 || HIViewGetValue(NULL) != 0) {
            printf("HIViewSetValue and the like: a view's values are wrong\n");
            failures++;
        }
        ControlRef field = NULL;
        CreateEditUnicodeTextControl(viewed, &(Rect){ 160, 10, 180, 150 }, oldWord, false, NULL, &field);
        CFStringRef titleText = HIViewCopyText(views[0]), fieldText = NULL;
        HIViewPartCode focusedPart = 0;
        OSStatus textStatus = HIViewSetText(field, newWord);
        fieldText = HIViewCopyText(field);
        SetKeyboardFocus(viewed, field, kControlEditTextPart);
        if (textStatus != noError || !titleText || CFStringGetLength(titleText) != 4 || !fieldText || CFStringGetLength(fieldText) != 5
            || HIViewSetText(field, NULL) != parameterError || HIViewSetText(NULL, newWord) != -30599 || HIViewCopyText(NULL) != NULL
            || HIViewSetText(views[0], newWord) != noError
            || HIViewGetFocusPart(field, &focusedPart) != noError || focusedPart != kControlEditTextPart
            || !HIViewSubtreeContainsFocus(rootView) || HIViewSubtreeContainsFocus(paneView)) {
            printf("HIViewSetText and the focus: a view's text or focus is wrong\n");
            failures++;
        }
        if (titleText) CFRelease(titleText);
        if (fieldText) CFRelease(fieldText);
        DisposeWindow(viewed);
        CFRelease(viewWord);
        CFRelease(oldWord);
        CFRelease(newWord);
    }
    {
        // Views' frames and order, in a compositing window and in another.
        Rect placedContent = { 100, 100, 400, 500 }, placedButton = { 20, 10, 60, 60 }, readPlace = { 0, 0, 0, 0 };
        CFStringRef placedWord = CFStringCreateWithCString(NULL, "Place", kCFStringEncodingUTF8);
        WindowRef composited = NULL, uncomposited = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &placedContent, &composited);
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &placedContent, &uncomposited);
        ControlRef top = HIViewGetRoot(composited), inside = NULL, rootControl = NULL, a = NULL, b = NULL, hitView = NULL;
        HIRect frame = { { 0, 0 }, { 0, 0 } }, bounds = { { 0, 0 }, { 0, 0 } };
        HIViewFindByID(top, kHIViewWindowContentID, &inside);
        GetRootControl(composited, &rootControl);
        // The content is in the root view where it is in the window's frame.
        Rect placedStructure = { 0, 0, 0, 0 };
        GetWindowBounds(composited, kWindowStructureRgn, &placedStructure);
        if (!top || !inside || inside == top || inside != rootControl || HIViewGetSuperview(inside) != top || HIViewGetSuperview(top) != NULL
            || CreateRootControl(composited, NULL) != -30587 || !HIViewIsCompositingEnabled(inside) || HIViewGetRoot(NULL) != NULL
            || HIViewGetFrame(inside, &frame) != noError || frame.origin.x != placedContent.left - placedStructure.left
            || frame.origin.y != placedContent.top - placedStructure.top || frame.origin.y <= 0
            || frame.size.width != 400 || frame.size.height != 300) {
            printf("HIViewGetRoot: a compositing window's own views are wrong\n");
            failures++;
        }
        float titleHeight = frame.origin.y;
        CreateUserPaneControl(composited, &placedButton, kControlSupportsEmbedding, &a);
        CreatePushButtonControl(composited, &placedButton, placedWord, &b);
        HIRect wanted = { { 5.5, 5 }, { 20.25, 10 } };
        HIPoint point = { 1, 2 };
        if (HIViewAddSubview(a, b) != noError || HIViewSetFrame(b, &wanted) != noError || HIViewGetFrame(b, &frame) != noError
            || frame.origin.x != 5.5 || frame.size.width != 20.25 || HIViewGetBounds(b, &bounds) != noError || bounds.origin.x != 0
            || bounds.size.width != 20.25 || GetControlBounds(b, &readPlace) == NULL || readPlace.left != 5 || readPlace.right != 26
            || HIViewMoveBy(a, 3, 3) != noError || HIViewGetFrame(b, &frame) != noError || frame.origin.x != 5.5
            || HIViewConvertPoint(&point, b, inside) != noError || point.x != 19.5 || point.y != 30
            || HIViewConvertPoint(&point, inside, NULL) != noError || point.y != 30 + titleHeight
            || HIViewConvertPoint(&point, NULL, NULL) != parameterError || HIViewSetFrame(NULL, &wanted) != -30599
            || HIViewGetFrame(a, NULL) != parameterError) {
            printf("HIViewSetFrame and the like: a compositing window's view is in the wrong place\n");
            failures++;
        }
        RgnHandle converted = NewRgn();
        Rect convertedBox = { 0, 0, 0, 0 };
        RectRgn(converted, &(Rect){ 0, 0, 5, 5 });
        OSStatus originStatus = HIViewSetBoundsOrigin(a, 2, 3), regionStatus = HIViewConvertRegion(converted, a, inside);
        GetRegionBounds(converted, &convertedBox);
        HIRect convertedRect = { { 0, 0 }, { 4, 4 } };
        HIViewConvertRect(&convertedRect, a, inside);
        if (originStatus != noError || regionStatus != noError || convertedBox.left != 11 || convertedBox.top != 20 || convertedBox.bottom != 25
            || convertedRect.origin.x != 11 || convertedRect.size.width != 4
            || HIViewPlaceInSuperviewAt(a, 0, 0) != noError || GetControlBounds(a, &readPlace) == NULL || readPlace.left != 0 || readPlace.bottom != 40) {
            printf("HIViewSetBoundsOrigin and the like: a view's own coordinates are wrong\n");
            failures++;
        }
        DisposeRgn(converted);
        // Order, hits, and leaving the window.
        HIViewPartCode hitPart = 77;
        HIPoint onButton = { 10, 8 };
        HIViewSetBoundsOrigin(a, 0, 0);
        HIViewAddSubview(inside, b);
        HIViewSetFrame(b, &(HIRect){ { 0, 0 }, { 30, 30 } });
        Boolean inFront = HIViewGetFirstSubview(inside) == b && HIViewGetSubviewHit(inside, &onButton, true, &hitView) == noError && hitView == b;
        if (!inFront || HIViewSetZOrder(b, kHIViewZOrderBelow, a) != noError || HIViewGetFirstSubview(inside) != a
            || HIViewSetZOrder(b, kHIViewZOrderAbove, NULL) != noError || HIViewGetFirstSubview(inside) != b
            || HIViewSetZOrder(b, kHIViewZOrderAbove, b) != parameterError || HIViewSetZOrder(NULL, kHIViewZOrderAbove, NULL) != -30599
            || HIViewGetPartHit(b, &onButton, &hitPart) != noError || hitPart != kControlButtonPart
            || HIViewAddSubview(b, b) != -30594 || HIViewAddSubview(NULL, b) != -30599
            || HIViewRemoveFromSuperview(b) != noError || HIViewGetSuperview(b) != NULL || HIViewGetWindow(b) != NULL || HIViewIsVisible(b)
            || HIViewRemoveFromSuperview(b) != noError || HIViewRemoveFromSuperview(top) != noError || HIViewGetRoot(composited) != top) {
            printf("HIViewSetZOrder and the like: the hierarchy is wrong\n");
            failures++;
        }
        // Without compositing, everything is in the content.
        ControlRef plainContent = NULL, plainRoot = NULL;
        HIPoint fromContent = { 10, 20 };
        CreateRootControl(uncomposited, &plainRoot);
        HIViewFindByID(HIViewGetRoot(uncomposited), kHIViewWindowContentID, &plainContent);
        if (!plainContent || !plainRoot || HIViewGetRoot(uncomposited) == plainRoot || plainContent == plainRoot || HIViewIsCompositingEnabled(plainRoot)
            || HIViewAddSubview(plainContent, b) != errNeedsCompositedWindow || HIViewAddSubview(plainRoot, a) != noError
            || HIViewAddSubview(a, b) != noError || HIViewGetWindow(b) != uncomposited
            || HIViewSetFrame(a, &(HIRect){ { 10, 20 }, { 50, 40 } }) != noError || HIViewSetFrame(b, &(HIRect){ { 5, 5 }, { 20, 10 } }) != noError
            || HIViewMoveBy(a, 3, 3) != noError || HIViewGetBounds(b, &bounds) != noError || bounds.origin.x != 8 || bounds.origin.y != 8
            || HIViewConvertPoint(&fromContent, b, a) != noError || fromContent.x != 10
            || HIViewConvertPoint(&fromContent, b, NULL) != noError || fromContent.y != 20 + titleHeight) {
            printf("HIViewAddSubview: a window without compositing places views wrongly\n");
            failures++;
        }
        DisposeWindow(composited);
        DisposeWindow(uncomposited);
        CFRelease(placedWord);
    }
    {
        // Views' layout, features and drawing.
        Rect laidContent = { 100, 100, 300, 400 }, laidPane = { 0, 0, 100, 200 }, laidButton = { 10, 20, 40, 80 };
        CFStringRef laidWord = CFStringCreateWithCString(NULL, "Laid", kCFStringEncodingUTF8);
        WindowRef laidOut = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &laidContent, &laidOut);
        ShowWindow(laidOut);
        ControlRef pane = NULL, push = NULL, beside = NULL;
        CreateUserPaneControl(laidOut, &laidPane, kControlSupportsEmbedding, &pane);
        CreatePushButtonControl(laidOut, &laidButton, laidWord, &push);
        CreatePushButtonControl(laidOut, &laidButton, laidWord, &beside);
        HIViewAddSubview(pane, push);
        HIViewAddSubview(pane, beside);
        HIViewSetFrame(beside, &(HIRect){ { 120, 50 }, { 40, 20 } });
        HILayoutInfo layout, readLayout;
        memset(&layout, 0, sizeof layout);
        memset(&readLayout, 0, sizeof readLayout);
        layout.binding.left.kind = kHILayoutBindMin;
        layout.binding.right.kind = kHILayoutBindMax;
        HIRect laidFrame = { { 0, 0 }, { 0, 0 } };
        OSStatus setLayout = HIViewSetLayoutInfo(push, &layout);
        layout.binding.left.kind = kHILayoutBindMin;
        layout.binding.right.kind = kHILayoutBindMax;
        HIViewSetLayoutInfo(pane, &layout);
        SizeWindow(laidOut, 350, 200, true);
        HIViewGetFrame(push, &laidFrame);
        if (setLayout != noError || laidFrame.origin.x != 20 || laidFrame.size.width != 110 || HIViewApplyLayout(push) != noError
            || HIViewSetLayoutInfo(NULL, &layout) != parameterError || HIViewSetLayoutInfo(push, NULL) != parameterError) {
            printf("HIViewSetLayoutInfo: a resized window's views are %g wide at %g\n", laidFrame.size.width, laidFrame.origin.x);
            failures++;
        }
        memset(&layout, 0, sizeof layout);
        layout.binding.top.toView = beside;
        layout.binding.top.kind = kHILayoutBindBottom;
        layout.binding.top.offset = 5;
        layout.scale.x.ratio = 0.5;
        layout.position.y.toView = beside;
        layout.position.y.offset = -4;
        HIViewSetLayoutInfo(push, &layout);
        HIViewMoveBy(beside, 10, 5);
        HIViewGetFrame(push, &laidFrame);
        OSStatus getLayout = HIViewGetLayoutInfo(push, &readLayout);
        HIViewSuspendLayout(pane);
        Boolean heldBack = !HIViewIsLayoutActive(push) && HIViewIsLayoutLatentlyActive(push) && !HIViewIsLayoutLatentlyActive(pane);
        HIViewResumeLayout(pane);
        if (laidFrame.origin.y != 15 || getLayout != noError || readLayout.binding.top.toView != beside
            || readLayout.binding.top.kind != kHILayoutBindBottom || readLayout.binding.top.offset != 5 || readLayout.binding.left.toView != NULL
            || readLayout.scale.x.ratio != 0.5 || readLayout.position.y.toView != beside || readLayout.position.y.offset != -4
            || !heldBack || !HIViewIsLayoutActive(push) || HIViewIsLayoutLatentlyActive(push) || HIViewSuspendLayout(NULL) != -30599) {
            printf("HIViewGetLayoutInfo and the like: a view's layout is wrong\n");
            failures++;
        }
        HIViewFeatures features = 0, changed = 0;
        OSStatus getFeatures = HIViewGetFeatures(push, &features);
        OSStatus changeFeatures = HIViewChangeFeatures(push, kHIViewFeatureIsOpaque, 0), badFeatures = HIViewChangeFeatures(push, 0xFFFFFFFF, 0);
        HIViewGetFeatures(push, &changed);
        OSStatus offStatus = HIViewSetDrawingEnabled(pane, false);
        Boolean notDrawn = !HIViewIsDrawingEnabled(pane) && !HIViewIsDrawingEnabled(push);
        HIViewSetDrawingEnabled(pane, true);
        if (getFeatures != noError || features != kHIViewFeatureInvertsUpDownValueMeaning || changeFeatures != noError
            || badFeatures != parameterError || changed != (features | kHIViewFeatureIsOpaque) || HIViewGetFeatures(NULL, &features) != -30599
            || offStatus != noError || !notDrawn || !HIViewIsDrawingEnabled(push) || HIViewIsDrawingEnabled(NULL)) {
            printf("HIViewGetFeatures and the like: a view's features or drawing are wrong\n");
            failures++;
        }
        DisposeWindow(laidOut);
        CFRelease(laidWord);
    }
    {
        // The focus among views.
        Rect focusContent = { 100, 100, 300, 400 }, fieldBox = { 10, 20, 30, 120 };
        CFStringRef fieldWord = CFStringCreateWithCString(NULL, "Field", kCFStringEncodingUTF8);
        WindowRef focusViews = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &focusContent, &focusViews);
        ShowWindow(focusViews);
        ControlRef group = NULL, fields[3] = { NULL, NULL, NULL }, focusedView = (ControlRef)-1;
        HIViewPartCode focusPart = 77;
        CreateUserPaneControl(focusViews, &focusContent, kControlSupportsEmbedding, &group);
        for (int each = 0; each < 3; each++) CreateEditUnicodeTextControl(focusViews, &fieldBox, fieldWord, false, NULL, &fields[each]);
        HIViewAddSubview(group, fields[0]);
        HIViewAddSubview(group, fields[1]);
        ControlRef topView = HIViewGetRoot(focusViews), firstFocused = NULL, secondFocused = NULL, thirdFocused = NULL, wrapped = NULL, back = NULL;
        OSStatus noFocus = HIViewGetFocus(focusViews, &focusedView, &focusPart);
        Boolean startsEmpty = noFocus == noError && focusedView == NULL && focusPart == 0;
        OSStatus advanced = HIViewAdvanceFocus(topView, 0);
        HIViewGetFocus(focusViews, &firstFocused, NULL);
        HIViewAdvanceFocus(topView, 0);
        HIViewGetFocus(focusViews, &secondFocused, NULL);
        HIViewAdvanceFocus(topView, 0);
        HIViewGetFocus(focusViews, &thirdFocused, NULL);
        HIViewAdvanceFocus(topView, 0);
        HIViewGetFocus(focusViews, &wrapped, NULL);
        HIViewAdvanceFocus(topView, shiftKey);
        HIViewGetFocus(focusViews, &back, NULL);
        if (!startsEmpty || advanced != noError || firstFocused != fields[0] || secondFocused != fields[1] || thirdFocused != fields[2]
            || wrapped != fields[0] || back != fields[2]) {
            printf("HIViewAdvanceFocus: the focus goes the wrong way\n");
            failures++;
        }
        SetUserFocusWindow(focusViews);
        OSStatus unwrapped = HIViewAdvanceFocusWithOptions(topView, 0, kHIViewFocusWithoutWrapping);
        OSStatus bothKinds = HIViewAdvanceFocusWithOptions(topView, 0, kHIViewFocusOnAnyControl | kHIViewFocusTraditionally);
        HIViewGetFocus(focusViews, &focusedView, NULL);
        OSStatus setStatus = HIViewSetFocus(fields[1], kControlEditTextPart, 0), refused = HIViewSetFocus(group, kControlEditTextPart, 0);
        ControlRef kept = NULL;
        HIViewGetFocus(focusViews, &kept, &focusPart);
        if (unwrapped != -30585 || bothKinds != parameterError || focusedView != NULL || setStatus != noError || refused != -30585
            || kept != fields[1] || focusPart != kControlEditTextPart || !HIViewShowsFocus(fields[1], 0)
            || !HIViewShowsFocus(fields[1], kControlEditTextPart) || HIViewShowsFocus(fields[1], 3) || HIViewShowsFocus(fields[0], 0)
            || HIViewSetFocus(NULL, 1, 0) != -30599 || HIViewSetFocus(fields[1], 1, kHIViewFocusWithoutWrapping) != parameterError
            || HIViewGetFocus(NULL, &kept, NULL) == noError || HIViewAdvanceFocus(NULL, 0) != -30599) {
            printf("HIViewSetFocus: a view has the focus wrongly\n");
            failures++;
        }
        ControlRef chosenFocus = NULL;
        OSStatus chosen = HIViewSetNextFocus(fields[1], fields[0]), elsewhere = HIViewSetNextFocus(fields[1], fields[2]);
        HIViewAdvanceFocus(topView, 0);
        HIViewGetFocus(focusViews, &chosenFocus, NULL);
        if (chosen != noError || elsewhere != parameterError || chosenFocus != fields[0] || HIViewSetNextFocus(fields[1], NULL) != noError
            || HIViewSetFirstSubViewFocus(group, fields[1]) != noError || HIViewSetFirstSubViewFocus(group, fields[2]) != parameterError
            || HIViewSetFocus(fields[0], 0, 0) != noError || HIViewSubtreeContainsFocus(topView)) {
            printf("HIViewSetNextFocus: the focus isn't where it was sent\n");
            failures++;
        }
        DisposeWindow(focusViews);
        CFRelease(fieldWord);
    }
    {
        // Views to draw again, laid out as in the recording from 10.5.8.
        Rect displayContent = { 100, 100, 400, 500 }, noBox = { 0, 0, 0, 0 };
        HIRect displayFrames[4] = { { { 10, 20 }, { 200, 150 } }, { { 30, 40 }, { 50, 60 } }, { { 100, 100 }, { 180, 80 } }, { { -5, -5 }, { 20, 20 } } };
        ControlUserPaneDrawUPP viewDraw = ViewDraw;
        WindowRef displayed = NULL;
        ControlRef shown[4] = { NULL, NULL, NULL, NULL }, displayView = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &displayContent, &displayed);
        for (int each = 0; each < 4; each++) {
            ControlID shownID = { 'view', "abdh"[each] };
            CreateUserPaneControl(displayed, &noBox, kControlSupportsEmbedding, &shown[each]);
            SetControlID(shown[each], &shownID);
            SetControlData(shown[each], 0, kControlUserPaneDrawProcTag, sizeof viewDraw, &viewDraw);
        }
        HIViewAddSubview(shown[0], shown[1]);
        HIViewAddSubview(shown[0], shown[3]);
        for (int each = 0; each < 4; each++) HIViewSetFrame(shown[each], &displayFrames[each]);
        ShowWindow(displayed);
        displayView = HIViewGetRoot(displayed);
        EventRecord noUpdate;
        memset(viewsDrawn, 0, sizeof viewsDrawn);
        EventRef waitedFor = NULL;
        EventTypeSpec neverSent = { 'none', 1 };
        ReceiveNextEvent(1, &neverSent, 0, false, &waitedFor);
        if (strcmp(viewsDrawn, "abhd") || IsWindowUpdatePending(displayed)
            || (GetNextEvent(updateMask, &noUpdate) && (WindowRef)noUpdate.message == displayed)) {
            printf("ReceiveNextEvent: a new compositing window's views drawn: %s\n", viewsDrawn);
            failures++;
        }
        memset(viewsDrawn, 0, sizeof viewsDrawn);
        OSStatus marking = HIViewSetNeedsDisplay(shown[0], true);
        Boolean markedRight = HIViewGetNeedsDisplay(shown[0]) && !HIViewGetNeedsDisplay(shown[1]) && !HIViewGetNeedsDisplay(shown[2])
            && viewsDrawn[0] == 0;
        OSStatus rendering = HIViewRender(shown[0]);
        if (marking != noError || rendering != noError || !markedRight || HIViewGetNeedsDisplay(shown[0]) || strcmp(viewsDrawn, "abhd")
            || HIViewSetNeedsDisplay(NULL, true) != -30599 || HIViewRender(NULL) != -30599 || HIViewGetNeedsDisplay(NULL)) {
            printf("HIViewRender: views drawn: %s\n", viewsDrawn);
            failures++;
        }
        memset(viewsDrawn, 0, sizeof viewsDrawn);
        HIRect nearCorner = { { 0, 0 }, { 10, 10 } };
        RgnHandle fewPixels = NewRgn();
        Rect fewBox = { 0, 0, 5, 5 };
        RectRgn(fewPixels, &fewBox);
        HIViewSetNeedsDisplayInRect(shown[0], &nearCorner, true);
        Boolean cornerMarked = HIViewGetNeedsDisplay(shown[0]);
        HIViewSetNeedsDisplayInRect(shown[0], &nearCorner, false);
        Boolean cornerLeft = HIViewGetNeedsDisplay(shown[0]);
        OSStatus regionMarked = HIViewSetNeedsDisplayInRegion(shown[1], fewPixels, true);
        ReceiveNextEvent(1, &neverSent, 0, false, &waitedFor);
        if (!cornerMarked || cornerLeft || regionMarked != noError || strcmp(viewsDrawn, "ab")
            || HIViewSetNeedsDisplayInRect(shown[0], NULL, true) != parameterError
            || HIViewSetNeedsDisplayInRegion(shown[0], NULL, true) != parameterError) {
            printf("HIViewSetNeedsDisplayInRegion: views drawn: %s\n", viewsDrawn);
            failures++;
        }
        memset(viewsDrawn, 0, sizeof viewsDrawn);
        OSStatus scrolledView = HIViewScrollRect(shown[2], NULL, 0, 10);
        Boolean uncoveredMarked = HIViewGetNeedsDisplay(shown[2]);
        HIViewRender(displayView);
        // The strip at the top of d is over a.
        if (scrolledView != noError || !uncoveredMarked || strcmp(viewsDrawn, "ad") || HIViewScrollRect(NULL, NULL, 0, 1) != -30599
            || HIViewRegionChanged(shown[1], -3) != noError || HIViewReshapeStructure(shown[1]) != noError
            || !HIViewGetNeedsDisplay(shown[1])) {
            printf("HIViewScrollRect: views drawn: %s\n", viewsDrawn);
            failures++;
        }
        DisposeRgn(fewPixels);
        DisposeWindow(displayed);
    }
    {
        // The mouse and views, laid out as in the recording from 10.5.8.
        Rect mouseContent = { 100, 100, 400, 500 }, emptyBox = { 0, 0, 0, 0 };
        HIRect mouseFrames[2] = { { { 10, 20 }, { 200, 150 } }, { { 30, 40 }, { 50, 60 } } };
        ControlUserPaneHitTestUPP viewHit = ViewHit;
        const EventTypeSpec viewKinds[] = { { kEventClassControl, kEventControlHit }, { kEventClassControl, kEventControlClick },
            { kEventClassControl, kEventControlInterceptSubviewClick }, { kEventClassControl, kEventControlTrackingAreaEntered },
            { kEventClassControl, kEventControlTrackingAreaExited } };
        WindowRef mouseWindow = NULL, plainWindow = NULL;
        ControlRef under[2] = { NULL, NULL }, plainView = NULL, forMouse = NULL, fromA = NULL, kept = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &mouseContent, &mouseWindow);
        for (int each = 0; each < 2; each++) {
            CreateUserPaneControl(mouseWindow, &emptyBox, kControlSupportsEmbedding, &under[each]);
            SetControlData(under[each], 0, kControlUserPaneHitTestProcTag, sizeof viewHit, &viewHit);
            InstallEventHandler(GetControlEventTarget(under[each]), NoteView, 5, viewKinds, (void *)(intptr_t)"ab"[each], NULL);
        }
        HIViewAddSubview(under[0], under[1]);
        for (int each = 0; each < 2; each++) HIViewSetFrame(under[each], &mouseFrames[each]);
        ShowWindow(mouseWindow);
        SelectWindow(mouseWindow);
        if (!IsWindowActive(mouseWindow)) ActivateWindow(mouseWindow, true);
        EventRef overB = NULL, away = NULL;
        HIPoint placeB = { 145, 165 }, placeAway = { 450, 380 };
        CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, 0, &overB);
        SetEventParameter(overB, kEventParamMouseLocation, typeHIPoint, sizeof placeB, &placeB);
        CreateEvent(NULL, kEventClassMouse, kEventMouseMoved, 0, 0, &away);
        SetEventParameter(away, kEventParamMouseLocation, typeHIPoint, sizeof placeAway, &placeAway);
        OSStatus foundView = HIViewGetViewForMouseEvent(HIViewGetRoot(mouseWindow), overB, &forMouse);
        HIViewGetViewForMouseEvent(under[0], overB, &fromA);
        interceptsClicks = true;
        HIViewGetViewForMouseEvent(under[0], overB, &kept);
        interceptsClicks = false;
        if (foundView != noError || forMouse != under[1] || fromA != under[1] || kept != under[0]
            || HIViewGetViewForMouseEvent(NULL, overB, &kept) != -30599
            || HIViewGetViewForMouseEvent(under[0], NULL, &kept) != parameterError) {
            printf("HIViewGetViewForMouseEvent: not the view under the mouse\n");
            failures++;
        }
        viewEvents[0] = 0;
        HIViewPartCode simulated = 77, plainPart = 77;
        OSStatus simulating = HIViewSimulateClick(under[1], 7, 0, &simulated);
        if (simulating != noError || simulated != 7 || strcmp(viewEvents, "1b ") || HIViewSimulateClick(NULL, 7, 0, NULL) != -30599) {
            printf("HIViewSimulateClick: %d, part %d, sent %s\n", (int)simulating, simulated, viewEvents);
            failures++;
        }
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &mouseContent, &plainWindow);
        CreateUserPaneControl(plainWindow, &emptyBox, 0, &plainView);
        if (HIViewSimulateClick(plainView, 7, 0, &plainPart) != noError || plainPart != 0) {
            printf("HIViewSimulateClick: a window without compositing took a click\n");
            failures++;
        }
        DisposeWindow(plainWindow);
        viewEvents[0] = 0;
        // A pane with no tracking procedure has nothing to hit; no click event is sent.
        if (HIViewClick(under[1], overB) != noError || strchr(viewEvents, '3') || HIViewClick(NULL, overB) != -30599
            || HIViewClick(under[1], NULL) != parameterError) {
            printf("HIViewClick: sent %s\n", viewEvents);
            failures++;
        }
        HIViewTrackingAreaRef areaOfB = NULL;
        HIViewTrackingAreaID areaID = 0;
        OSStatus tracked = HIViewNewTrackingArea(under[1], NULL, 42, &areaOfB);
        viewEvents[0] = 0;
        SendEventToEventTarget(overB, GetEventDispatcherTarget());
        SendEventToEventTarget(overB, GetEventDispatcherTarget());
        SendEventToEventTarget(away, GetEventDispatcherTarget());
        Boolean toldRight = !strcmp(viewEvents, "23b 24b ") && viewArea == areaOfB && viewMouse.x == 5 && viewMouse.y == 5;
        if (tracked != noError || areaOfB == NULL || !toldRight || HIViewGetTrackingAreaID(areaOfB, &areaID) != noError || areaID != 42
            || HIViewChangeTrackingArea(areaOfB, NULL) != noError || HIViewDisposeTrackingArea(areaOfB) != noError
            || HIViewDisposeTrackingArea(areaOfB) != parameterError || HIViewDisposeTrackingArea(NULL) != parameterError
            || HIViewNewTrackingArea(NULL, NULL, 1, &areaOfB) != -30599) {
            printf("HIViewNewTrackingArea: the view was told %s at %g %g\n", viewEvents, (double)viewMouse.x, (double)viewMouse.y);
            failures++;
        }
        // The same with shapes: a corner of b.
        HIRect cornerOfB = { { 0, 0 }, { 10, 10 } }, shapeBounds = { { -1, -1 }, { -1, -1 } }, windowFrame = cornerOfB, positions = cornerOfB;
        HIShapeRef cornerShape = HIShapeCreateWithRect(&cornerOfB), copiedShape = NULL;
        EventRef insideB = NULL;
        HIPoint placeInside = { 160, 180 };
        CreateEvent(NULL, kEventClassMouse, kEventMouseMoved, 0, 0, &insideB);
        SetEventParameter(insideB, kEventParamMouseLocation, typeHIPoint, sizeof placeInside, &placeInside);
        viewEvents[0] = 0;
        tracked = HIViewNewTrackingArea(under[1], cornerShape, 43, &areaOfB);
        SendEventToEventTarget(overB, GetEventDispatcherTarget());
        SendEventToEventTarget(insideB, GetEventDispatcherTarget());
        HIViewChangeTrackingArea(areaOfB, NULL);
        SendEventToEventTarget(insideB, GetEventDispatcherTarget());
        HIViewDisposeTrackingArea(areaOfB);
        if (tracked != noError || strcmp(viewEvents, "23b 24b 23b ")) {
            printf("HIViewNewTrackingArea: %d, for a corner of it the view was told %s\n", (int)tracked, viewEvents);
            failures++;
        }
        OSStatus wholeShape = HIViewCopyShape(under[1], kControlStructureMetaPart, &copiedShape);
        if (copiedShape) HIShapeGetBounds(copiedShape, &shapeBounds);
        if (wholeShape != noError || shapeBounds.origin.x != 0 || shapeBounds.origin.y != 0 || shapeBounds.size.width != 50 || shapeBounds.size.height != 60
            || HIViewCopyShape(NULL, kControlStructureMetaPart, &copiedShape) != -30599) {
            printf("HIViewCopyShape: %d, %g %g %g %g\n", (int)wholeShape, (double)shapeBounds.origin.x, (double)shapeBounds.origin.y,
                   (double)shapeBounds.size.width, (double)shapeBounds.size.height);
            failures++;
        }
        if (copiedShape) CFRelease(copiedShape);
        copiedShape = cornerShape;
        OSStatus noPart = HIViewCopyShape(under[1], 0, &copiedShape);
        if (noPart != -30588 || copiedShape != NULL || HIViewCopyShape(under[1], -5, &copiedShape) != -30588
            || HIViewCopyShape(under[1], kControlOpaqueMetaPart, &copiedShape) != noError || copiedShape == NULL || !HIShapeIsEmpty(copiedShape)) {
            printf("HIViewCopyShape: %d for a part there isn't\n", (int)noPart);
            failures++;
        }
        if (copiedShape) CFRelease(copiedShape);
        HIViewRender(HIViewGetRoot(mouseWindow));
        Boolean cleanB = !HIViewGetNeedsDisplay(under[1]);
        OSStatus marked = HIViewSetNeedsDisplayInShape(under[1], cornerShape, true);
        Boolean dirtyB = HIViewGetNeedsDisplay(under[1]);
        HIViewRender(HIViewGetRoot(mouseWindow));
        HIRect overCorner = { { 30, 40 }, { 5, 5 } };
        HIShapeRef inA = HIShapeCreateWithRect(&overCorner);
        HIViewSetSubviewsNeedDisplayInShape(under[0], inA, true);
        if (!cleanB || marked != noError || !dirtyB || !HIViewGetNeedsDisplay(under[1])
            || HIViewSetNeedsDisplayInShape(under[1], NULL, true) != parameterError
            || HIViewSetNeedsDisplayInShape(NULL, cornerShape, true) != -30599) {
            printf("HIViewSetNeedsDisplayInShape: %d, %d %d\n", (int)marked, cleanB, dirtyB);
            failures++;
        }
        CFRelease(inA);
        // The mouse goes into the corner, then there is nothing more to wait for.
        const EventTypeSpec shapeKinds[] = { { kEventClassMouse, kEventMouseDown }, { kEventClassMouse, kEventMouseUp }, { kEventClassMouse, kEventMouseMoved },
                                             { kEventClassMouse, kEventMouseDragged }, { kEventClassKeyboard, kEventRawKeyModifiersChanged } };
        FlushEventsMatchingListFromQueue(GetMainEventQueue(), 5, shapeKinds);
        EventRef goesIn = NULL;
        CreateEvent(NULL, kEventClassMouse, kEventMouseMoved, 0, 0, &goesIn);
        SetEventParameter(goesIn, kEventParamMouseLocation, typeHIPoint, sizeof placeB, &placeB);
        PostEventToQueue(GetMainEventQueue(), insideB, kEventPriorityStandard);
        PostEventToQueue(GetMainEventQueue(), goesIn, kEventPriorityStandard);
        Boolean wasInCorner = false;
        MouseTrackingResult wentIn = 0, nothingMore = 0;
        OSStatus followed = HIViewTrackMouseShape(under[1], cornerShape, &wasInCorner, 0, 1, 0, NULL, NULL, NULL, &wentIn);
        HIViewTrackMouseShape(under[1], cornerShape, &wasInCorner, 0, 0, 0, NULL, NULL, NULL, &nothingMore);
        if (followed != noError || wentIn != kMouseTrackingMouseEntered || !wasInCorner || nothingMore != kMouseTrackingTimedOut
            || HIViewTrackMouseShape(under[1], NULL, &wasInCorner, 0, 0, 0, NULL, NULL, NULL, &nothingMore) != parameterError
            || HIViewTrackMouseShape(NULL, cornerShape, &wasInCorner, 0, 0, 0, NULL, NULL, NULL, &nothingMore) != -30599) {
            printf("HIViewTrackMouseShape: %d, %d, then %d\n", (int)followed, wentIn, nothingMore);
            failures++;
        }
        ReleaseEvent(goesIn);
        ReleaseEvent(insideB);
        CFRelease(cornerShape);
        // Windows' shapes, from the screen's corner and the window's own.
        Rect mouseStructure;
        GetWindowBounds(mouseWindow, kWindowStructureRgn, &mouseStructure);
        copiedShape = NULL;
        OSStatus windowShape = HIWindowCopyShape(mouseWindow, kWindowContentRgn, kHICoordSpace72DPIGlobal, &copiedShape);
        if (copiedShape) { HIShapeGetBounds(copiedShape, &shapeBounds); CFRelease(copiedShape); }
        copiedShape = NULL;
        HIWindowCopyShape(mouseWindow, kWindowContentRgn, kHICoordSpaceWindow, &copiedShape);
        if (copiedShape) { HIShapeGetBounds(copiedShape, &windowFrame); CFRelease(copiedShape); }
        if (windowShape != noError || shapeBounds.origin.x != 100 || shapeBounds.origin.y != 100 || shapeBounds.size.width != 400 || shapeBounds.size.height != 300
            || windowFrame.origin.y != 100 - mouseStructure.top || windowFrame.size.height != 300
            || HIWindowCopyShape(mouseWindow, 99, kHICoordSpaceWindow, &copiedShape) != -30593 || copiedShape != NULL
            || HIWindowCopyShape(mouseWindow, kWindowContentRgn, 4, &copiedShape) != parameterError) {
            printf("HIWindowCopyShape: %d, %g %g %g %g\n", (int)windowShape, (double)shapeBounds.origin.x, (double)shapeBounds.origin.y,
                   (double)shapeBounds.size.width, (double)shapeBounds.size.height);
            failures++;
        }
        HIWindowGetAvailablePositioningBounds(0, kHICoordSpace72DPIGlobal, &positions);
        copiedShape = NULL;
        HIWindowCopyAvailablePositioningShape(0, kHICoordSpace72DPIGlobal, &copiedShape);
        if (copiedShape) { HIShapeGetBounds(copiedShape, &shapeBounds); CFRelease(copiedShape); }
        HIThemeButtonDrawInfo buttonLook;
        memset(&buttonLook, 0, sizeof buttonLook);
        buttonLook.kind = kThemePushButton;
        HIRect buttonBox = { { 10, 10 }, { 80, 20 } };
        HIShapeRef buttonShape = NULL;
        OSStatus themed = HIThemeGetButtonShape(&buttonBox, &buttonLook, &buttonShape);
        if (copiedShape == NULL || memcmp(&positions, &shapeBounds, sizeof positions) || themed != noError || buttonShape == NULL || HIShapeIsEmpty(buttonShape)) {
            printf("HIWindowCopyAvailablePositioningShape, HIThemeGetButtonShape: %d\n", (int)themed);
            failures++;
        }
        if (buttonShape) CFRelease(buttonShape);
        ReleaseEvent(overB);
        ReleaseEvent(away);
        DisposeWindow(mouseWindow);
    }
    {
        // What views show: sizes, text layout and images, as 10.5.8 answered.
        Rect shownContent = { 100, 100, 400, 500 }, shownBox = { 40, 10, 60, 110 };
        WindowRef shownWindow = NULL;
        ControlRef shownPane = NULL, shownPush = NULL, shownText = NULL, shownWell = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &shownContent, &shownWindow);
        CreateUserPaneControl(shownWindow, &shownBox, 0, &shownPane);
        CreatePushButtonControl(shownWindow, &shownBox, CFSTR("Push"), &shownPush);
        CreateStaticTextControl(shownWindow, &shownBox, CFSTR("Text"), NULL, &shownText);
        HIViewContentInfo shownImage, copiedImage;
        memset(&shownImage, 0, sizeof shownImage);
        memset(&copiedImage, 0, sizeof copiedImage);
        CreateImageWellControl(shownWindow, &shownBox, (const ControlButtonContentInfo *)&shownImage, &shownWell);
        HISize smallestView = { -7, -7 }, largestView = { -7, -7 };
        HIRect bestView = { { -7, -7 }, { -7, -7 } };
        CGFloat viewLine = -7;
        OSStatus unsized = HIViewGetSizeConstraints(shownPane, &smallestView, &largestView), sized = HIViewGetOptimalBounds(shownPane, &bestView, &viewLine);
        if (unsized != eventNotHandledErr || smallestView.width != -7 || largestView.height != -7 || sized != noError || bestView.origin.x != 10
            || bestView.origin.y != 40 || bestView.size.width != 0 || bestView.size.height != 0 || viewLine != 0) {
            printf("HIViewGetOptimalBounds: a pane that doesn't say: %d, %d, %g %g %g %g\n", (int)unsized, (int)sized, (double)bestView.origin.x,
                   (double)bestView.origin.y, (double)bestView.size.width, (double)bestView.size.height);
            failures++;
        }
        const EventTypeSpec sizeKinds[] = { { kEventClassControl, kEventControlGetSizeConstraints }, { kEventClassControl, kEventControlGetOptimalBounds } };
        InstallEventHandler(GetControlEventTarget(shownPane), AnswerSizes, 2, sizeKinds, NULL, NULL);
        unsized = HIViewGetSizeConstraints(shownPane, &smallestView, &largestView);
        sized = HIViewGetOptimalBounds(shownPane, &bestView, &viewLine);
        if (unsized != noError || smallestView.width != 11 || largestView.height != 302 || sized != noError || bestView.origin.x != 3
            || bestView.size.width != 55 || viewLine != -6 || HIViewGetSizeConstraints(shownPane, NULL, NULL) != noError
            || HIViewGetOptimalBounds(shownPane, NULL, NULL) != noError || HIViewGetOptimalBounds(NULL, NULL, NULL) != -30599) {
            printf("HIViewGetSizeConstraints, HIViewGetOptimalBounds: not what the view said\n");
            failures++;
        }
        if (HIViewSetTextHorizontalFlush(shownText, 0, kHIThemeTextHorizontalFlushRight) != noError
            || HIViewSetTextHorizontalFlush(shownPush, 0, 99) != noError || HIViewSetTextVerticalFlush(shownPush, 0, 1) != noError
            || HIViewSetTextTruncation(shownPush, 0, 2) != noError || HIViewSetTextFont(shownText, 0, NULL) != noError
            || HIViewSetTextHorizontalFlush(shownPane, 0, 1) != -30581 || HIViewSetTextVerticalFlush(shownPane, 0, 1) != -30581
            || HIViewSetTextTruncation(shownPane, 0, 2) != -30581 || HIViewSetTextFont(shownPane, 0, NULL) != -30581
            || HIViewSetTextHorizontalFlush(NULL, 0, 1) != -30599) {
            printf("HIViewSetTextHorizontalFlush and the calls like it: the results are wrong\n");
            failures++;
        }
        ControlFontStyleRec flushStyle;
        Size flushSize = 0;
        memset(&flushStyle, 0, sizeof flushStyle);
        GetControlData(shownText, 0, kControlFontStyleTag, sizeof flushStyle, &flushStyle, &flushSize);
        if (flushStyle.just != teFlushRight || !(flushStyle.flags & kControlUseJustMask)) {
            printf("HIViewSetTextHorizontalFlush: the font style has %d\n", flushStyle.just);
            failures++;
        }
        // Any object does for the name; a menu's references can be counted.
        MenuRef countedMenu = NULL;
        CreateNewMenu(931, 0, &countedMenu);
        CFStringRef imageName = (CFStringRef)countedMenu;
        CFIndex owners = (CFIndex)GetMenuRetainCount(countedMenu);
        shownImage.contentType = kHIViewContentImageResource;
        shownImage.u.imageResource = imageName;
        OSStatus shown = HIViewSetImageContent(shownWell, 0, &shownImage);
        CFIndex shownOwners = (CFIndex)GetMenuRetainCount(countedMenu);
        OSStatus copied = HIViewCopyImageContentWithSize(shownWell, 0, sizeof copiedImage, &copiedImage);
        CFIndex copiedOwners = (CFIndex)GetMenuRetainCount(countedMenu);
        bool sameImage = copiedImage.contentType == kHIViewContentImageResource && copiedImage.u.imageResource == imageName;
        HIViewReleaseImageContent(&copiedImage);
        HIViewRetainImageContent(&shownImage);
        CFIndex againOwners = (CFIndex)GetMenuRetainCount(countedMenu);
        HIViewReleaseImageContent(&shownImage);
        OSStatus cleared = HIViewSetImageContent(shownWell, 0, NULL);
        if (shown != noError || copied != noError || !sameImage || shownOwners != owners + 1 || copiedOwners != owners + 2 || againOwners != owners + 2
            || cleared != noError || (CFIndex)GetMenuRetainCount(countedMenu) != owners || copiedImage.contentType != kHIViewContentNone) {
            printf("HIViewSetImageContent: %d, %d, %d, owners %ld, %ld, %ld, %ld\n", (int)shown, (int)copied, (int)cleared, (long)owners,
                   (long)shownOwners, (long)copiedOwners, (long)againOwners);
            failures++;
        }
        if (HIViewSetImageContent(shownPush, 0, NULL) != noError || HIViewSetImageContent(shownText, 0, NULL) != -30581
            || HIViewSetImageContent(NULL, 0, NULL) != -30599 || HIViewCopyImageContentWithSize(shownWell, 0, 1, &copiedImage) != parameterError) {
            printf("HIViewSetImageContent: the results are wrong\n");
            failures++;
        }
        ReleaseMenu(countedMenu);
        DisposeWindow(shownWindow);
    }
    {
        // A segmented view: made in no window and hidden, then put in one.
        Rect segmentContent = { 100, 100, 400, 500 };
        WindowRef segmentWindow = NULL;
        HIViewRef segmented = NULL, unplaced = NULL, segmentRoot = NULL;
        HIRect segmentFrame = { { 20, 30 }, { 200, 20 } }, gotFrame;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &segmentContent, &segmentWindow);
        ShowWindow(segmentWindow);
        OSStatus segmentMade = HISegmentedViewCreate(&segmentFrame, &segmented), unplacedMade = HISegmentedViewCreate(NULL, &unplaced);
        ControlKind segmentKind = { 0, 0 };
        GetControlKind(segmented, &segmentKind);
        HIViewGetFrame(segmented, &gotFrame);
        if (segmentMade != noError || unplacedMade != noError || HISegmentedViewCreate(NULL, NULL) != parameterError
            || segmentKind.kind != kHISegmentedViewKind || HIViewIsVisible(segmented) || gotFrame.origin.x != 20 || gotFrame.size.width != 200
            || HISegmentedViewGetSegmentCount(segmented) != 0) {
            printf("HISegmentedViewCreate: %d, %d\n", (int)segmentMade, (int)unplacedMade);
            failures++;
        }
        HISegmentedViewSetSegmentCount(unplaced, 2);
        CFRelease(unplaced);
        Boolean automatic = 0;
        OSStatus counted = HISegmentedViewSetSegmentCount(segmented, 3);
        CFStringRef segmentLabel = (CFStringRef)1;
        if (counted != noError || HISegmentedViewGetSegmentCount(segmented) != 3 || HISegmentedViewGetSegmentBehavior(segmented, 3) != kHISegmentBehaviorMomentary
            || HISegmentedViewGetSegmentAttributes(segmented, 1) != 0 || HISegmentedViewGetSegmentValue(segmented, 1) != 0
            || !HISegmentedViewIsSegmentEnabled(segmented, 1) || HISegmentedViewGetSegmentCommand(segmented, 1) != 0
            || HISegmentedViewGetSegmentImageContentType(segmented, 1) != kHIViewContentNone
            || HISegmentedViewGetSegmentContentWidth(segmented, 1, &automatic) != 0 || !automatic
            || HISegmentedViewCopySegmentLabel(segmented, 1, &segmentLabel) != noError || segmentLabel != NULL) {
            printf("HISegmentedViewSetSegmentCount: new segments aren't plain\n");
            failures++;
        }
        if (HISegmentedViewSetSegmentBehavior(segmented, 4, kHISegmentBehaviorRadio) != parameterError
            || HISegmentedViewSetSegmentBehavior(segmented, 1, 9) != parameterError || HISegmentedViewSetSegmentValue(segmented, 0, 1) != parameterError
            || HISegmentedViewSetSegmentCount(segmentRoot, 1) != -30599 || HISegmentedViewCopySegmentLabel(segmented, 1, NULL) != parameterError
            || HISegmentedViewSetSegmentLabel(segmented, 4, CFSTR("No")) != parameterError) {
            printf("HISegmentedView: the results for what isn't there are wrong\n");
            failures++;
        }
        HISegmentedViewSetSegmentLabel(segmented, 1, CFSTR("Icons"));
        HISegmentedViewCopySegmentLabel(segmented, 1, &segmentLabel);
        CGFloat labelWidth = HISegmentedViewGetSegmentContentWidth(segmented, 1, &automatic);
        if (segmentLabel == NULL || CFStringCompare(segmentLabel, CFSTR("Icons"), 0) != 0 || labelWidth <= 0 || !automatic) {
            printf("HISegmentedViewSetSegmentLabel: the label or its width, %g, is wrong\n", (double)labelWidth);
            failures++;
        }
        if (segmentLabel) CFRelease(segmentLabel);
        for (UInt32 number = 1; number <= 3; number++) {
            HISegmentedViewSetSegmentContentWidth(segmented, number, false, 24);
            HISegmentedViewSetSegmentBehavior(segmented, number, kHISegmentBehaviorRadio);
        }
        HIRect bestSegments;
        CGFloat segmentLine = 0;
        HIViewGetOptimalBounds(segmented, &bestSegments, &segmentLine);
        if (HISegmentedViewGetSegmentContentWidth(segmented, 1, &automatic) != 24 || automatic || bestSegments.size.width < 72
            || bestSegments.size.height <= 0 || segmentLine >= 0) {
            printf("HISegmentedViewSetSegmentContentWidth: the best size is %g by %g\n", (double)bestSegments.size.width, (double)bestSegments.size.height);
            failures++;
        }
        HISegmentedViewSetSegmentValue(segmented, 2, 1);
        SInt32 chosen = GetControl32BitValue(segmented);
        SetControl32BitValue(segmented, 3);
        if (chosen != 2 || HISegmentedViewGetSegmentValue(segmented, 2) != 0 || HISegmentedViewGetSegmentValue(segmented, 3) != 1) {
            printf("HISegmentedViewSetSegmentValue: the view's value was %ld\n", (long)chosen);
            failures++;
        }
        // A click: the segment under it goes on and its command is sent.
        GetRootControl(segmentWindow, &segmentRoot);
        HIViewAddSubview(segmentRoot, segmented);
        HIViewSetVisible(segmented, true);
        HISegmentedViewSetSegmentCommand(segmented, 1, 'seg1');
        const EventTypeSpec segmentKinds[] = { { kEventClassCommand, kEventCommandProcess } };
        int segmentCommands = 0;
        InstallEventHandler(GetWindowEventTarget(segmentWindow), NoteStandard, 1, segmentKinds, &segmentCommands, NULL);
        Point inSegment = { 35, 25 };
        standardCommand = 0;
        ControlPartCode segmentPart = TrackControl(segmented, inSegment, NULL);
        if (segmentPart != 1 || HISegmentedViewGetSegmentValue(segmented, 1) != 1 || GetControl32BitValue(segmented) != 1 || standardCommand != 'seg1'
            || standardCommandSource != segmented) {
            printf("TrackControl: a segment's click answered %d and sent %08lx\n", segmentPart, (unsigned long)standardCommand);
            failures++;
        }
        HISegmentedViewChangeSegmentAttributes(segmented, 1, kHISegmentSendCmdToUserFocus, 0);
        SetUserFocusWindow(segmentWindow);
        standardCommand = 0;
        TrackControl(segmented, inSegment, NULL);
        Boolean sentToFocus = standardCommand == 'seg1' && HISegmentedViewGetSegmentAttributes(segmented, 1) == kHISegmentSendCmdToUserFocus;
        SetUserFocusWindow((WindowRef)kUserFocusAuto);
        HISegmentedViewSetSegmentEnabled(segmented, 1, false);
        if (!sentToFocus || HISegmentedViewIsSegmentEnabled(segmented, 1) || TrackControl(segmented, inSegment, NULL) != 0) {
            printf("HISegmentedView: the command to the user focus or a disabled segment is wrong\n");
            failures++;
        }
        // Any object does for the image; a menu's references can be counted.
        MenuRef segmentMenu = NULL;
        CreateNewMenu(932, 0, &segmentMenu);
        ItemCount segmentOwners = GetMenuRetainCount(segmentMenu);
        HIViewImageContentInfo segmentImage, copiedSegment;
        memset(&segmentImage, 0, sizeof segmentImage);
        segmentImage.contentType = kHIViewContentCGImageRef;
        segmentImage.u.imageRef = (CGImageRef)segmentMenu;
        copiedSegment = segmentImage;
        copiedSegment.u.imageRef = NULL;
        OSStatus imaged = HISegmentedViewSetSegmentImage(segmented, 3, &segmentImage);
        HISegmentedViewSetSegmentImage(segmented, 3, &segmentImage);
        ItemCount imagedOwners = GetMenuRetainCount(segmentMenu);
        OSStatus imageCopied = HISegmentedViewCopySegmentImage(segmented, 3, &copiedSegment);
        ItemCount copiedSegmentOwners = GetMenuRetainCount(segmentMenu);
        ReleaseMenu(segmentMenu);
        HIViewImageContentType imageType = HISegmentedViewGetSegmentImageContentType(segmented, 3);
        segmentImage.contentType = kHIViewContentIconRef;
        OSStatus otherType = HISegmentedViewCopySegmentImage(segmented, 3, &segmentImage);
        segmentImage.contentType = kHIViewContentIconSuiteRef;
        OSStatus badType = HISegmentedViewSetSegmentImage(segmented, 3, &segmentImage);
        HISegmentedViewSetSegmentCount(segmented, 2);
        if (imaged != noError || imagedOwners != segmentOwners + 1 || imageCopied != noError || copiedSegment.u.imageRef != (CGImageRef)segmentMenu
            || copiedSegmentOwners != segmentOwners + 2 || imageType != kHIViewContentCGImageRef || otherType != -30581 || badType != parameterError
            || GetMenuRetainCount(segmentMenu) != segmentOwners) {
            printf("HISegmentedViewSetSegmentImage: %d, %d, %d, %d, owners %lu, %lu, %lu, %lu\n", (int)imaged, (int)imageCopied, (int)otherType, (int)badType,
                   (unsigned long)segmentOwners, (unsigned long)imagedOwners, (unsigned long)copiedSegmentOwners, (unsigned long)GetMenuRetainCount(segmentMenu));
            failures++;
        }
        ReleaseMenu(segmentMenu);
        DisposeWindow(segmentWindow);
    }
    {
        // A combo box: made in no window and hidden, then put in one.
        Rect comboContent = { 80, 80, 320, 380 };
        WindowRef comboWindow = NULL;
        HIViewRef combo = NULL, noList = NULL, comboRoot = NULL;
        HIRect comboFrame = { { 10, 20 }, { 140, 20 } };
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &comboContent, &comboWindow);
        ShowWindow(comboWindow);
        const void *colors[] = { CFSTR("Red"), CFSTR("Green") };
        CFArrayRef colorList = CFArrayCreate(NULL, colors, 2, &kCFTypeArrayCallBacks);
        OSStatus comboMade = HIComboBoxCreate(&comboFrame, CFSTR("Blue"), NULL, colorList, kHIComboBoxStandardAttributes, &combo),
                 noListMade = HIComboBoxCreate(&comboFrame, NULL, NULL, NULL, 0, &noList);
        CFRelease(colorList);
        ControlKind comboKind = { 0, 0 };
        OptionBits comboAttributes = 0;
        GetControlKind(combo, &comboKind);
        HIComboBoxGetAttributes(combo, &comboAttributes);
        if (comboMade != noError || noListMade != noError || comboKind.kind != kControlKindHIComboBox || HIViewIsVisible(combo)
            || comboAttributes != kHIComboBoxStandardAttributes || HIComboBoxGetItemCount(combo) != 2 || HIComboBoxGetItemCount(noList) != 0
            || HIComboBoxCreate(NULL, NULL, NULL, NULL, 0, &noList) != parameterError
            || HIComboBoxCreate(&comboFrame, NULL, NULL, NULL, 0, NULL) != parameterError) {
            printf("HIComboBoxCreate: %d, %d, %lu items\n", (int)comboMade, (int)noListMade, (unsigned long)HIComboBoxGetItemCount(combo));
            failures++;
        }
        CFIndex appendedAt = -1;
        CFStringRef comboItem = NULL;
        OSStatus appended = HIComboBoxAppendTextItem(combo, CFSTR("Violet"), &appendedAt), inserted = HIComboBoxInsertTextItemAtIndex(combo, 0, CFSTR("Amber")),
                 comboCopied = HIComboBoxCopyTextItemAtIndex(combo, 3, &comboItem);
        if (appended != noError || appendedAt != 2 || inserted != noError || comboCopied != noError || comboItem == NULL
            || CFStringCompare(comboItem, CFSTR("Violet"), 0) != 0 || HIComboBoxRemoveItemAtIndex(combo, 0) != noError
            || HIComboBoxGetItemCount(combo) != 3 || HIComboBoxRemoveItemAtIndex(combo, 3) != parameterError
            || HIComboBoxCopyTextItemAtIndex(combo, -1, &comboItem) != parameterError || HIComboBoxAppendTextItem(NULL, CFSTR("No"), NULL) != -30599
            || HIComboBoxAppendTextItem(combo, NULL, NULL) != parameterError) {
            printf("HIComboBoxAppendTextItem and the calls like it: %d at %ld, %d, %d\n", (int)appended, (long)appendedAt, (int)inserted, (int)comboCopied);
            failures++;
        }
        if (comboItem) CFRelease(comboItem);
        // The list and the text as data; a size of the list's own ends the automatic one.
        CFArrayRef gotList = NULL;
        Size gotListSize = 0;
        OSErr listRead = GetControlData(combo, kHIComboBoxEditTextPart, kHIComboBoxListTag, sizeof gotList, &gotList, &gotListSize);
        CFStringRef comboText = NULL;
        GetControlData(combo, kHIComboBoxEditTextPart, kControlEditTextCFStringTag, sizeof comboText, &comboText, NULL);
        UInt32 visibleItems = 2;
        OSErr visibleSet = SetControlData(combo, 0, kHIComboBoxNumVisibleItemsTag, sizeof visibleItems, &visibleItems);
        HIComboBoxGetAttributes(combo, &comboAttributes);
        if (listRead != 0 || gotList == NULL || CFArrayGetCount(gotList) != 3 || comboText == NULL
            || CFStringCompare(comboText, CFSTR("Blue"), 0) != 0 || visibleSet != 0
            || comboAttributes != (kHIComboBoxAutoCompletionAttribute | kHIComboBoxAutoDisclosureAttribute)) {
            printf("GetControlData: a combo box's list or text is wrong (%d, %d)\n", listRead, visibleSet);
            failures++;
        }
        if (comboText) CFRelease(comboText);
        OSErr listSet = SetControlData(noList, 0, kHIComboBoxListTag, sizeof gotList, &gotList);
        if (gotList) CFRelease(gotList);
        if (listSet != 0 || HIComboBoxGetItemCount(noList) != 3 || HIComboBoxChangeAttributes(noList, kHIComboBoxAutoSortAttribute, 0) != noError
            || HIComboBoxCopyTextItemAtIndex(noList, 0, &comboItem) != noError || CFStringCompare(comboItem, CFSTR("Green"), 0) != 0) {
            printf("SetControlData: a combo box did not take a list, or sort it (%d)\n", listSet);
            failures++;
        }
        CFRelease(noList);
        // A click on the button shows the list below, and a choice is the text.
        GetRootControl(comboWindow, &comboRoot);
        HIViewAddSubview(comboRoot, combo);
        HIViewSetVisible(combo, true);
        const EventTypeSpec chosenKind = { kEventClassHIComboBox, kEventComboBoxListItemSelected };
        InstallEventHandler(GetControlEventTarget(combo), NoteComboChoice, 1, &chosenKind, NULL, NULL);
        // Its bottom is at 120 on the screen; the second item is 16 pixels down.
        const UInt32 chooseKinds[] = { kEventMouseDragged, kEventMouseUp };
        const HIPoint choosePlace = { 110, 144 };
        for (int index = 0; index < 2; index++) {
            EventRef choosing = NULL;
            CreateEvent(NULL, kEventClassMouse, chooseKinds[index], 0, 0, &choosing);
            SetEventParameter(choosing, kEventParamMouseLocation, typeHIPoint, sizeof choosePlace, &choosePlace);
            PostEventToQueue(GetMainEventQueue(), choosing, kEventPriorityStandard);
            ReleaseEvent(choosing);
        }
        Point onDisclosure = { 30, 142 };
        ControlPartCode comboPart = TrackControl(combo, onDisclosure, NULL);
        char chosenText[16] = "";
        Size chosenSize = 0;
        GetControlData(combo, kHIComboBoxEditTextPart, kControlEditTextTextTag, sizeof chosenText - 1, chosenText, &chosenSize);
        if (comboPart != kHIComboBoxDisclosurePart || strcmp(chosenText, "Green") || comboChoice != 1 || comboChooser != combo || !comboListWasHidden
            || HIComboBoxIsListVisible(combo) || HIComboBoxSetListVisible(combo, false) != noError) {
            printf("TrackControl: a combo box's list gave '%s', part %d, item %ld\n", chosenText, comboPart, (long)comboChoice);
            failures++;
        }
        DisposeWindow(comboWindow);
    }
    {
        // A search field: its menu and icons, and what it tells its handlers.
        Rect searchContent = { 80, 80, 320, 380 };
        WindowRef searchWindow = NULL;
        HIViewRef search = NULL, plainSearch = NULL, searchRoot = NULL;
        HIRect searchFrame = { { 10, 20 }, { 160, 20 } };
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &searchContent, &searchWindow);
        ShowWindow(searchWindow);
        MenuRef searchMenu = NULL, gotMenu = NULL;
        CreateNewMenu(171, 0, &searchMenu);
        AppendMenuItemTextWithCFString(searchMenu, CFSTR("All"), 0, 'sall', NULL);
        AppendMenuItemTextWithCFString(searchMenu, CFSTR("Subject"), 0, 'ssub', NULL);
        CFIndex menuOwners = (CFIndex)GetMenuRetainCount(searchMenu);
        OSStatus searchMade = HISearchFieldCreate(&searchFrame, kHISearchFieldAttributesCancel, searchMenu, CFSTR("Mail"), &search),
                 plainMade = HISearchFieldCreate(NULL, 0, NULL, NULL, &plainSearch);
        CFIndex keptOwners = (CFIndex)GetMenuRetainCount(searchMenu);
        ControlKind searchKind = { 0, 0 };
        OptionBits searchAttributes = 0, plainAttributes = 9;
        GetControlKind(search, &searchKind);
        HISearchFieldGetAttributes(search, &searchAttributes);
        HISearchFieldGetAttributes(plainSearch, &plainAttributes);
        if (searchMade != noError || plainMade != noError || searchKind.kind != kControlKindHISearchField || HIViewIsVisible(search)
            || searchAttributes != (kHISearchFieldAttributesCancel | kHISearchFieldAttributesSearchIcon) || plainAttributes != 0
            || keptOwners != menuOwners + 1 || HISearchFieldGetSearchMenu(search, &gotMenu) != noError || gotMenu != searchMenu
            || HISearchFieldGetSearchMenu(plainSearch, &gotMenu) != noError || gotMenu != NULL
            || HISearchFieldCreate(&searchFrame, 0, NULL, NULL, NULL) != parameterError
            || HISearchFieldGetAttributes(NULL, &plainAttributes) != -30599) {
            printf("HISearchFieldCreate: %d, %d, attributes %u, menu held %ld then %ld times\n", (int)searchMade, (int)plainMade,
                   (unsigned)searchAttributes, (long)menuOwners, (long)keptOwners);
            failures++;
        }
        CFStringRef searchText = NULL, noSearchText = CFSTR("none");
        OSStatus describedCopy = HISearchFieldCopyDescriptiveText(search, &searchText);
        if (describedCopy != noError || searchText == NULL || CFStringCompare(searchText, CFSTR("Mail"), 0) != 0
            || HISearchFieldSetDescriptiveText(search, NULL) != noError
            || HISearchFieldCopyDescriptiveText(search, &noSearchText) != noError || noSearchText != NULL
            || HISearchFieldChangeAttributes(plainSearch, kHISearchFieldAttributesCancel, 0) != noError
            || HISearchFieldGetAttributes(plainSearch, &plainAttributes) != noError || plainAttributes != kHISearchFieldAttributesCancel) {
            printf("HISearchFieldCopyDescriptiveText: %d\n", (int)describedCopy);
            failures++;
        }
        if (searchText) CFRelease(searchText);
        // A field releases its menu when it is given another or goes.
        HISearchFieldSetSearchMenu(plainSearch, searchMenu);
        CFIndex sharedOwners = (CFIndex)GetMenuRetainCount(searchMenu);
        HISearchFieldSetSearchMenu(plainSearch, NULL);
        CFIndex givenUpOwners = (CFIndex)GetMenuRetainCount(searchMenu);
        HISearchFieldSetSearchMenu(plainSearch, searchMenu);
        CFRelease(plainSearch);
        CFIndex leftOwners = (CFIndex)GetMenuRetainCount(searchMenu);
        if (sharedOwners != menuOwners + 2 || givenUpOwners != menuOwners + 1 || leftOwners != menuOwners + 1) {
            printf("HISearchFieldSetSearchMenu: the menu is held %ld, %ld, %ld times\n", (long)sharedOwners, (long)givenUpOwners, (long)leftOwners);
            failures++;
        }
        GetRootControl(searchWindow, &searchRoot);
        HIViewAddSubview(searchRoot, search);
        HIViewSetVisible(search, true);
        const EventTypeSpec searchKinds[] = { { kEventClassSearchField, kEventSearchFieldCancelClicked },
                                              { kEventClassSearchField, kEventSearchFieldSearchClicked },
                                              { kEventClassTextField, kEventTextAccepted } };
        const EventTypeSpec searchCommandKind = { kEventClassCommand, kEventCommandProcess };
        EventHandlerRef searchCommandHandler = NULL;
        InstallEventHandler(GetControlEventTarget(search), NoteSearch, 3, searchKinds, NULL, NULL);
        InstallEventHandler(GetApplicationEventTarget(), NoteSearchCommand, 1, &searchCommandKind, NULL, &searchCommandHandler);
        // The menu opens at the field's bottom, 120 on the screen; its second
        // item is 16 pixels down. The cancel icon is at the field's right.
        const HIPoint searchPlaces[] = { { 110, 144 }, { 240, 110 } };
        const Point searchStarts[] = { { 30, 15 }, { 30, 160 } };
        ControlPartCode searchParts[2] = { 0, 0 };
        for (int click = 0; click < 2; click++) {
            const UInt32 clickKinds[] = { kEventMouseDragged, kEventMouseUp };
            for (int index = 0; index < 2; index++) {
                EventRef clicking = NULL;
                CreateEvent(NULL, kEventClassMouse, clickKinds[index], 0, 0, &clicking);
                SetEventParameter(clicking, kEventParamMouseLocation, typeHIPoint, sizeof searchPlaces[click], &searchPlaces[click]);
                PostEventToQueue(GetMainEventQueue(), clicking, kEventPriorityStandard);
                ReleaseEvent(clicking);
            }
            searchParts[click] = TrackControl(search, searchStarts[click], NULL);
        }
        if (searchParts[0] != kControlSearchFieldMenuPart || searchParts[1] != kControlSearchFieldCancelPart || searchesClicked != 1
            || searchesCancelled != 1 || searchTold != search || searchCommand != 'ssub') {
            printf("TrackControl: a search field's icons gave parts %d and %d, %d and %d events, command %08x\n", searchParts[0], searchParts[1],
                   searchesClicked, searchesCancelled, (unsigned)searchCommand);
            failures++;
        }
        // Return accepts the text, and so does losing the focus once it changed.
        SetKeyboardFocus(searchWindow, search, kControlEditTextPart);
        ControlPartCode searchTyped = HandleControlKey(search, 0, 't', 0), searchReturned = HandleControlKey(search, 0, '\r', 0);
        int acceptedByReturn = searchesAccepted;
        ClearKeyboardFocus(searchWindow);
        int acceptedUnchanged = searchesAccepted;
        SetKeyboardFocus(searchWindow, search, kControlEditTextPart);
        HandleControlKey(search, 0, 'e', 0);
        ClearKeyboardFocus(searchWindow);
        if (searchTyped != kControlEditTextPart || searchReturned != kControlEditTextPart || acceptedByReturn != 1 || acceptedUnchanged != 1
            || searchesAccepted != 2) {
            printf("HandleControlKey: a search field's text was accepted %d, %d, %d times (parts %d, %d)\n", acceptedByReturn, acceptedUnchanged,
                   searchesAccepted, searchTyped, searchReturned);
            failures++;
        }
        RemoveEventHandler(searchCommandHandler);
        DisposeWindow(searchWindow);
        if ((CFIndex)GetMenuRetainCount(searchMenu) != menuOwners) {
            printf("DisposeWindow: a search field kept its menu\n");
            failures++;
        }
        DisposeMenu(searchMenu);
    }
    {
        // A scroll view: it places the view in it, asks where it is and tells
        // it where to go.
        extern void GetCPixel(short h, short v, RGBColor *color);
        Rect scrollContent = { 80, 80, 320, 380 }, noScrollBox = { 0, 0, 0, 0 };
        WindowRef scrollWindow = NULL;
        HIViewRef scroll = NULL, scrollRoot = NULL, badScroll = NULL, scrollBar = NULL, imageView = NULL;
        ControlRef scrolled = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &scrollContent, &scrollWindow);
        ShowWindow(scrollWindow);
        OSStatus noBars = HIScrollViewCreate(kHIScrollViewOptionsAllowGrow, &badScroll),
                 scrollMade = HIScrollViewCreate(kHIScrollViewOptionsVertScroll | kHIScrollViewOptionsHorizScroll, &scroll);
        ControlKind scrollKind = { 0, 0 };
        GetControlKind(scroll, &scrollKind);
        if (noBars == noError || scrollMade != noError || scrollKind.kind != kControlKindHIScrollView || HIViewIsVisible(scroll)
            || HIScrollViewGetScrollBarAutoHide(scroll) || HIScrollViewCanNavigate(scroll, kHIScrollViewPageDown)
            || HIScrollViewNavigate(scroll, kHIScrollViewPageDown) != noError || HIScrollViewNavigate(NULL, 1) != -30599) {
            printf("HIScrollViewCreate: %d, %d\n", (int)noBars, (int)scrollMade);
            failures++;
        }
        GetRootControl(scrollWindow, &scrollRoot);
        CreateUserPaneControl(scrollWindow, &noScrollBox, 0, &scrolled);
        ControlUserPaneDrawUPP scrolledDraw = ScrolledDraw;
        SetControlData(scrolled, 0, kControlUserPaneDrawProcTag, sizeof scrolledDraw, &scrolledDraw);
        const EventTypeSpec scrollKinds[] = { { kEventClassScrollable, kEventScrollableGetInfo }, { kEventClassScrollable, kEventScrollableScrollTo } };
        InstallEventHandler(GetControlEventTarget(scrolled), ScrolledEvent, 2, scrollKinds, NULL, NULL);
        HIRect scrollFrame = { { 10, 20 }, { 200, 100 } }, scrolledFrame = { { 9, 9 }, { 9, 9 } };
        HIViewSetFrame(scroll, &scrollFrame);
        OSStatus scrolledAdded = HIViewAddSubview(scroll, scrolled);
        HIViewAddSubview(scrollRoot, scroll);
        HIViewSetVisible(scroll, true);
        HIViewGetFrame(scrolled, &scrolledFrame);
        HIPoint onVerticalBar = { 190, 50 };
        HIViewGetSubviewHit(scroll, &onVerticalBar, true, &scrollBar);
        if (scrolledAdded != noError || scrolledFrame.origin.x != 0 || scrolledFrame.origin.y != 0 || scrolledFrame.size.width != 185
            || scrolledFrame.size.height != 85 || scrollBar == NULL || scrollBar == scrolled || GetControl32BitMaximum(scrollBar) != 915) {
            printf("HIScrollView: the view in it is %g by %g, its bar goes to %ld\n", scrolledFrame.size.width, scrolledFrame.size.height,
                   scrollBar ? (long)GetControl32BitMaximum(scrollBar) : -1L);
            failures++;
        }
        // The pane paints far more than itself: only its own place changes.
        GrafPtr beforeScroll = NULL;
        RGBColor insidePane = { 1, 1, 1 }, outsidePane = { 0, 0, 0 };
        GetPort(&beforeScroll);
        SetPortWindowPort(scrollWindow);
        GetCPixel(50, 60, &insidePane);
        GetCPixel(250, 60, &outsidePane);
        SetPort(beforeScroll);
        if (insidePane.red != 0 || insidePane.green != 0 || outsidePane.red == 0) {
            printf("HIScrollView: a pane in it is %04x inside and %04x outside\n", insidePane.red, outsidePane.red);
            failures++;
        }
        // By a page, which leaves a line, then to the end, by an event and by the bar.
        Boolean couldGoUp = HIScrollViewCanNavigate(scroll, kHIScrollViewPageUp), couldGoDown = HIScrollViewCanNavigate(scroll, kHIScrollViewPageDown);
        HIScrollViewNavigate(scroll, kHIScrollViewPageDown);
        float afterPage = scrolledPlace.y;
        long barAfterPage = (long)GetControl32BitValue(scrollBar);
        HIScrollViewNavigate(scroll, kHIScrollViewScrollToBottom | kHIScrollViewScrollToRight);
        HIPoint afterEnd = scrolledPlace;
        scrolledPlace.x = 0;
        scrolledPlace.y = 100;
        EventRef scrollTold = NULL;
        CreateEvent(NULL, kEventClassScrollable, kEventScrollableInfoChanged, 0, 0, &scrollTold);
        SendEventToEventTarget(scrollTold, GetControlEventTarget(scroll));
        ReleaseEvent(scrollTold);
        long barAfterEvent = (long)GetControl32BitValue(scrollBar);
        EventRef scrollRelease = NULL;
        const HIPoint onArrow = { 282, 177 };
        CreateEvent(NULL, kEventClassMouse, kEventMouseUp, 0, 0, &scrollRelease);
        SetEventParameter(scrollRelease, kEventParamMouseLocation, typeHIPoint, sizeof onArrow, &onArrow);
        PostEventToQueue(GetMainEventQueue(), scrollRelease, kEventPriorityStandard);
        ReleaseEvent(scrollRelease);
        Point arrowStart = { 97, 202 };
        ControlPartCode arrowPart = TrackControl(scrollBar, arrowStart, NULL);
        int linesDown = (int)(scrolledPlace.y - 100) / 20;
        if (couldGoUp || !couldGoDown || afterPage != 65 || barAfterPage != 65 || afterEnd.x != 115 || afterEnd.y != 915 || barAfterEvent != 100
            || arrowPart != kControlDownButtonPart || linesDown < 1 || linesDown > 3 || GetControl32BitValue(scrollBar) != (SInt32)scrolledPlace.y) {
            printf("HIScrollViewNavigate: %g, bar %ld; end %g, %g; bar %ld; arrow part %d to %g\n", afterPage, barAfterPage, afterEnd.x, afterEnd.y,
                   barAfterEvent, arrowPart, scrolledPlace.y);
            failures++;
        }
        // Bars that hide give the view their room.
        scrolledSize.width = 100;
        scrolledSize.height = 50;
        scrolledPlace.x = scrolledPlace.y = 0;
        OSStatus barsHidden = HIScrollViewSetScrollBarAutoHide(scroll, true);
        HIViewGetFrame(scrolled, &scrolledFrame);
        if (barsHidden != noError || !HIScrollViewGetScrollBarAutoHide(scroll) || HIViewIsVisible(scrollBar) || scrolledFrame.size.width != 200
            || scrolledFrame.size.height != 100) {
            printf("HIScrollViewSetScrollBarAutoHide: the view in it is %g by %g\n", scrolledFrame.size.width, scrolledFrame.size.height);
            failures++;
        }
        DisposeWindow(scrollWindow);
        // An image view keeps any object as its image: there are no CGImages here.
        MenuRef standIn = NULL;
        CreateNewMenu(172, 0, &standIn);
        CGImageRef standInImage = (CGImageRef)(void *)standIn;
        CFIndex imageOwners = (CFIndex)GetMenuRetainCount(standIn);
        OSStatus imageMade = HIImageViewCreate(NULL, &imageView);
        Boolean wasOpaque = HIImageViewIsOpaque(imageView), scaled = HIImageViewGetScaleToFit(imageView);
        CGFloat wasAlpha = HIImageViewGetAlpha(imageView);
        CGImageRef noImage = HIImageViewCopyImage(imageView);
        OSStatus imageSet = HIImageViewSetImage(imageView, standInImage), alphaSet = HIImageViewSetAlpha(imageView, 0.5);
        CFIndex imageKept = (CFIndex)GetMenuRetainCount(standIn);
        CGImageRef copiedViewImage = HIImageViewCopyImage(imageView);
        CFIndex imageCopied = (CFIndex)GetMenuRetainCount(standIn);
        HIImageViewSetOpaque(imageView, true);
        HIImageViewSetScaleToFit(imageView, true);
        HIImageViewSetAutoTransform(imageView, kHIImageViewAutoTransformOnDisable);
        if (imageMade != noError || wasOpaque || scaled || wasAlpha != 1 || noImage != NULL || imageSet != noError || alphaSet != noError
            || copiedViewImage != standInImage || imageKept != imageOwners + 1 || imageCopied != imageOwners + 2 || HIImageViewGetAlpha(imageView) != 0.5
            || !HIImageViewIsOpaque(imageView) || !HIImageViewGetScaleToFit(imageView)
            || HIImageViewGetAutoTransform(imageView) != kHIImageViewAutoTransformOnDisable || HIImageViewSetImage(NULL, NULL) != -30599) {
            printf("HIImageView: %d, %d; the image is held %ld, %ld, %ld times\n", (int)imageMade, (int)imageSet, (long)imageOwners, (long)imageKept,
                   (long)imageCopied);
            failures++;
        }
        ReleaseMenu(standIn);
        CFRelease(imageView);
        if ((CFIndex)GetMenuRetainCount(standIn) != imageOwners) {
            printf("CFRelease: an image view kept its image\n");
            failures++;
        }
        DisposeMenu(standIn);
    }
    {
        // A toolbar, whose items come from its delegate when it is first shown.
        const EventTypeSpec toolbarKinds[] = {
            { kEventClassToolbar, kEventToolbarGetDefaultIdentifiers }, { kEventClassToolbar, kEventToolbarCreateItemWithIdentifier },
            { kEventClassToolbar, kEventToolbarItemAdded }, { kEventClassToolbar, kEventToolbarItemRemoved },
            { kEventClassToolbar, kEventToolbarLayoutChanged }, { kEventClassToolbar, kEventToolbarDisplayModeChanged },
            { kEventClassToolbar, kEventToolbarDisplaySizeChanged }, { kEventClassToolbar, kEventToolbarBeginMultiChange },
            { kEventClassToolbar, kEventToolbarEndMultiChange } };
        Rect barContent = { 100, 100, 300, 400 };
        WindowRef barWindow = NULL, otherWindow = NULL;
        HIToolbarRef bar = NULL, gotten = NULL;
        CFArrayRef barItems = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowStandardHandlerAttribute, &barContent, &barWindow);
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowStandardHandlerAttribute, &barContent, &otherWindow);
        OSStatus noName = HIToolbarCreate(NULL, 0, &bar), noToolbar = ShowHideWindowToolbar(barWindow, true, false);
        OSStatus barMade = HIToolbarCreate(CFSTR("com.example.toolbar"), kHIToolbarIsConfigurable, &bar);
        InstallEventHandler(HIObjectGetEventTarget(bar), ToolbarHandler, sizeof toolbarKinds / sizeof *toolbarKinds, toolbarKinds, NULL, NULL);
        OSStatus delegated = HIToolbarSetDelegate(bar, bar), barSet = SetWindowToolbar(barWindow, bar);
        SetWindowToolbar(otherWindow, bar);
        Boolean barHidden = !IsWindowToolbarVisible(barWindow);
        int askedEarly = toolbarDefaults;
        OSStatus barShown = ShowHideWindowToolbar(barWindow, true, false);
        ShowHideWindowToolbar(otherWindow, true, false);
        HIToolbarCopyItems(bar, &barItems);
        CFIndex barCount = barItems ? CFArrayGetCount(barItems) : -1;
        GetWindowToolbar(barWindow, &gotten);
        if (noName == noError || noToolbar == noError || barMade != noError || delegated != noError || HIToolbarGetDelegate(bar) != bar
            || barSet != noError || !barHidden || askedEarly != 0 || barShown != noError || toolbarDefaults != 1 || barCount != 3 || gotten != bar
            || toolbarLaidOut != 1 || !IsWindowToolbarVisible(barWindow)) {
            printf("ShowHideWindowToolbar: %d, %d, %d; asked %d times for items, has %ld\n", (int)noToolbar, (int)barMade, (int)barShown,
                   toolbarDefaults, (long)barCount);
            failures++;
        }
        if (barCount == 3) {
            HIToolbarItemRef one = (HIToolbarItemRef)CFArrayGetValueAtIndex(barItems, 0), line = (HIToolbarItemRef)CFArrayGetValueAtIndex(barItems, 1),
                             print = (HIToolbarItemRef)CFArrayGetValueAtIndex(barItems, 2), chosen = NULL;
            CFStringRef oneLabel = NULL, lineName = NULL;
            MenuCommand printCommand = 0;
            OptionBits lineBits = 0, own = 0, combined = 0;
            HIToolbarItemCopyLabel(one, &oneLabel);
            HIToolbarItemCopyIdentifier(line, &lineName);
            HIToolbarItemGetAttributes(line, &lineBits);
            HIToolbarItemGetCommandID(print, &printCommand);
            if (oneLabel == NULL || CFStringCompare(oneLabel, CFSTR("One"), 0) != 0 || lineName == NULL
                || CFStringCompare(lineName, kHIToolbarSeparatorIdentifier, 0) != 0 || !(lineBits & kHIToolbarItemIsSeparator)
                || printCommand != 'prnt' || HIToolbarItemGetToolbar(one) != bar) {
                printf("HIToolbar: its items are not those asked for\n");
                failures++;
            }
            if (oneLabel) CFRelease(oneLabel);
            if (lineName) CFRelease(lineName);
            OSStatus fixedBits = HIToolbarItemChangeAttributes(one, kHIToolbarItemIsSeparator, 0),
                     ownBits = HIToolbarItemChangeAttributesInWindow(one, barWindow, kHIToolbarItemSelected | kHIToolbarItemDisabled, 0, 0),
                     noInherit = HIToolbarItemChangeAttributesInWindow(one, NULL, 0, 0, kHIToolbarItemDisabled);
            HIToolbarItemGetAttributesInWindow(one, barWindow, &own, &combined);
            HIToolbarGetSelectedItemInWindow(bar, barWindow, &chosen);
            HIToolbarItemRef chosenThere = one;
            HIToolbarGetSelectedItemInWindow(bar, otherWindow, &chosenThere);
            if (fixedBits == noError || ownBits != noError || noInherit != parameterError
                || own != (kHIToolbarItemSelected | kHIToolbarItemDisabled) || combined != own || chosen != one || chosenThere != NULL
                || !HIToolbarItemIsEnabled(one)) {
                printf("HIToolbarItemChangeAttributesInWindow: %d, %d, %d; own %x, all %x\n", (int)fixedBits, (int)ownBits, (int)noInherit,
                       (unsigned)own, (unsigned)combined);
                failures++;
            }
        }
        if (barItems) CFRelease(barItems);
        // Putting items in and taking them out.
        HIToolbarItemRef added = NULL, twin = NULL, stranger = NULL;
        HIToolbarItemCreate(CFSTR("com.example.two"), 0, &added);
        HIToolbarItemCreate(CFSTR("com.example.two"), 0, &twin);
        OSStatus putIn = HIToolbarInsertItemAtIndex(bar, added, 1), putTwin = HIToolbarAppendItem(bar, twin),
                 putFar = HIToolbarInsertItemAtIndex(bar, twin, 40), unknown = HIToolbarCreateItemWithIdentifier(bar, CFSTR("com.example.unknown"), NULL, &stranger),
                 takenOut = HIToolbarRemoveItemAtIndex(bar, 1), takenFar = HIToolbarRemoveItemAtIndex(bar, 40);
        if (putIn != noError || putTwin == noError || putFar == noError || unknown == noError || stranger != NULL || takenOut != noError
            || takenFar == noError || toolbarAdded != 1 || toolbarAddedAt != 1 || toolbarRemoved != 1 || HIToolbarItemGetToolbar(added) != NULL) {
            printf("HIToolbarInsertItemAtIndex: %d, %d, %d; added %d at %ld, removed %d\n", (int)putIn, (int)putTwin, (int)putFar, toolbarAdded,
                   toolbarAddedAt, toolbarRemoved);
            failures++;
        }
        CFRelease(twin);
        // What an item keeps.
        MenuRef itemMenu = NULL, copiedMenu = NULL;
        CreateNewMenu(173, 0, &itemMenu);
        CFIndex menuOwners = (CFIndex)GetMenuRetainCount(itemMenu);
        CFStringRef shortHelp = NULL, longHelp = CFSTR("unset");
        HIToolbarItemSetHelpText(added, CFSTR("Short"), NULL);
        HIToolbarItemCopyHelpText(added, &shortHelp, &longHelp);
        HIToolbarItemSetMenu(added, itemMenu);
        HIToolbarItemCopyMenu(added, &copiedMenu);
        CFIndex menuCopied = (CFIndex)GetMenuRetainCount(itemMenu);
        HIToolbarItemSetEnabled(added, false);
        Boolean nowDisabled = !HIToolbarItemIsEnabled(added);
        if (shortHelp == NULL || CFStringCompare(shortHelp, CFSTR("Short"), 0) != 0 || longHelp != NULL || copiedMenu != itemMenu
            || menuCopied != menuOwners + 2 || !nowDisabled || HIToolbarItemConfigDataChanged(added) != noError
            || HIToolbarItemSetLabel(NULL, CFSTR("x")) != parameterError) {
            printf("HIToolbarItem: help, menu (held %ld, then %ld) or state is wrong\n", (long)menuOwners, (long)menuCopied);
            failures++;
        }
        if (shortHelp) CFRelease(shortHelp);
        ReleaseMenu(itemMenu);
        CFRelease(added);
        if ((CFIndex)GetMenuRetainCount(itemMenu) != menuOwners) {
            printf("CFRelease: a toolbar item kept its menu\n");
            failures++;
        }
        DisposeMenu(itemMenu);
        // How it shows its items, set by calls and by the commands.
        HIToolbarDisplayMode shownMode = 9;
        HIToolbarDisplaySize shownSize = 9;
        OSStatus modeSet = HIToolbarSetDisplayMode(bar, kHIToolbarDisplayModeIconOnly), badMode = HIToolbarSetDisplayMode(bar, 4);
        HIToolbarSetDisplaySize(bar, kHIToolbarDisplaySizeSmall);
        OSStatus cycled = SendWindowCommand(barWindow, kHICommandCycleToolbarModeSmaller);
        HIToolbarGetDisplayMode(bar, &shownMode);
        HIToolbarGetDisplaySize(bar, &shownSize);
        OSStatus toggled = SendWindowCommand(barWindow, kHICommandToggleToolbar);
        Boolean hidNow = !IsWindowToolbarVisible(barWindow), otherStays = IsWindowToolbarVisible(otherWindow);
        SendWindowCommand(otherWindow, kHICommandToggleAllToolbars);
        Boolean allHidden = !IsWindowToolbarVisible(barWindow) && !IsWindowToolbarVisible(otherWindow);
        if (modeSet != noError || badMode == noError || cycled != noError || shownMode != kHIToolbarDisplayModeLabelOnly
            || shownSize != kHIToolbarDisplaySizeNormal || toolbarModes != 2 || toolbarSizes != 2 || toolbarMulti != 2 || toggled != noError
            || !hidNow || !otherStays || !allHidden) {
            printf("HIToolbarSetDisplayMode: mode %d, size %d, told %d, %d, %d; commands %d, %d\n", (int)shownMode, (int)shownSize, toolbarModes,
                   toolbarSizes, toolbarMulti, (int)cycled, (int)toggled);
            failures++;
        }
        // A program's own kind of item, made from the Toolbox's.
        const EventTypeSpec ownKinds[] = {
            { kEventClassHIObject, kEventHIObjectConstruct }, { kEventClassHIObject, kEventHIObjectInitialize },
            { kEventClassHIObject, kEventHIObjectDestruct }, { kEventClassToolbarItem, kEventToolbarItemLabelChanged },
            { kEventClassToolbarItem, kEventToolbarItemEnabledStateChanged } };
        CFStringRef ownClass = CFSTR("com.example.toolbaritem"), ownName = CFSTR("com.example.own"), ownLabel = NULL;
        HIObjectClassRef ownClassRef = NULL;
        HIObjectRef ownItem = NULL, unnamed = NULL;
        EventRef starting = NULL;
        UInt32 ownOptions = kHIToolbarItemAllowDuplicates;
        OSStatus registered = HIObjectRegisterSubclass(ownClass, kHIToolbarItemClassID, 0, OwnItemHandler, sizeof ownKinds / sizeof *ownKinds,
                                                       ownKinds, NULL, &ownClassRef);
        CreateEvent(NULL, kEventClassHIObject, kEventHIObjectInitialize, 0, 0, &starting);
        SetEventParameter(starting, kEventParamToolbarItemIdentifier, 'cfst', sizeof ownName, &ownName);
        SetEventParameter(starting, kEventParamAttributes, 'magn', sizeof ownOptions, &ownOptions);
        OSStatus ownMade = HIObjectCreate(ownClass, starting, &ownItem), unnamedMade = HIObjectCreate(ownClass, NULL, &unnamed);
        ReleaseEvent(starting);
        int destroyedEarly = itemDestroyed;
        HIToolbarItemCopyLabel(ownItem, &ownLabel);
        HIToolbarItemSetEnabled(ownItem, false);
        HIToolbarItemSetEnabled(ownItem, false);
        OSStatus ownAdded = HIToolbarAppendItem(bar, ownItem);
        if (ownItem) CFRelease(ownItem);
        if (registered != noError || ownMade != noError || unnamedMade == noError || ownLabel == NULL || CFStringCompare(ownLabel, CFSTR("Own"), 0) != 0
            || itemChanges[kEventToolbarItemLabelChanged] != 1 || itemChanges[kEventToolbarItemEnabledStateChanged] != 1 || ownAdded != noError
            || itemDestroyed != destroyedEarly) {
            printf("HIObjectRegisterSubclass: a toolbar item: %d, %d, %d; told %d, %d\n", (int)registered, (int)ownMade, (int)unnamedMade,
                   itemChanges[kEventToolbarItemLabelChanged], itemChanges[kEventToolbarItemEnabledStateChanged]);
            failures++;
        }
        if (ownLabel) CFRelease(ownLabel);
        // The windows keep the toolbar, and it its items.
        CFRelease(bar);
        SetWindowToolbar(barWindow, NULL);
        int destroyedKept = itemDestroyed;
        DisposeWindow(otherWindow);
        if (destroyedKept != destroyedEarly || itemDestroyed != destroyedEarly + 1) {
            printf("DisposeWindow: its toolbar's items were released %d times, then %d\n", destroyedKept - destroyedEarly, itemDestroyed - destroyedEarly);
            failures++;
        }
        DisposeWindow(barWindow);
    }
    // A data browser: its callbacks, items, columns, selection and editing.
    {
        Rect browserContent = { 60, 60, 260, 360 }, browserBounds = { 10, 10, 150, 227 }, partBounds = { 0, 0, 0, 0 };
        WindowRef browserWindow = NULL;
        ControlRef browser = NULL;
        DataBrowserCallbacks callbacks, readBack;
        DataBrowserListViewColumnDesc column;
        DataBrowserListViewHeaderDesc header;
        DataBrowserItemID top[] = { 3, 2, 1 }, first = 0, last = 0, editItem = 0;
        DataBrowserPropertyID editProperty = 0;
        ItemCount all = 0, chosen = 0;
        unsigned long sum = 0;
        DataBrowserItemState itemState = 0;
        UInt16 width = 0;
        CFStringRef editText = NULL;
        CFDictionaryRef arranged = NULL;
        Boolean standardGap = false;
        CGFloat gap = 0;
        ControlKind browserKind = { 0, 0 };
        Handle found = NewHandle(0);
        CreateNewWindow(kDocumentWindowClass, 0, &browserContent, &browserWindow);
        OSStatus made = CreateDataBrowserControl(browserWindow, &browserBounds, kDataBrowserListView, &browser);
        GetControlKind(browser, &browserKind);
        if (made != noError || browserKind.kind != kControlKindDataBrowser
            || CreateDataBrowserControl(browserWindow, &browserBounds, 'none', &browser) != parameterError) {
            printf("CreateDataBrowserControl: %d, kind %x\n", (int)made, (unsigned)browserKind.kind);
            failures++;
        }
        {
            // The elements of a data browser's parts: two of the same part are equal, and a part is read back
            // from its element in either version of the record.
            DataBrowserAccessibilityItemInfo row = { .version = 0 }, cell = { .version = 1 }, back = { .version = 9 }, wide = { .version = 9 };
            DataBrowserAccessibilityItemInfo unknown = { .version = 2 };
            row.u.v0.item = 7;
            cell.u.v1.container = 3;
            cell.u.v1.item = 7;
            cell.u.v1.columnProperty = 'name';
            cell.u.v1.propertyPart = kDataBrowserPropertyEnclosingPart;
            cell.u.v1.rowIndex = 4;
            cell.u.v1.columnIndex = 1;
            AXUIElementRef rowElement = AXUIElementCreateWithDataBrowserAndItemInfo(browser, &row);
            AXUIElementRef rowAgain = AXUIElementCreateWithDataBrowserAndItemInfo(browser, &row);
            AXUIElementRef cellElement = AXUIElementCreateWithDataBrowserAndItemInfo(browser, &cell);
            AXUIElementRef whole = AXUIElementCreateWithHIObjectAndIdentifier((HIObjectRef)browser, 0);
            AXUIElementRef stray = AXUIElementCreateWithHIObjectAndIdentifier((HIObjectRef)browser, 0x7FFFFFFF);
            AXUIElementRef elsewhere = AXUIElementCreateWithHIObjectAndIdentifier((HIObjectRef)browserWindow, 1);
            OSStatus rowRead = rowElement ? AXUIElementGetDataBrowserItemInfo(rowElement, browser, 1, &wide) : -1;
            OSStatus cellRead = cellElement ? AXUIElementGetDataBrowserItemInfo(cellElement, browser, 0, &back) : -1;
            if (rowElement == NULL || rowAgain == NULL || cellElement == NULL || !CFEqual(rowElement, rowAgain) || CFEqual(rowElement, cellElement)
                || AXUIElementGetHIObject(rowElement) != (HIObjectRef)browser
                || AXUIElementCreateWithDataBrowserAndItemInfo(NULL, &row) != NULL
                || AXUIElementCreateWithDataBrowserAndItemInfo(browser, NULL) != NULL
                || AXUIElementCreateWithDataBrowserAndItemInfo(browser, &unknown) != NULL
                || rowRead != noError || wide.version != 1 || wide.u.v1.item != 7 || wide.u.v1.container != 0
                || wide.u.v1.columnProperty != 0 || wide.u.v1.rowIndex != 0 || wide.u.v1.columnIndex != 0
                || cellRead != noError || back.version != 0 || back.u.v0.container != 3 || back.u.v0.item != 7
                || back.u.v0.columnProperty != 'name' || back.u.v0.propertyPart != kDataBrowserPropertyEnclosingPart
                || AXUIElementGetDataBrowserItemInfo(cellElement, browser, 1, &wide) != noError || wide.u.v1.rowIndex != 4
                || wide.u.v1.columnIndex != 1
                || AXUIElementGetDataBrowserItemInfo(whole, browser, 0, &back) != errDataBrowserItemNotFound
                || AXUIElementGetDataBrowserItemInfo(stray, browser, 0, &back) != errDataBrowserItemNotFound
                || AXUIElementGetDataBrowserItemInfo(elsewhere, browser, 0, &back) != parameterError
                || AXUIElementGetDataBrowserItemInfo(NULL, browser, 0, &back) != parameterError
                || AXUIElementGetDataBrowserItemInfo(rowElement, browser, 2, &back) != parameterError
                || AXUIElementGetDataBrowserItemInfo(rowElement, browser, 0, NULL) != parameterError) {
                printf("AXUIElementCreateWithDataBrowserAndItemInfo: row %d, cell %d\n", (int)rowRead, (int)cellRead);
                failures++;
            }
            const void *elements[] = { rowElement, rowAgain, cellElement, whole, stray, elsewhere };
            for (int index = 0; index < 6; index++) if (elements[index]) CFRelease(elements[index]);
        }

        callbacks.version = kDataBrowserLatestCallbacks;
        readBack.version = kDataBrowserLatestCallbacks;
        OSStatus cleared = InitDataBrowserCallbacks(&callbacks);
        callbacks.u.v1.itemDataCallback = BrowserData;
        callbacks.u.v1.itemCompareCallback = BrowserCompare;
        callbacks.u.v1.itemNotificationCallback = (DataBrowserItemNotificationUPP)BrowserNotice;
        OSStatus connected = SetDataBrowserCallbacks(browser, &callbacks);
        GetDataBrowserCallbacks(browser, &readBack);
        if (cleared != noError || connected != noError || readBack.u.v1.itemCompareCallback != BrowserCompare
            || readBack.u.v1.selectContextualMenuCallback != NULL) {
            printf("SetDataBrowserCallbacks: %d, %d\n", (int)cleared, (int)connected);
            failures++;
        }

        memset(&column, 0, sizeof column);
        column.propertyDesc.propertyID = 'name';
        column.propertyDesc.propertyType = kDataBrowserTextType;
        column.propertyDesc.propertyFlags = kDataBrowserListViewDefaultColumnFlags | kDataBrowserPropertyIsEditable;
        column.headerBtnDesc.version = kDataBrowserListViewLatestHeaderDesc;
        column.headerBtnDesc.minimumWidth = 50;
        column.headerBtnDesc.maximumWidth = 120;
        column.headerBtnDesc.titleString = CFSTR("Name");
        column.headerBtnDesc.initialOrder = kDataBrowserOrderIncreasing;
        OSStatus addedColumn = AddDataBrowserListViewColumn(browser, &column, kDataBrowserListViewAppendColumn);
        SetDataBrowserTableViewNamedColumnWidth(browser, 'name', 500);
        GetDataBrowserTableViewNamedColumnWidth(browser, 'name', &width);
        memset(&header, 0, sizeof header);
        OSStatus described = GetDataBrowserListViewHeaderDesc(browser, 'name', &header);
        if (sizeof column != 58 || addedColumn != noError || width != 120 || described != noError || header.minimumWidth != 50
            || header.titleString == NULL || CFStringCompare(header.titleString, CFSTR("Name"), 0) != 0
            || header.initialOrder != kDataBrowserOrderIncreasing
            || GetDataBrowserListViewHeaderDesc(browser, 'none', &header) != errDataBrowserPropertyNotFound) {
            printf("AddDataBrowserListViewColumn: %d, %d; %d wide; %d bytes\n", (int)addedColumn, (int)described, width, (int)sizeof column);
            failures++;
        }

        OSStatus added = AddDataBrowserItems(browser, kDataBrowserNoItem, 3, top, kDataBrowserItemNoProperty);
        SetDataBrowserSortProperty(browser, 'name');
        OSStatus openedIt = OpenDataBrowserContainer(browser, 2);
        GetDataBrowserItemCount(browser, kDataBrowserNoItem, true, kDataBrowserItemAnyState, &all);
        OSStatus listed = GetDataBrowserItems(browser, kDataBrowserNoItem, true, kDataBrowserItemAnyState, found);
        ForEachDataBrowserItem(browser, kDataBrowserNoItem, false, kDataBrowserItemAnyState, BrowserSum, &sum);
        DataBrowserItemID *listing = (DataBrowserItemID *)*found;
        if (added != noError || openedIt != noError || browserAdded != 5 || browserOpened != 1 || all != 5 || listed != noError || sum != 6
            || GetHandleSize(found) != 20 || listing[0] != 1 || listing[1] != 2 || listing[2] != 21 || listing[3] != 22 || listing[4] != 3) {
            printf("AddDataBrowserItems: %d, %d; %d added, %d opened, %d there\n", (int)added, (int)openedIt, browserAdded, browserOpened, (int)all);
            failures++;
        }

        DataBrowserItemID chosenItems[] = { 22, 1 };
        OSStatus selecting = SetDataBrowserSelectedItems(browser, 2, chosenItems, kDataBrowserItemsAssign);
        GetDataBrowserSelectionAnchor(browser, &first, &last);
        GetDataBrowserItemCount(browser, kDataBrowserNoItem, true, kDataBrowserItemIsSelected, &chosen);
        GetDataBrowserItemState(browser, 2, &itemState);
        if (selecting != noError || browserSelected != 2 || first != 1 || last != 22 || chosen != 2 || !IsDataBrowserItemSelected(browser, 22)
            || itemState != kDataBrowserContainerIsOpen
            || SetDataBrowserSelectedItems(browser, 1, &sum, kDataBrowserItemsAdd) != errDataBrowserItemNotFound) {
            printf("SetDataBrowserSelectedItems: %d; %d told, %d to %d, %d chosen, state %d\n", (int)selecting, browserSelected,
                   (int)first, (int)last, (int)chosen, (int)itemState);
            failures++;
        }

        // Below the frame and the header, in the window's content.
        OSStatus placed = GetDataBrowserItemPartBounds(browser, 2, 'name', kDataBrowserPropertyEnclosingPart, &partBounds);
        if (placed != noError || partBounds.top != 50 || partBounds.left != 11 || partBounds.bottom != 72 || partBounds.right != 131) {
            printf("GetDataBrowserItemPartBounds: %d; %d, %d, %d, %d\n", (int)placed, partBounds.top, partBounds.left, partBounds.bottom,
                   partBounds.right);
            failures++;
        }

        DataBrowserSetMetric(browser, kDataBrowserMetricIconAndTextGap, false, 7);
        OSStatus measured = DataBrowserGetMetric(browser, kDataBrowserMetricIconAndTextGap, &standardGap, &gap);
        if (measured != noError || standardGap || gap != 7 || DataBrowserSetMetric(browser, 9, false, 1) != parameterError) {
            printf("DataBrowserSetMetric: %d, %d\n", (int)measured, (int)gap);
            failures++;
        }

        OSStatus editing = SetDataBrowserEditItem(browser, 21, 'name');
        GetDataBrowserEditItem(browser, &editItem, &editProperty);
        CopyDataBrowserEditText(browser, &editText);
        Boolean canCut = EnableDataBrowserEditCommand(browser, kDataBrowserEditMsgCut);
        OSStatus cut = ExecuteDataBrowserEditCommand(browser, kDataBrowserEditMsgCut);
        ExecuteDataBrowserEditCommand(browser, kDataBrowserEditMsgPaste);
        ExecuteDataBrowserEditCommand(browser, kDataBrowserEditMsgPaste);
        SetDataBrowserEditItem(browser, kDataBrowserNoItem, kDataBrowserItemNoProperty);
        if (editing != noError || editItem != 21 || editProperty != 'name' || editText == NULL
            || CFStringCompare(editText, CFSTR("Item 21"), 0) != 0 || !canCut || cut != noError || browserEdited != 1
            || strcmp(browserEdit, "Item 21Item 21") != 0 || EnableDataBrowserEditCommand(browser, kDataBrowserEditMsgPaste)) {
            printf("SetDataBrowserEditItem: %d; item %d, \"%s\"\n", (int)editing, (int)editItem, browserEdit);
            failures++;
        }

        SetDataBrowserTableViewNamedColumnWidth(browser, 'name', 77);
        OSStatus keptState = GetDataBrowserUserState(browser, &arranged);
        SetDataBrowserTableViewNamedColumnWidth(browser, 'name', 60);
        OSStatus restored = SetDataBrowserUserState(browser, arranged);
        GetDataBrowserTableViewNamedColumnWidth(browser, 'name', &width);
        if (keptState != noError || restored != noError || width != 77) {
            printf("SetDataBrowserUserState: %d, %d; %d wide\n", (int)keptState, (int)restored, width);
            failures++;
        }

        CloseDataBrowserContainer(browser, 2);
        OSStatus removedAll = RemoveDataBrowserItems(browser, kDataBrowserNoItem, 0, NULL, kDataBrowserItemNoProperty);
        GetDataBrowserItemCount(browser, kDataBrowserNoItem, true, kDataBrowserItemAnyState, &all);
        if (removedAll != noError || browserRemoved != 5 || all != 0) {
            printf("RemoveDataBrowserItems: %d; %d told, %d left\n", (int)removedAll, browserRemoved, (int)all);
            failures++;
        }

        UInt32 pathLength = 0;
        SetDataBrowserViewStyle(browser, kDataBrowserColumnView);
        OSStatus shown = SetDataBrowserTarget(browser, 2);
        GetDataBrowserColumnViewPathLength(browser, &pathLength);
        OSStatus pathed = GetDataBrowserColumnViewPath(browser, found);
        if (shown != noError || pathLength != 1 || pathed != noError || GetHandleSize(found) != 4 || *(DataBrowserItemID *)*found != 2
            || GetDataBrowserTarget(browser, &first) != noError || first != 2) {
            printf("SetDataBrowserTarget: %d, %d; %d shown, target %d\n", (int)shown, (int)pathed, (int)pathLength, (int)first);
            failures++;
        }
        if (header.titleString) CFRelease(header.titleString);
        if (editText) CFRelease(editText);
        if (arranged) CFRelease(arranged);
        DisposeHandle(found);
        DisposeWindow(browserWindow);
    }
    // A data browser drawn, clicked and typed into. Its frame is a pixel, its
    // header 17 high and each row 22.
    {
        extern void GetCPixel(short h, short v, RGBColor *color);
        Rect clickContent = { 60, 60, 260, 360 }, clickBounds = { 10, 10, 150, 227 };
        WindowRef clickWindow = NULL;
        ControlRef clicked = NULL, clickRoot = NULL;
        DataBrowserCallbacks clickCallbacks;
        DataBrowserCustomCallbacks customCallbacks;
        DataBrowserListViewColumnDesc clickColumn;
        DataBrowserItemID clickItems[] = { 1, 2, 3, 4, 5, 6, 7, 8 };
        DataBrowserSortOrder clickOrder = 0;
        ItemCount clickCount = 0;
        DataBrowserItemState clickState = 0;
        UInt32 scrolledTop = 0, scrolledLeft = 0;
        RGBColor painted = { 1, 1, 1 }, beside = { 0, 0, 0 };
        CreateNewWindow(kDocumentWindowClass, 0, &clickContent, &clickWindow);
        CreateRootControl(clickWindow, &clickRoot);
        ShowWindow(clickWindow);
        CreateDataBrowserControl(clickWindow, &clickBounds, kDataBrowserListView, &clicked);
        clickCallbacks.version = kDataBrowserLatestCallbacks;
        InitDataBrowserCallbacks(&clickCallbacks);
        clickCallbacks.u.v1.itemDataCallback = BrowserData;
        clickCallbacks.u.v1.itemCompareCallback = BrowserCompare;
        SetDataBrowserCallbacks(clicked, &clickCallbacks);
        customCallbacks.version = kDataBrowserLatestCustomCallbacks;
        InitDataBrowserCustomCallbacks(&customCallbacks);
        customCallbacks.u.v1.drawItemCallback = CustomDraw;
        customCallbacks.u.v1.hitTestCallback = CustomHit;
        customCallbacks.u.v1.trackingCallback = CustomTrack;
        SetDataBrowserCustomCallbacks(clicked, &customCallbacks);
        memset(&clickColumn, 0, sizeof clickColumn);
        clickColumn.propertyDesc.propertyID = 'name';
        clickColumn.propertyDesc.propertyType = kDataBrowserTextType;
        clickColumn.propertyDesc.propertyFlags = kDataBrowserListViewDefaultColumnFlags;
        clickColumn.headerBtnDesc.version = kDataBrowserListViewLatestHeaderDesc;
        clickColumn.headerBtnDesc.minimumWidth = 100;
        clickColumn.headerBtnDesc.maximumWidth = 100;
        clickColumn.headerBtnDesc.initialOrder = kDataBrowserOrderIncreasing;
        AddDataBrowserListViewColumn(clicked, &clickColumn, kDataBrowserListViewAppendColumn);
        clickColumn.propertyDesc.propertyID = 'cust';
        clickColumn.propertyDesc.propertyType = kDataBrowserCustomType;
        clickColumn.headerBtnDesc.minimumWidth = 50;
        clickColumn.headerBtnDesc.maximumWidth = 50;
        AddDataBrowserListViewColumn(clicked, &clickColumn, kDataBrowserListViewAppendColumn);
        SetDataBrowserListViewDisclosureColumn(clicked, 'name', false);
        AddDataBrowserItems(clicked, kDataBrowserNoItem, 8, clickItems, kDataBrowserItemNoProperty);

        SetPortWindowPort(clickWindow);
        Draw1Control(clicked);
        GetCPixel(130, 40, &painted);
        GetCPixel(165, 40, &beside);
        // Four rows and part of a fifth are seen: 106 pixels.
        if (customDraws != 5 || customWidth != 38 || painted.red != 0 || beside.red != 0xFFFF) {
            printf("Draw1Control: %d custom items drawn, %d wide; %x, %x\n", customDraws, customWidth, painted.red, beside.red);
            failures++;
        }

        Point onSecond = { 61, 80 }, onTriangle = { 61, 21 }, onCustom = { 40, 130 }, onHeader = { 18, 50 }, onDownArrow = { 126, 218 };
        ControlPartCode firstPart = HandleControlClick(clicked, onSecond, 0, NULL);
        Boolean choseSecond = IsDataBrowserItemSelected(clicked, 2);
        ControlRef foundBrowser = NULL;
        ControlPartCode foundPart = FindControl(onSecond, clickWindow, &foundBrowser);
        if (firstPart != kControlDataBrowserPart || !choseSecond || foundPart != kControlDataBrowserPart || foundBrowser != clicked) {
            printf("HandleControlClick: part %d of a data browser, found %d, selected %d\n", firstPart, foundPart, choseSecond);
            failures++;
        }
        HandleControlClick(clicked, onCustom, 0, NULL);
        Boolean stoppedClick = !IsDataBrowserItemSelected(clicked, 1);
        customAnswer = kDataBrowserContentHit;
        HandleControlClick(clicked, onCustom, 0, NULL);
        if (!stoppedClick || customHits != 2 || customTracks != 2 || !IsDataBrowserItemSelected(clicked, 1)) {
            printf("DataBrowserTrackingUPP: %d hit tests, %d tracked\n", customHits, customTracks);
            failures++;
        }
        HandleControlClick(clicked, onTriangle, 0, NULL);
        GetDataBrowserItemState(clicked, 2, &clickState);
        HandleControlClick(clicked, onHeader, 0, NULL);
        HandleControlClick(clicked, onHeader, 0, NULL);
        GetDataBrowserSortOrder(clicked, &clickOrder);
        if (!(clickState & kDataBrowserContainerIsOpen) || clickOrder != kDataBrowserOrderDecreasing) {
            printf("HandleControlClick: a triangle gave state %d, a header order %d\n", (int)clickState, clickOrder);
            failures++;
        }

        // The vertical bar's lower arrow, above the horizontal bar.
        ControlPartCode barPart = HandleControlClick(clicked, onDownArrow, 0, NULL);
        GetDataBrowserScrollPosition(clicked, &scrolledTop, &scrolledLeft);
        SetDataBrowserScrollPosition(clicked, 0, 0);
        SetDataBrowserSelectedItems(clicked, 1, clickItems, kDataBrowserItemsAssign);
        // The order is decreasing now, so 2 is above 1.
        ControlPartCode keyPart = HandleControlKey(clicked, 0, 0x1E, 0);
        GetDataBrowserItemCount(clicked, kDataBrowserNoItem, true, kDataBrowserItemIsSelected, &clickCount);
        if (barPart != kControlDataBrowserPart || scrolledTop == 0 || keyPart != kControlDataBrowserPart || clickCount != 1
            || !IsDataBrowserItemSelected(clicked, 2) || HandleControlKey(clicked, 0, 'x', 0) != 0) {
            printf("HandleControlKey: %d; bar %d scrolled to %d; %d selected\n", keyPart, barPart, (int)scrolledTop, (int)clickCount);
            failures++;
        }
        DisposeWindow(clickWindow);
    }
    {
        // Many attributes of a menu item at once, and those of the menu.
        MenuRef kept = NewMenu(160, (ConstStr255Param)"\004Kept"), under = NewMenu(161, (ConstStr255Param)"\005Under");
        AppendMenuItemText(kept, (ConstStr255Param)"\004Open");
        AppendMenuItemText(kept, (ConstStr255Param)"\005Close");
        MenuItemDataRec given;
        memset(&given, 0, sizeof given);
        given.whichData = kMenuItemDataText | kMenuItemDataMark | kMenuItemDataCmdKey | kMenuItemDataStyle | kMenuItemDataEnabled
            | kMenuItemDataCommandID | kMenuItemDataSubmenuHandle | kMenuItemDataRefcon | kMenuItemDataIndent | kMenuItemDataProperties;
        given.text = (StringPtr)"\004Save";
        given.mark = 18;
        given.cmdKey = 'S';
        given.style = 1;
        given.enabled = 0;
        given.cmdID = 'save';
        given.submenuHandle = under;
        given.refcon = (URefCon)77;
        given.indent = 2;
        given.properties = NewCollection();
        AddCollectionItem(given.properties, 'mine', 'size', 3, "abc");
        ItemCount underOwners = GetMenuRetainCount(under);
        OSStatus givenStatus = SetMenuItemData(kept, 1, 0, &given);
        if (givenStatus != noError || IsMenuItemEnabled(kept, 1) || GetMenuRetainCount(under) != underOwners + 1) {
            printf("SetMenuItemData: %d, enabled %d, submenu retained %d then %d\n", (int)givenStatus, IsMenuItemEnabled(kept, 1),
                   (int)underOwners, (int)GetMenuRetainCount(under));
            failures++;
        }
        DisposeCollection(given.properties);
        Str255 name = {0};
        MenuItemDataRec got;
        memset(&got, 0xFF, sizeof got);
        got.whichData = given.whichData | kMenuItemDataCFString | kMenuItemDataIconHandle | kMenuItemDataCmdVirtualKey;
        got.text = name;
        got.properties = NULL;
        // The command key of an item with a submenu is the submenu character.
        if (CopyMenuItemData(kept, 'save', 1, &got) != noError || got.whichData != given.whichData || name[0] != 4
            || memcmp(name + 1, "Save", 4) != 0 || got.mark != 18 || got.cmdKey != 0x1B || got.style != 1 || got.enabled
            || got.cmdID != 'save' || got.submenuHandle != under || got.refcon != (URefCon)77 || got.indent != 2
            || got.cfText != NULL || got.iconHandle != NULL || got.cmdVirtualKey != 0) {
            printf("CopyMenuItemData: got flags %llx, name of %d, mark %d, key %d, style %d, enabled %d, command %x, refcon %p, indent %d\n",
                   (unsigned long long)got.whichData, name[0], got.mark, got.cmdKey, got.style, got.enabled, (unsigned)got.cmdID,
                   (void *)got.refcon, (int)got.indent);
            failures++;
        }
        char kept3[3] = {0};
        SInt32 keptSize = 3;
        if (got.properties == NULL || GetTaggedCollectionItem(got.properties, 'mine', 1, &keptSize, kept3) != 0
            || memcmp(kept3, "abc", 3) != 0) {
            printf("CopyMenuItemData: no properties\n");
            failures++;
        }
        if (got.properties != NULL) DisposeCollection(got.properties);
        // Item 0 is the menu, which has no mark.
        given.whichData = kMenuItemDataText | kMenuItemDataRefcon | kMenuItemDataMark;
        SetMenuItemData(kept, 0, 0, &given);
        got.whichData = kMenuItemDataText | kMenuItemDataRefcon | kMenuItemDataMark;
        got.text = name;
        name[0] = 0;
        got.refcon = 0;
        if (CopyMenuItemData(kept, 0, 0, &got) != noError || got.whichData != (kMenuItemDataText | kMenuItemDataRefcon)
            || name[0] != 4 || got.refcon != (URefCon)77 || got.mark != 0) {
            printf("CopyMenuItemData: menu's own data %llx\n", (unsigned long long)got.whichData);
            failures++;
        }
        if (CopyMenuItemData(kept, 9, 0, &got) == noError || SetMenuItemData(NULL, 1, 0, &given) == noError) {
            printf("CopyMenuItemData: took an item there isn't\n");
            failures++;
        }
        SetMCInfo(NULL);
        SetMCEntries(0, NULL);
        DeleteMCEntries(160, 1);
        DisposeMCInfo(NULL);
        if (GetMCInfo() != NULL) {
            printf("GetMCInfo: a color table\n");
            failures++;
        }
        DisposeMenu(kept);
        DisposeMenu(under);
    }
    {
        // Windows made by attribute numbers, the Dock's menus, and the rest
        // of what is kept of the application.
        const int bits[] = { kHIWindowBitCloseBox, kHIWindowBitCollapseBox, 0 };
        HIRect frame = { { 120, 140 }, { 200, 100 } };
        WindowRef numbered = NULL;
        Rect numberedBounds = {0};
        if (HIWindowCreate(kDocumentWindowClass, bits, NULL, kHICoordSpaceScreenPixel, &frame, &numbered) != noError || numbered == NULL
            || GetWindowBounds(numbered, kWindowContentRgn, &numberedBounds) != noError || numberedBounds.left != 120
            || numberedBounds.top != 140 || numberedBounds.right != 320 || numberedBounds.bottom != 240
            || !HIWindowTestAttribute(numbered, kHIWindowBitCloseBox) || HIWindowTestAttribute(numbered, kHIWindowBitResizable)) {
            printf("HIWindowCreate: no such window\n");
            failures++;
        }
        if (HIWindowCreate(kDocumentWindowClass, bits, NULL, kHICoordSpaceWindow, &frame, &numbered) == noError) {
            printf("HIWindowCreate: took window coordinates\n");
            failures++;
        }
        ThemeBrush brush = 0;
        if (HIWindowGetThemeBackground(numbered, &brush) == noError
            || SetThemeWindowBackground(numbered, kThemeBrushDialogBackgroundActive, 0) != noError
            || HIWindowGetThemeBackground(numbered, &brush) != noError || brush != kThemeBrushDialogBackgroundActive) {
            printf("HIWindowGetThemeBackground: %d\n", brush);
            failures++;
        }
        MenuRef dock = NewMenu(170, (ConstStr255Param)"\004Dock");
        EventRef dockEvent = NULL;
        MenuRef answered = NULL;
        ItemCount dockOwners = GetMenuRetainCount(dock);
        SetWindowDockTileMenu(numbered, dock);
        CreateEvent(NULL, kEventClassWindow, kEventWindowGetDockTileMenu, 0, 0, &dockEvent);
        SetEventParameter(dockEvent, kEventParamDirectObject, typeWindowRef, sizeof numbered, &numbered);
        if (GetWindowDockTileMenu(numbered) != dock || GetMenuRetainCount(dock) != dockOwners + 1
            || SendEventToEventTarget(dockEvent, GetWindowEventTarget(numbered)) != noError
            || GetEventParameter(dockEvent, kEventParamMenuRef, typeMenuRef, NULL, sizeof answered, NULL, &answered) != noError
            || answered != dock) {
            printf("SetWindowDockTileMenu: retained %d, answered %p\n", (int)GetMenuRetainCount(dock), (void *)answered);
            failures++;
        }
        ReleaseEvent(dockEvent);
        if (GetApplicationDockTileMenu() != NULL || SetApplicationDockTileMenu(dock) != noError || GetApplicationDockTileMenu() != dock
            || SetApplicationDockTileMenu(NULL) != noError || GetApplicationDockTileMenu() != NULL) {
            printf("SetApplicationDockTileMenu: not kept\n");
            failures++;
        }
        if (UpdateCollapsedWindowDockTile(numbered) == noError) {
            printf("UpdateCollapsedWindowDockTile: a tile for a window that isn't collapsed\n");
            failures++;
        }
        SInt32 path = 1;
        if (WindowPathSelect(numbered, NULL, &path) != -5602 || path != 0) {
            printf("WindowPathSelect: no proxy, %d\n", (int)path);
            failures++;
        }
        BeginAppModalStateForWindow(numbered);
        if (HIApplicationGetFocus(1) != numbered || HIApplicationGetFocus(0) != GetUserFocusWindow()) {
            printf("HIApplicationGetFocus: not the modal window\n");
            failures++;
        }
        EndAppModalStateForWindow(numbered);
        DisposeWindow(numbered);
        if (GetMenuRetainCount(dock) != dockOwners) {
            printf("DisposeWindow: Dock menu retained %d\n", (int)GetMenuRetainCount(dock));
            failures++;
        }
        MenuRef over = NewMenu(171, (ConstStr255Param)"\004Over");
        CFArrayRef parents = NULL;
        AppendMenuItemText(over, (ConstStr255Param)"\004Dock");
        SetMenuItemHierarchicalMenu(over, 1, dock);
        if (HIMenuCopyParents(over, &parents) != noError || parents != NULL || HIMenuCopyParents(dock, &parents) != noError
            || parents == NULL || CFArrayGetCount(parents) != 1 || CFArrayGetValueAtIndex(parents, 0) != (const void *)over) {
            printf("HIMenuCopyParents: not the one parent\n");
            failures++;
        }
        if (parents != NULL) CFRelease(parents);
        DisposeMenu(over);
        DisposeMenu(dock);
        MenuRef help = NULL, helpAgain = NULL;
        MenuItemIndex firstHelp = 0;
        if (HMGetHelpMenu(&help, &firstHelp) != noError || help == NULL || firstHelp != 1 || GetMenuID(help) != kHMHelpMenuID
            || GetMenuHandle(kHMHelpMenuID) != help || HMGetHelpMenu(&helpAgain, NULL) != noError || helpAgain != help) {
            printf("HMGetHelpMenu: first item %d\n", firstHelp);
            failures++;
        }
        DeleteMenu(kHMHelpMenuID);
        DragRef dropped = NULL;
        StandardDropLocation place = 0;
        NewDrag(&dropped);
        if (GetStandardDropLocation(dropped, &place) != noError || place != kDragStandardDropLocationUnknown
            || SetStandardDropLocation(dropped, kDragStandardDropLocationTrash) != noError
            || GetStandardDropLocation(dropped, &place) != noError || place != kDragStandardDropLocationTrash) {
            printf("SetStandardDropLocation: %x\n", (unsigned)place);
            failures++;
        }
        // An Apple event sent to this process reaches the handler installed for it, and its answer comes back.
        {
            struct { UInt32 high, low; } self = { 0, 2 };
            AEDesc target = { 0, NULL };
            AppleEvent sent = { 0, NULL }, answer = { 0, NULL }, unhandled = { 0, NULL }, none = { 0, NULL };
            SInt32 carried = 14, answered = 0;
            DescType answerType = 0;
            long answerSize = 0;
            AECreateDesc('psn ', &self, sizeof self, &target);
            AECreateAppleEvent('Test', 'Trpl', &target, -1, 0, &sent);
            AECreateAppleEvent('Test', 'None', &target, -1, 0, &unhandled);
            AEPutParamPtr(&sent, '----', 'long', &carried, sizeof carried);
            OSErr installed = AEInstallEventHandler('Test', 'Trpl', tripleIt, (SRefCon)5, false);
            // kAEWaitReply is 3, kAENormalPriority 0.
            OSErr sentResult = AESend(&sent, &answer, 3, 0, 60, NULL, NULL);
            OSErr read = AEGetParamPtr(&answer, '----', 'long', &answerType, &answered, sizeof answered, &answerSize);
            OSErr nobody = AESend(&unhandled, &none, 3, 0, 60, NULL, NULL);
            // A text service component's events are sent the same way.
            AppleEvent componentAnswer = { 'null', NULL };
            SInt32 componentAnswered = 0;
            int handledBefore = eventsHandled;
            OSErr componentSent = SendAEFromTSMComponent(&sent, &componentAnswer, 3, 0, 60, NULL, NULL);
            AEGetParamPtr(&componentAnswer, '----', 'long', &answerType, &componentAnswered, sizeof componentAnswered, &answerSize);
            if (componentSent != noError || eventsHandled == handledBefore || componentAnswered != 42
                || SendAEFromTSMComponent(&unhandled, NULL, 3, 0, 60, NULL, NULL) != -1708
                || SendAEFromTSMComponent(NULL, NULL, 3, 0, 60, NULL, NULL) != -50) {
                printf("SendAEFromTSMComponent: %d, handled %d, %d\n", componentSent, eventsHandled - handledBefore, (int)componentAnswered);
                failures++;
            }
            eventsHandled = handledBefore;
            AEDisposeDesc(&componentAnswer);
            if (installed != noError || sentResult != noError || eventsHandled != 11 || read != noError || answered != 42 || nobody != -1708) {
                printf("AESend: %d, %d, handled %d, read %d, %d; no handler %d\n", installed, sentResult, eventsHandled, read, (int)answered, nobody);
                failures++;
            }
            AEDisposeDesc(&none);
            AEDisposeDesc(&answer);
            AEDisposeDesc(&unhandled);
            AEDisposeDesc(&sent);
            AEDisposeDesc(&target);
        }
        // A window's palette: the Palette Manager's calls on windows are the shared Graphite library's, and no
        // placeholder of this library's stands in their way.
        {
            extern PaletteHandle NewPalette(short entries, CTabHandle colors, short usage, short tolerance);
            extern void GetEntryColor(PaletteHandle palette, short entry, RGBColor *color);
            Rect paletteBounds = { 60, 60, 120, 160 };
            WindowRef paletteWindow = NULL;
            CreateNewWindow(kDocumentWindowClass, 0, &paletteBounds, &paletteWindow);
            // pmAnimated is 4.
            PaletteHandle colors = NewPalette(2, NULL, 4, 0);
            RGBColor red = { 0xFFFF, 0, 0 }, entry = { 1, 1, 1 };
            PaletteHandle before = GetPalette(paletteWindow);
            SetPalette(paletteWindow, colors, false);
            PaletteHandle after = GetPalette(paletteWindow);
            ActivatePalette(paletteWindow);
            AnimateEntry(paletteWindow, 1, &red);
            if (colors) GetEntryColor(colors, 1, &entry);
            NSetPalette(paletteWindow, NULL, 0);
            if (colors == NULL || before != NULL || after != colors || entry.red != 0xFFFF || entry.green != 0
                || GetPalette(paletteWindow) != NULL) {
                printf("SetPalette: %p, before %p, after %p, entry %x %x\n", (void *)colors, (void *)before, (void *)after, entry.red, entry.green);
                failures++;
            }
            if (colors) DisposePalette(colors);
            DisposeWindow(paletteWindow);
        }
        // A drag holds a pasteboard: the one it was made with, or one of its own.
        {
            extern OSStatus PasteboardCreate(CFStringRef name, PasteboardRef *pasteboard);
            extern OSStatus PasteboardClear(PasteboardRef pasteboard);
            extern OSStatus PasteboardPutItemFlavor(PasteboardRef pasteboard, void *item, CFStringRef flavor, CFDataRef data, UInt32 flags);
            extern OSStatus PasteboardGetItemCount(PasteboardRef pasteboard, ItemCount *count);
            PasteboardRef own = NULL, ownAgain = NULL, senders = NULL, held = NULL;
            DragRef carrying = NULL;
            ItemCount carried = 0;
            CFStringRef flavor = CFStringCreateWithCString(NULL, "org.tunki.test.flavor", kCFStringEncodingUTF8);
            CFDataRef bytes = CFDataCreate(NULL, (const UInt8 *)"abc", 3);
            OSStatus ownResult = GetDragPasteboard(dropped, &own);
            GetDragPasteboard(dropped, &ownAgain);
            PasteboardCreate(NULL, &senders);
            PasteboardClear(senders);
            PasteboardPutItemFlavor(senders, (void *)1, flavor, bytes, 0);
            OSStatus made = NewDragWithPasteboard(senders, &carrying);
            OSStatus got = GetDragPasteboard(carrying, &held);
            // The sender may let go of its own reference; the drag keeps the pasteboard.
            CFRelease(senders);
            OSStatus counted = held ? PasteboardGetItemCount(held, &carried) : -1;
            if (ownResult != noError || own == NULL || own != ownAgain || made != noError || carrying == NULL || got != noError
                || held != senders || own == held || counted != noError || carried != 1
                || NewDragWithPasteboard(NULL, &carrying) == noError || GetDragPasteboard(NULL, &held) == noError) {
                printf("GetDragPasteboard: %d, %d, %d, count %d and %d items\n", (int)ownResult, (int)made, (int)got, (int)counted, (int)carried);
                failures++;
            }
            // The pasteboard's items are the drag's, and the drag's the pasteboard's, for the types with an identifier.
            if (made == noError && held) {
                extern UInt32 PasteboardSynchronize(PasteboardRef pasteboard);
                extern OSStatus PasteboardCopyItemFlavorData(PasteboardRef pasteboard, void *item, CFStringRef flavor, CFDataRef *data);
                CFStringRef textFlavor = CFStringCreateWithCString(NULL, "com.apple.traditional-mac-plain-text", kCFStringEncodingUTF8);
                CFStringRef pictureFlavor = CFStringCreateWithCString(NULL, "com.apple.pict", kCFStringEncodingUTF8);
                CFDataRef words = CFDataCreate(NULL, (const UInt8 *)"drag", 4);
                UInt16 before = 99, after = 0, flavorsOfItem = 0;
                CountDragItems(carrying, &before);
                OSStatus putText = PasteboardPutItemFlavor(held, (void *)1, textFlavor, words, 0);
                CountDragItems(carrying, &after);
                CountDragItemFlavors(carrying, (DragItemRef)1, &flavorsOfItem);
                char dragged[8] = { 0 };
                Size draggedSize = sizeof dragged;
                OSErr gotDragged = GetFlavorData(carrying, (DragItemRef)1, 'TEXT', dragged, &draggedSize, 0);
                // The other way, in two pieces as a sender may give a promise's data.
                OSErr added = AddDragItemFlavor(carrying, (DragItemRef)2, 'PICT', NULL, 0, 0);
                SetDragItemFlavorData(carrying, (DragItemRef)2, 'PICT', "ab", 2, 0);
                SetDragItemFlavorData(carrying, (DragItemRef)2, 'PICT', "cd", 2, 2);
                ItemCount onBoard = 0;
                CFDataRef picture = NULL;
                UInt32 changed = PasteboardSynchronize(held);
                PasteboardGetItemCount(held, &onBoard);
                OSStatus gotPicture = PasteboardCopyItemFlavorData(held, (void *)2, pictureFlavor, &picture);
                if (before != 0 || putText != noError || after != 1 || flavorsOfItem != 1 || gotDragged != noError || draggedSize != 4
                    || memcmp(dragged, "drag", 4) != 0 || added != noError || (changed & 1) == 0 || onBoard != 2 || gotPicture != noError
                    || picture == NULL || CFDataGetLength(picture) != 4 || memcmp(CFDataGetBytePtr(picture), "abcd", 4) != 0) {
                    printf("NewDragWithPasteboard: items %d then %d, %d flavors, text %d of %d bytes; the pasteboard has %d items, picture %d\n",
                           before, after, flavorsOfItem, gotDragged, (int)draggedSize, (int)onBoard, (int)gotPicture);
                    failures++;
                }
                if (picture) CFRelease(picture);
                CFRelease(words);
                CFRelease(pictureFlavor);
                CFRelease(textFlavor);
            }
            if (made == noError) DisposeDrag(carrying);
            CFRelease(bytes);
            CFRelease(flavor);
        }
        // Where the drop landed, as a descriptor: none until one is set, then a copy of it.
        AEDesc landed = { 'long', NULL }, given = { 0, NULL };
        SInt32 landedAt = 1234, landedRead = 0;
        OSErr unset = GetDropLocation(dropped, &landed);
        DescType unsetType = landed.descriptorType;
        AECreateDesc('long', &landedAt, sizeof landedAt, &given);
        OSErr set = SetDropLocation(dropped, &given);
        AEDisposeDesc(&given);
        OSErr got = GetDropLocation(dropped, &landed);
        if (got == noError) AEGetDescData(&landed, &landedRead, sizeof landedRead);
        if (unset != noError || unsetType != 'null' || set != noError || got != noError || landed.descriptorType != 'long' || landedRead != 1234
            || SetDropLocation(dropped, NULL) != parameterError || GetDropLocation(NULL, &landed) == noError) {
            printf("SetDropLocation: %d, type %x; %d, %d, read %d\n", unset, (unsigned)unsetType, set, got, (int)landedRead);
            failures++;
        }
        AEDisposeDesc(&landed);
        DisposeDrag(dropped);
        Rect small = { 0, 0, 10, 10 };
        if (GetStandardDropLocation(dropped, &place) == noError || HIGetScaleFactor() != 1 || GetApplicationScript() != 0
            || ZoomRects(&small, &numberedBounds, 8, kZoomNoAcceleration) != 0 || ZoomRects(NULL, &small, 8, kZoomNoAcceleration) == 0) {
            printf("HIGetScaleFactor and the calls beside it: wrong answers\n");
            failures++;
        }
        KeyScript(0);
    }
    {
        // Standard sheets: closed by a key and by a call, each telling the
        // parent's target.
        Rect overBounds = { 80, 80, 380, 580 };
        WindowRef over = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &overBounds, &over);
        ShowWindow(over);
        EventTypeSpec commands = { kEventClassCommand, kEventCommandProcess };
        InstallEventHandler(GetWindowEventTarget(over), NewEventHandlerUPP(SheetClosed), 1, &commands, NULL, NULL);
        AlertStdCFStringAlertParamRec asked;
        GetStandardAlertDefaultParams(&asked, kStdCFStringAlertVersionOne);
        asked.cancelText = (CFStringRef)kAlertDefaultCancelText;
        asked.cancelButton = kAlertStdAlertCancelButton;
        DialogRef ask = NULL;
        ControlRef cancel = NULL;
        UInt32 cancelCommand = 0;
        WindowClass askClass = 0;
        OSStatus askMade = CreateStandardSheet(kAlertCautionAlert, CFSTR("Save?"), CFSTR("Changes are lost."), &asked,
                                               GetWindowEventTarget(over), &ask);
        if (askMade != noError || ask == NULL || IsWindowVisible(GetDialogWindow(ask))
            || GetWindowClass(GetDialogWindow(ask), &askClass) != noError || askClass != kSheetWindowClass
            || GetDialogItemAsControl(ask, kAlertStdAlertCancelButton, &cancel) != 0
            || GetControlCommandID(cancel, &cancelCommand) != noError || cancelCommand != kHICommandCancel) {
            printf("CreateStandardSheet: %d, class %d, cancel's command %x\n", (int)askMade, (int)askClass, (unsigned)cancelCommand);
            failures++;
        }
        OSStatus askShown = ShowSheetWindow(GetDialogWindow(ask), over);
        EventRef escape = NULL;
        char escapeCharacter = 0x1B;
        CreateEvent(NULL, kEventClassKeyboard, kEventRawKeyDown, 0, 0, &escape);
        SetEventParameter(escape, kEventParamKeyMacCharCodes, 'TEXT', 1, &escapeCharacter);
        SendEventToEventTarget(escape, GetUserFocusEventTarget());
        ReleaseEvent(escape);
        if (askShown != noError || sheetCommands != 1 || sheetCommand != kHICommandCancel || GetDialogFromWindow((WindowRef)ask) != NULL) {
            printf("CreateStandardSheet: shown %d, Escape sent %d commands, %x last\n", (int)askShown, sheetCommands, (unsigned)sheetCommand);
            failures++;
        }
        // One to be used again, closed with a command and without.
        asked.flags = kStdAlertDoNotDisposeSheet;
        CreateStandardSheet(kAlertNoteAlert, CFSTR("Again?"), NULL, &asked, GetWindowEventTarget(over), &ask);
        ShowSheetWindow(GetDialogWindow(ask), over);
        OSStatus againClosed = CloseStandardSheet(ask, kHICommandOther);
        if (againClosed != noError || sheetCommands != 2 || sheetCommand != kHICommandOther
            || GetDialogFromWindow((WindowRef)ask) != ask || IsWindowVisible(GetDialogWindow(ask))
            || ShowSheetWindow(GetDialogWindow(ask), over) != noError || CloseStandardSheet(ask, 0) != noError || sheetCommands != 2
            || CloseStandardSheet((DialogRef)over, 0) == noError) {
            printf("CloseStandardSheet: %d, %d commands, %x last\n", (int)againClosed, sheetCommands, (unsigned)sheetCommand);
            failures++;
        }
        // Its message made longer, it grows and its buttons move down.
        Str255 longer;
        longer[0] = 250;
        for (int at = 1; at <= 250; at++) longer[at] = at % 6 ? 'w' : ' ';
        DialogItemType itemKind;
        Handle itemHandle = NULL;
        Rect okBefore = {0}, okAfter = {0}, askBefore = {0}, askAfter = {0};
        GetDialogItem(ask, 1, &itemKind, &itemHandle, &okBefore);
        GetWindowBounds(GetDialogWindow(ask), kWindowContentRgn, &askBefore);
        GetDialogItem(ask, 4, &itemKind, &itemHandle, &okAfter);
        SetDialogItemText(itemHandle, longer);
        OSErr sized = AutoSizeDialog(ask);
        GetDialogItem(ask, 1, &itemKind, &itemHandle, &okAfter);
        GetWindowBounds(GetDialogWindow(ask), kWindowContentRgn, &askAfter);
        if (sized != 0 || okAfter.top <= okBefore.top || okAfter.top - okBefore.top != askAfter.bottom - askBefore.bottom
            || AutoSizeDialog((DialogRef)over) == 0) {
            printf("AutoSizeDialog: %d, button from %d to %d, dialog from %d to %d\n", sized, okBefore.top, okAfter.top,
                   askBefore.bottom, askAfter.bottom);
            failures++;
        }
        DisposeDialog(ask);
        SetDialogFont(4);
        CreateStandardAlert(kAlertNoteAlert, CFSTR("Font"), NULL, NULL, &ask);
        SetDialogFont(0);
        if (GetPortTextFont(GetDialogPort(ask)) != 4) {
            printf("SetDialogFont: port's font %d\n", GetPortTextFont(GetDialogPort(ask)));
            failures++;
        }
        DisposeDialog(ask);
        DisposeWindow(over);
    }
    {
        // The standard Window menu: the windows that ask to be in it, and its
        // commands.
        Rect firstBounds = { 60, 60, 160, 260 }, secondBounds = { 90, 90, 190, 290 };
        WindowRef first = NULL, second = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowInWindowMenuAttribute, &firstBounds, &first);
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowInWindowMenuAttribute, &secondBounds, &second);
        SetWindowTitleWithCFString(first, CFSTR("AAA"));
        SetWindowTitleWithCFString(second, CFSTR("BBB"));
        ShowWindow(first);
        ShowWindow(second);
        SelectWindow(second);
        InstallStandardEventHandler(GetApplicationEventTarget());
        MenuRef windowMenu = NULL, foundMenu = NULL;
        MenuItemIndex listStart = 0, listEnd = 0, firstListed = 0;
        OSStatus menuMade = CreateStandardWindowMenu(0, &windowMenu);
        GetIndMenuItemWithCommandID(windowMenu, kHICommandWindowListSeparator, 1, &foundMenu, &listStart);
        GetIndMenuItemWithCommandID(windowMenu, kHICommandWindowListTerminator, 1, &foundMenu, &listEnd);
        WindowRef listed = NULL;
        for (MenuItemIndex at = listStart + 1; at < listEnd; at++) {
            if (GetMenuItemProperty(windowMenu, at, kHIWindowMenuCreator, kHIWindowMenuWindowTag, sizeof listed, NULL, &listed) == noError
                && listed == first) firstListed = at;
        }
        if (menuMade != noError || CountMenuItemsWithCommandID(windowMenu, kHICommandMinimizeWindow) != 1 || listStart == 0
            || listEnd <= listStart + 2 || firstListed == 0) {
            printf("CreateStandardWindowMenu: %d, list from %d to %d, a window at %d\n", (int)menuMade, listStart, listEnd, firstListed);
            failures++;
        }
        HICommand chosen;
        memset(&chosen, 0, sizeof chosen);
        chosen.attributes = kHICommandFromMenu;
        chosen.commandID = kHICommandSelectWindow;
        chosen.menu.menuRef = windowMenu;
        chosen.menu.menuItemIndex = firstListed;
        EventRef choose = NULL;
        CreateEvent(NULL, kEventClassCommand, kEventCommandProcess, 0, 0, &choose);
        SetEventParameter(choose, kEventParamDirectObject, typeHICommand, sizeof chosen, &chosen);
        OSStatus selected = SendEventToEventTarget(choose, GetUserFocusEventTarget());
        Boolean isFirstActive = ActiveNonFloatingWindow() == first;
        chosen.attributes = 0;
        chosen.commandID = kHICommandMinimizeWindow;
        SetEventParameter(choose, kEventParamDirectObject, typeHICommand, sizeof chosen, &chosen);
        OSStatus minimized = SendEventToEventTarget(choose, GetUserFocusEventTarget());
        ReleaseEvent(choose);
        if (selected != noError || !isFirstActive || minimized != noError || !IsWindowCollapsed(first)) {
            printf("CreateStandardWindowMenu: selecting %d, active %d, minimizing %d, collapsed %d\n", (int)selected, isFirstActive,
                   (int)minimized, IsWindowCollapsed(first));
            failures++;
        }
        DisposeWindow(first);
        DisposeWindow(second);
        DisposeMenu(windowMenu);
        // A notification's response comes from the event loop.
        NMRec request;
        memset(&request, 0, sizeof request);
        OSErr untyped = NMInstall(&request);
        request.qType = 8;
        request.nmResp = NewNMUPP(NoteNotified);
        OSErr installed = NMInstall(&request);
        Boolean early = notified != NULL;
        RunCurrentEventLoop(0.05);
        if (untyped == 0 || installed != 0 || early || notified != &request || NMRemove(&request) != 0 || NMRemove(&request) == 0) {
            printf("NMInstall: %d without a type, then %d; early %d, told %d\n", untyped, installed, early, notified == &request);
            failures++;
        }
    }
    {
        // A text view in a scroll view.
        Rect textContent = { 80, 80, 380, 480 };
        WindowRef textWindow = NULL;
        ControlRef textRoot = NULL;
        HIViewRef textScroll = NULL, textView = NULL, badView = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &textContent, &textWindow);
        GetRootControl(textWindow, &textRoot);
        ShowWindow(textWindow);
        ControlKind textKind = { 0, 0 };
        OSStatus withOption = HITextViewCreate(NULL, 1, 0, &badView), textMade = HITextViewCreate(NULL, 0, 0, &textView);
        GetControlKind(textView, &textKind);
        TXNObject textObject = HITextViewGetTXNObject(textView);
        if (withOption == noError || textMade != noError || textKind.kind != kControlKindHITextView || HIViewIsVisible(textView)
            || textObject == NULL || HITextViewGetTXNObject(textRoot) != NULL) {
            printf("HITextViewCreate: %d, with an option %d\n", (int)textMade, (int)withOption);
            failures++;
        }
        HIScrollViewCreate(kHIScrollViewOptionsVertScroll, &textScroll);
        HIRect textFrame = { { 10, 20 }, { 200, 100 } }, textBounds = { { 0, 0 }, { 0, 0 } };
        HIViewSetFrame(textScroll, &textFrame);
        HIViewAddSubview(textScroll, textView);
        HIViewAddSubview(textRoot, textScroll);
        HIViewSetVisible(textView, true);
        HIViewSetVisible(textScroll, true);
        // Forty lines, which are more than there is room for.
        CFMutableStringRef lines = CFStringCreateMutable(NULL, 0);
        for (int line = 0; line < 40; line++) CFStringAppend(lines, CFSTR("MMMM\r"));
        OSStatus textSet = SetControlData(textView, 0, kControlEditTextCFStringTag, sizeof lines, &lines);
        CFRelease(lines);
        UInt32 characters = 0;
        GetControlData(textView, 0, kControlEditTextCharCount, sizeof characters, &characters, NULL);
        HIScrollViewNavigate(textScroll, kHIScrollViewScrollToTop);
        TXNGetHIRect(textObject, 1, &textBounds);
        float textTop = textBounds.origin.y;
        Boolean goesDown = HIScrollViewCanNavigate(textScroll, kHIScrollViewPageDown);
        HIScrollViewNavigate(textScroll, kHIScrollViewPageDown);
        TXNGetHIRect(textObject, 1, &textBounds);
        extern void GetCPixel(short h, short v, RGBColor *color);
        int darkInside = 0, darkOutside = 0;
        GrafPtr beforeText = NULL;
        GetPort(&beforeText);
        SetPortWindowPort(textWindow);
        for (short v = 0; v < 200; v++) {
            for (short h = 0; h < 200; h++) {
                RGBColor pixel = { 0xFFFF, 0xFFFF, 0xFFFF };
                GetCPixel(h, v, &pixel);
                if (pixel.red < 0x4000 && pixel.green < 0x4000) {
                    if (v >= 20 && v < 120 && h >= 10) darkInside++; else darkOutside++;
                }
            }
        }
        SetPort(beforeText);
        if (textSet != noError || characters != 200 || !goesDown || textBounds.origin.y >= textTop || darkInside == 0 || darkOutside != 0) {
            printf("HITextView: set %d, %d characters, down %d from %g to %g, %d dark pixels inside and %d outside\n", (int)textSet, (int)characters,
                   goesDown, textTop, textBounds.origin.y, darkInside, darkOutside);
            failures++;
        }
        // Text typed over a selection, which is accepted as the focus goes.
        const EventTypeSpec acceptedText = { kEventClassTextField, kEventTextAccepted };
        InstallEventHandler(GetControlEventTarget(textView), NoteAcceptedText, 1, &acceptedText, NULL, NULL);
        CFStringRef shortText = CFSTR("one two"), inserted = CFSTR("six"), textNow = NULL;
        SetControlData(textView, 0, kControlEditTextCFStringTag, sizeof shortText, &shortText);
        ControlEditTextSelectionRec chosenText = { 0, 3 }, selectionNow = { -1, -1 };
        SetControlData(textView, 0, kControlEditTextSelectionTag, sizeof chosenText, &chosenText);
        OSErr textInserted = SetControlData(textView, 0, kControlEditTextInsertCFStringRefTag, sizeof inserted, &inserted);
        OSErr textFocused = SetKeyboardFocus(textWindow, textView, kControlEditTextPart);
        ControlPartCode typedPart = HandleControlKey(textView, 0, '!', 0), commandPart = HandleControlKey(textView, 0, 'a', cmdKey);
        GetControlData(textView, 0, kControlEditTextSelectionTag, sizeof selectionNow, &selectionNow, NULL);
        textNow = HIViewCopyText(textView);
        int acceptedBefore = textsAccepted;
        ClearKeyboardFocus(textWindow);
        if (textInserted != 0 || textFocused != 0 || typedPart != kControlEditTextPart || commandPart != 0 || textNow == NULL
            || CFStringCompare(textNow, CFSTR("six! two"), 0) != 0 || selectionNow.selStart != 4 || selectionNow.selEnd != 4
            || acceptedBefore != 0 || textsAccepted != 1) {
            printf("HITextView: inserted %d, focus %d, parts %d and %d, selection %d to %d, accepted %d then %d, %ld long\n", textInserted, textFocused,
                   typedPart, commandPart, selectionNow.selStart, selectionNow.selEnd, acceptedBefore, textsAccepted,
                   textNow ? (long)CFStringGetLength(textNow) : -1L);
            failures++;
        }
        if (textNow) CFRelease(textNow);
        // Any object stands in for a color: there are no CGColors here.
        CGColorRef color = (CGColorRef)CFStringCreateMutable(NULL, 0), colorNow = NULL, noColor = color;
        OSStatus colorSet = HITextViewSetBackgroundColor(textView, color);
        HITextViewCopyBackgroundColor(textView, &colorNow);
        HITextViewSetBackgroundColor(textView, NULL);
        HITextViewCopyBackgroundColor(textView, &noColor);
        if (colorSet != noError || colorNow != color || noColor != NULL || HITextViewSetBackgroundColor(textRoot, NULL) == noError) {
            printf("HITextViewSetBackgroundColor: %d\n", (int)colorSet);
            failures++;
        }
        CFRelease(color);
        if (colorNow) CFRelease(colorNow);
        // Where the mouse button came up in a view, and an event of the program's.
        const EventTypeSpec mouseKinds[] = { { kEventClassMouse, kEventMouseDown }, { kEventClassMouse, kEventMouseUp }, { kEventClassMouse, kEventMouseMoved },
                                             { kEventClassMouse, kEventMouseDragged }, { kEventClassKeyboard, kEventRawKeyModifiersChanged } };
        FlushEventsMatchingListFromQueue(GetMainEventQueue(), 5, mouseKinds);
        EventRef released = NULL, own = NULL, ended = NULL;
        const HIPoint releasedAt = { 80 + 10 + 7, 80 + 20 + 9 };
        CreateEvent(NULL, kEventClassMouse, kEventMouseUp, 0, 0, &released);
        SetEventParameter(released, kEventParamMouseLocation, typeHIPoint, sizeof releasedAt, &releasedAt);
        PostEventToQueue(GetMainEventQueue(), released, kEventPriorityStandard);
        HIPoint releasedIn = { -1, -1 };
        MouseTrackingResult released2 = 0, ownResult = 0, late = 0;
        OSStatus tracked = HIViewTrackMouseLocation(textScroll, 0, 1, 0, NULL, &releasedIn, NULL, &ended, &released2);
        Boolean gaveEvent = ended != NULL && GetEventKind(ended) == kEventMouseUp;
        if (ended) ReleaseEvent(ended);
        ReleaseEvent(released);
        EventTypeSpec ownKind = { 'Load', 7 };
        CreateEvent(NULL, 'Load', 7, 0, 0, &own);
        PostEventToQueue(GetMainEventQueue(), own, kEventPriorityStandard);
        ReleaseEvent(own);
        HIViewTrackMouseLocation(textScroll, 0, 1, 1, &ownKind, &textFrame.origin, NULL, NULL, &ownResult);
        ended = (EventRef)textWindow;
        HIViewTrackMouseLocation(textScroll, 0, 0, 0, NULL, &textFrame.origin, NULL, &ended, &late);
        if (tracked != noError || released2 != kMouseTrackingMouseUp || !gaveEvent || releasedIn.x != 7 || releasedIn.y != 9
            || ownResult != kMouseTrackingClientEvent || late != kMouseTrackingTimedOut || ended != NULL
            || HIViewTrackMouseLocation(NULL, 0, 0, 0, NULL, &releasedIn, NULL, NULL, &late) != -30599) {
            printf("HIViewTrackMouseLocation: %d, %d at %g, %g; then %d and %d\n", (int)tracked, released2, releasedIn.x, releasedIn.y, ownResult, late);
            failures++;
        }
        DisposeWindow(textWindow);
    }
    {
        // MLTE's named groups, files, data, drops, window sizes and text boxes.
        _Static_assert(sizeof(TXNTextBoxOptionsData) == 20, "TXNTextBoxOptionsData");
        Rect styledContent = { 80, 80, 280, 360 };
        WindowRef styledWindow = NULL;
        TXNObject styled = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &styledContent, &styledWindow);
        ShowWindow(styledWindow);
        TXNCreateObject(NULL, 0, &styled);
        TXNAttachObjectToWindowRef(styled, styledWindow);
        // A named group is undone, done again and counted by its name.
        CFStringRef groupName = CFSTR("Add Line"), undoName = NULL, redoName = NULL, plainName = groupName;
        ItemCount groupCount = 9, clearedCount = 9;
        EventRecord letter = { keyDown, 'a', 0, { 0, 0 }, 0 };
        TXNFocus(styled, true);
        TXNKeyDown(styled, &letter);
        Boolean plainUndo = TXNCanUndoAction(styled, &plainName), nothingToRedo = TXNCanRedoAction(styled, &redoName);
        TXNBeginActionGroup(styled, groupName);
        TXNKeyDown(styled, &letter);
        TXNEndActionGroup(styled);
        Boolean groupUndo = TXNCanUndoAction(styled, &undoName);
        TXNGetCountForActionType(styled, groupName, &groupCount);
        TXNUndo(styled);
        Boolean groupRedo = TXNCanRedoAction(styled, &redoName);
        TXNClearCountForActionType(styled, groupName);
        TXNGetCountForActionType(styled, groupName, &clearedCount);
        if (!plainUndo || plainName != NULL || nothingToRedo || !groupUndo || undoName == NULL || CFStringCompare(undoName, groupName, 0) != 0
            || !groupRedo || redoName == NULL || CFStringCompare(redoName, groupName, 0) != 0 || groupCount != 1 || clearedCount != 0
            || TXNGetCountForActionType(styled, NULL, &groupCount) == noError || TXNSetActionNameMapper(styled, NULL, NULL) != noError
            || TXNSetContextualMenuSetup(styled, NULL, NULL) != noError) {
            printf("TXNCanUndoAction: undo %d and %d, redo %d and %d, %lu then %lu groups\n", plainUndo, groupUndo, nothingToRedo, groupRedo,
                   (unsigned long)groupCount, (unsigned long)clearedCount);
            failures++;
        }
        if (undoName) CFRelease(undoName);
        if (redoName) CFRelease(redoName);
        // A file of text, read, changed and read again.
        char path[] = "/tmp/hitoolbox-load32-text.txt", richPath[] = "/tmp/hitoolbox-load32-text.rtf";
        FILE *file = fopen(path, "wb");
        fputs("from a file", file);
        fclose(file);
        file = fopen(richPath, "wb");
        fputs("{\\rtf1 rich}", file);
        fclose(file);
        CFURLRef textURL = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *)path, strlen(path), false);
        CFURLRef richURL = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *)richPath, strlen(richPath), false);
        CFDictionaryRef attributes = (CFDictionaryRef)textURL;
        CFDataRef flat = NULL, noFlat = NULL;
        OSStatus fileSet = TXNSetDataFromCFURLRef(styled, textURL, kTXNStartOffset, kTXNEndOffset);
        OSStatus fileAdded = TXNReadFromCFURL(styled, kTXNEndOffset, kTXNEndOffset, NULL, textURL, &attributes);
        ByteCount doubled = TXNDataSize(styled);
        OSStatus reverted = TXNRevert(styled);
        OSStatus flattened = TXNFlattenObjectToCFDataRef(styled, kTXNTextData, &flat);
        OSStatus richSet = TXNSetDataFromCFURLRef(styled, richURL, kTXNStartOffset, kTXNEndOffset);
        remove(richPath);
        OSStatus goneSet = TXNSetDataFromCFURLRef(styled, richURL, kTXNStartOffset, kTXNEndOffset);
        remove(path);
        if (fileSet != noError || fileAdded != noError || attributes != NULL || doubled != 44 || reverted != noError || flattened != noError
            || flat == NULL || CFDataGetLength(flat) != 11 || memcmp(CFDataGetBytePtr(flat), "from a file", 11) != 0 || richSet != -22015
            || goneSet != -43 || TXNFlattenObjectToCFDataRef(styled, 'PICT', &noFlat) != -22015 || noFlat != NULL) {
            printf("TXNSetDataFromCFURLRef: %d, %d, %d; %lu bytes; %d; %d, %d\n", (int)fileSet, (int)fileAdded, (int)reverted,
                   (unsigned long)doubled, (int)flattened, (int)richSet, (int)goneSet);
            failures++;
        }
        if (flat) CFRelease(flat);
        CFRelease(textURL);
        CFRelease(richURL);
        // Text dropped at the start, one step to undo; a drag without text is refused.
        DragRef textDrag = NULL, pictureDrag = NULL;
        Point dropAt = { 80 + 3, 80 + 1 };
        TXNFrameID anyFrame = 0;
        NewDrag(&textDrag);
        NewDrag(&pictureDrag);
        AddDragItemFlavor(textDrag, (DragItemRef)1, 'TEXT', "news ", 5, 0);
        AddDragItemFlavor(pictureDrag, (DragItemRef)1, 'PICT', "x", 1, 0);
        // No handler takes these, but they leave the drags' mouse there.
        EventRecord dropDown = { mouseDown, 0, 0, dropAt, 0 };
        Point mouseAt = { 0, 0 };
        TrackDrag(textDrag, &dropDown, NULL);
        TrackDrag(pictureDrag, &dropDown, NULL);
        OSErr mousePlaced = GetDragMouse(textDrag, &mouseAt, NULL);
        OSErr tracked = TXNDragTracker(styled, anyFrame, kDragTrackingInWindow, styledWindow, textDrag, false);
        OSErr refused = TXNDragTracker(styled, anyFrame, kDragTrackingInWindow, styledWindow, pictureDrag, false);
        OSErr received = TXNDragReceiver(styled, anyFrame, styledWindow, textDrag, false);
        ByteCount withDrop = TXNDataSize(styled);
        TXNActionKey dropKey = 0;
        TXNCanUndo(styled, &dropKey);
        if (mousePlaced != 0 || mouseAt.h != dropAt.h || mouseAt.v != dropAt.v || tracked != 0 || refused != -1857 || received != 0 || withDrop != 32 || dropKey != kTXNDropAction
            || TXNDragReceiver(styled, anyFrame, styledWindow, pictureDrag, false) != -1857) {
            printf("TXNDragReceiver: %d; tracker %d and %d; %d; %lu bytes; action %u\n", mousePlaced, tracked, refused, received,
                   (unsigned long)withDrop, (unsigned)dropKey);
            failures++;
        }
        DisposeDrag(textDrag);
        DisposeDrag(pictureDrag);
        // The window grown by 20 down and 40 right, then zoomed, the object with it.
        const EventTypeSpec mouseEvents[] = { { kEventClassMouse, kEventMouseDown }, { kEventClassMouse, kEventMouseUp },
                                              { kEventClassMouse, kEventMouseMoved }, { kEventClassMouse, kEventMouseDragged } };
        FlushEventsMatchingListFromQueue(GetMainEventQueue(), 4, mouseEvents);
        EventRef letGo = NULL;
        const HIPoint letGoAt = { 400, 300 };
        CreateEvent(NULL, kEventClassMouse, kEventMouseUp, 0, 0, &letGo);
        SetEventParameter(letGo, kEventParamMouseLocation, typeHIPoint, sizeof letGoAt, &letGoAt);
        PostEventToQueue(GetMainEventQueue(), letGo, kEventPriorityStandard);
        ReleaseEvent(letGo);
        EventRecord inGrowBox = { mouseDown, 0, 0, { 280, 360 }, 0 };
        Rect grownPort = { 0, 0, 0, 0 }, grownView = { 0, 0, 0, 0 }, zoomedPort = { 0, 0, 0, 0 }, zoomedView = { 0, 0, 0, 0 };
        TXNGrowWindow(styled, &inGrowBox);
        GetWindowPortBounds(styledWindow, &grownPort);
        TXNGetViewRect(styled, &grownView);
        TXNZoomWindow(styled, inZoomOut);
        GetWindowPortBounds(styledWindow, &zoomedPort);
        TXNGetViewRect(styled, &zoomedView);
        if (grownPort.right - grownPort.left != 320 || grownPort.bottom - grownPort.top != 220 || memcmp(&grownPort, &grownView, sizeof grownPort) != 0
            || memcmp(&zoomedPort, &zoomedView, sizeof zoomedPort) != 0 || memcmp(&zoomedPort, &grownPort, sizeof zoomedPort) == 0) {
            printf("TXNGrowWindow: %d by %d, view %d by %d; zoomed %d by %d, view %d by %d\n", grownPort.right, grownPort.bottom, grownView.right,
                   grownView.bottom, zoomedPort.right, zoomedPort.bottom, zoomedView.right, zoomedView.bottom);
            failures++;
        }
        TXNDeleteObject(styled);
        failures += testTextFiles(styledWindow);
        failures += testTranslation();
        // Text boxes: measured alone, drawn, flush right and refused.
        GrafPtr beforeBox = NULL;
        GetPort(&beforeBox);
        SetPortWindowPort(styledWindow);
        const UniChar words[] = { 'M', 'M', 'M', ' ', 'M', 'M', 'M' };
        Rect measured = { 10, 10, 40, 200 }, narrow = { 10, 10, 200, 40 }, rightBox = { 10, 10, 40, 200 }, kept = { 10, 10, 40, 200 };
        TXNTextBoxOptionsData boxOptions = { kTXNDontDrawTextMask, 0, 0, 0, NULL };
        extern void GetCPixel(short h, short v, RGBColor *color);
        OSStatus boxMeasured = TXNDrawUnicodeTextBox(words, 7, &measured, NULL, &boxOptions);
        OSStatus boxWrapped = TXNDrawUnicodeTextBox(words, 7, &narrow, NULL, &boxOptions);
        boxOptions.optionTags = kTXNDontDrawTextMask | kTXNSetFlushnessMask;
        boxOptions.flushness = 0x40000000;
        OSStatus boxRight = TXNDrawCFStringTextBox(CFSTR("MMM MMM"), &rightBox, NULL, &boxOptions);
        boxOptions.optionTags = kTXNRotateTextMask;
        OSStatus boxTurned = TXNDrawCFStringTextBox(CFSTR("MMM"), &kept, NULL, &boxOptions);
        boxOptions.optionTags = kTXNDontUpdateBoxRectMask;
        EraseRect(&kept);
        OSStatus boxDrawn = TXNDrawCFStringTextBox(CFSTR("MMM MMM"), &kept, NULL, &boxOptions);
        int boxInk = 0;
        for (short v = kept.top; v < kept.bottom; v++) {
            for (short h = kept.left; h < kept.right; h++) {
                RGBColor pixel = { 0xFFFF, 0xFFFF, 0xFFFF };
                GetCPixel(h, v, &pixel);
                if (pixel.red < 0x4000) boxInk++;
            }
        }
        SetPort(beforeBox);
        if (boxMeasured != noError || boxWrapped != noError || boxRight != noError || boxTurned != -22019 || boxDrawn != noError || boxInk == 0
            || measured.left != 10 || measured.right <= 10 || measured.right >= 200 || narrow.bottom - 10 != 2 * (measured.bottom - 10)
            || rightBox.right != 200 || rightBox.right - rightBox.left != measured.right - measured.left || kept.right != 200 || kept.bottom != 40) {
            printf("TXNDrawUnicodeTextBox: %d by %d, narrow %d by %d, right %d to %d, turned %d, %d dark pixels\n", measured.right, measured.bottom,
                   narrow.right, narrow.bottom, rightBox.left, rightBox.right, (int)boxTurned, boxInk);
            failures++;
        }
        DisposeWindow(styledWindow);
        // A string's first run in Mac OS Roman, cut to the room there is.
        const UniChar mixed[] = { 'c', 'a', 'f', 0xE9, 0x65E5 };
        CFStringRef mixedText = CFStringCreateWithCharacters(NULL, mixed, 5);
        UInt8 romanText[8] = { 0 };
        ByteCount romanLength = 0, cutLength = 0;
        TextEncoding romanEncoding = 77;
        OSStatus converted = GetTextAndEncodingFromCFString(mixedText, romanText, sizeof romanText, &romanLength, &romanEncoding);
        OSStatus cut = GetTextAndEncodingFromCFString(mixedText, romanText, 2, &cutLength, &romanEncoding);
        if (converted != noError || cut != noError || romanLength != 4 || romanText[3] != 0x8E || cutLength != 2 || romanEncoding != 0) {
            printf("GetTextAndEncodingFromCFString: %lu and %lu bytes, encoding %u\n", (unsigned long)romanLength, (unsigned long)cutLength,
                   (unsigned)romanEncoding);
            failures++;
        }
        CFRelease(mixedText);
    }
    {
        // An archive of plain values, written, read and refused.
        HIArchiveRef written = NULL, read = NULL;
        CFDataRef archivedData = NULL, notData = NULL;
        double half = 0.5, halfNow = 0;
        SInt32 answer = 42;
        SInt16 answerNow = 0;
        Boolean yesNow = false;
        CFTypeRef textBack = NULL, nothing = NULL;
        // Not a CFSTR, which holds ASCII only, and not that on ppc.
        const UniChar cafe[] = { 'c', 'a', 'f', 0xE9 };
        CFStringRef cafeText = CFStringCreateWithCharacters(NULL, cafe, 4);
        OSStatus begun = HIArchiveCreateForEncoding(&written);
        OSStatus yesPut = HIArchiveEncodeBoolean(written, CFSTR("Yes"), true);
        OSStatus numberPut = HIArchiveEncodeNumber(written, CFSTR("Answer"), kCFNumberSInt32Type, &answer);
        OSStatus halfPut = HIArchiveEncodeNumber(written, CFSTR("Half"), kCFNumberDoubleType, &half);
        OSStatus textPut = HIArchiveEncodeCFType(written, CFSTR("Text"), cafeText);
        OSStatus wrongWay = HIArchiveDecodeBoolean(written, CFSTR("Yes"), &yesNow);
        OSStatus written2 = HIArchiveCopyEncodedData(written, &archivedData);
        OSStatus tooLate = HIArchiveEncodeBoolean(written, CFSTR("No"), false);
        OSStatus opened = HIArchiveCreateForDecoding(archivedData, 0, &read);
        OSStatus yesGot = HIArchiveDecodeBoolean(read, CFSTR("Yes"), &yesNow);
        OSStatus numberGot = HIArchiveDecodeNumber(read, CFSTR("Answer"), kCFNumberSInt16Type, &answerNow);
        OSStatus halfGot = HIArchiveDecodeNumber(read, CFSTR("Half"), kCFNumberDoubleType, &halfNow);
        OSStatus textGot = HIArchiveCopyDecodedCFType(read, CFSTR("Text"), &textBack);
        OSStatus missing = HIArchiveCopyDecodedCFType(read, CFSTR("Other"), &nothing);
        if (begun != noError || yesPut != noError || numberPut != noError || halfPut != noError || textPut != noError || wrongWay != -6780
            || written2 != noError || archivedData == NULL || CFDataGetLength(archivedData) < 8
            || memcmp(CFDataGetBytePtr(archivedData), "bplist00", 8) != 0 || tooLate != -6782 || opened != noError || yesGot != noError || !yesNow
            || numberGot != noError || answerNow != 42 || halfGot != noError || halfNow != 0.5 || textGot != noError || textBack == NULL
            || CFStringCompare(textBack, cafeText, 0) != 0 || missing != -6781 || nothing != NULL
            || HIArchiveEncodeBoolean(read, CFSTR("Yes"), true) != -6780 || HIArchiveCopyEncodedData(read, &notData) != -6780
            || CFGetTypeID(read) != HIArchiveGetTypeID()) {
            printf("HIArchive: put %d, %d, %d, %d; %d; %d, %d; opened %d, got %d, %d, %d, %d; missing %d\n", (int)yesPut, (int)numberPut, (int)halfPut,
                   (int)textPut, (int)wrongWay, (int)written2, (int)tooLate, (int)opened, (int)yesGot, (int)numberGot, (int)halfGot, (int)textGot,
                   (int)missing);
            failures++;
        }
        if (textBack) CFRelease(textBack);
        CFRelease(cafeText);
        if (archivedData) CFRelease(archivedData);
        CFRelease(written);
        if (read) CFRelease(read);
        CFDataRef junk = CFDataCreate(NULL, (const UInt8 *)"junk", 4);
        read = NULL;
        if (HIArchiveCreateForDecoding(junk, 0, &read) == noError || read != NULL) {
            printf("HIArchiveCreateForDecoding: took data that isn't an archive\n");
            failures++;
        }
        CFRelease(junk);
        // Two objects that share a partner, which is one object again.
        const EventTypeSpec archivedKinds[] = {
            { kEventClassHIObject, kEventHIObjectConstruct }, { kEventClassHIObject, kEventHIObjectInitialize },
            { kEventClassHIObject, kEventHIObjectDestruct }, { kEventClassHIObject, kEventHIObjectEncode },
            { kEventClassHIObject, kEventHIObjectCreatedFromArchive } };
        CFStringRef archivedClass = CFStringCreateWithCString(NULL, "com.example.archived", kCFStringEncodingUTF8);
        CFStringRef laterClass = CFStringCreateWithCString(NULL, "com.example.later", kCFStringEncodingUTF8);
        HIObjectRef one = NULL, two = NULL, shared = NULL, oneBack = NULL, twoBack = NULL, ignored = NULL;
        HIObjectClassRef archivedClassRef = NULL;
        HIObjectRegisterSubclass(archivedClass, NULL, 0, ArchivedHandler, 5, archivedKinds, NULL, &archivedClassRef);
        HIObjectCreate(archivedClass, NULL, &one);
        HIObjectCreate(archivedClass, NULL, &two);
        HIObjectCreate(archivedClass, NULL, &shared);
        HIObjectCreate(archivedClass, NULL, &ignored);
        HIObjectSetArchivingIgnored(ignored, true);
        Archived *first = HIObjectDynamicCast(one, archivedClass), *second = HIObjectDynamicCast(two, archivedClass);
        first->number = 1;
        second->number = 2;
        ((Archived *)HIObjectDynamicCast(shared, archivedClass))->number = 3;
        first->partner = second->partner = shared;
        CFRetain(shared);
        // The second is archived as a class this program doesn't have.
        const void *customKeys[] = { kHIObjectCustomDataClassIDKey, kHIObjectCustomDataSuperClassIDKey };
        const void *customValues[] = { laterClass, archivedClass };
        CFDictionaryRef custom = CFDictionaryCreate(NULL, customKeys, customValues, 2, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        CFDictionaryRef customNow = NULL, customBack = NULL;
        OSStatus customSet = HIObjectSetCustomArchiveData(two, custom);
        HIObjectCopyCustomArchiveData(two, &customNow);
        HIArchiveCreateForEncoding(&written);
        OSStatus onePut = HIArchiveEncodeCFType(written, CFSTR("One"), one), twoPut = HIArchiveEncodeCFType(written, CFSTR("Two"), two);
        OSStatus ignoredPut = HIArchiveEncodeCFType(written, CFSTR("Ignored"), ignored);
        HIArchiveCopyEncodedData(written, &archivedData);
        CFRelease(written);
        HIArchiveCreateForDecoding(archivedData, 0, &read);
        OSStatus unknownClass = HIArchiveCopyDecodedCFType(read, CFSTR("Two"), (CFTypeRef *)&twoBack);
        CFRelease(read);
        archivesRead = archivesCreated = 0;
        HIArchiveCreateForDecoding(archivedData, kHIArchiveDecodeSuperclassForUnregisteredObjects | kHIArchiveDecodingForEditor, &read);
        OSStatus oneGot = HIArchiveCopyDecodedCFType(read, CFSTR("One"), (CFTypeRef *)&oneBack);
        OSStatus twoGot = HIArchiveCopyDecodedCFType(read, CFSTR("Two"), (CFTypeRef *)&twoBack);
        CFRelease(read);
        Archived *firstBack = HIObjectDynamicCast(oneBack, archivedClass), *secondBack = HIObjectDynamicCast(twoBack, archivedClass);
        HIObjectCopyCustomArchiveData(twoBack, &customBack);
        if (customSet != noError || customNow != custom || onePut != noError || twoPut != noError || ignoredPut != -6783 || archivesEncoded != 3
            || unknownClass == noError || oneGot != noError || twoGot != noError || firstBack == NULL || secondBack == NULL
            || firstBack->number != 1 || secondBack->number != 2 || firstBack->partner == NULL || firstBack->partner != secondBack->partner
            || archivesRead != 3 || archivesCreated != 3 || archivesForEditor != 3 || customBack == NULL
            || CFStringCompare(CFDictionaryGetValue(customBack, kHIObjectCustomDataClassIDKey), laterClass, 0) != 0) {
            printf("HIArchiveEncodeCFType: put %d, %d, %d; encoded %d; got %d, %d, %d; read %d, created %d, for an editor %d\n", (int)onePut,
                   (int)twoPut, (int)ignoredPut, archivesEncoded, (int)unknownClass, (int)oneGot, (int)twoGot, archivesRead, archivesCreated,
                   archivesForEditor);
            failures++;
        }
        Boolean seenAtFirst = !HIObjectIsAccessibilityIgnored(one);
        HIObjectSetAccessibilityIgnored(one, true);
        if (!seenAtFirst || !HIObjectIsAccessibilityIgnored(one) || HIObjectSetAccessibilityIgnored(NULL, true) != parameterError) {
            printf("HIObjectSetAccessibilityIgnored: wrong\n");
            failures++;
        }
        // What a program says of an object's accessibility is held for it: a value for each identifier and
        // name, in place of the one before, and what stands in for its parent, window and top-level element.
        // Each object here counts itself when it goes.
        markedGone = 0;
        CFStringRef describedName = CFStringCreateWithCString(NULL, "AXDescription", kCFStringEncodingUTF8);
        CFTypeRef value = MarkedObject(), laterValue = MarkedObject();
        AXUIElementRef standIn = (AXUIElementRef)MarkedObject(), standInLater = (AXUIElementRef)MarkedObject();
        failures += HeldStep(0, HIObjectSetAuxiliaryAccessibilityAttribute(one, 0, describedName, value) == noError);
        failures += HeldStep(1, HIObjectSetAuxiliaryAccessibilityAttribute(one, 7, describedName, value) == noError);
        CFRelease(value);
        failures += HeldStep(2, markedGone == 0);
        failures += HeldStep(3, HIObjectSetAuxiliaryAccessibilityAttribute(one, 0, describedName, value) == noError && markedGone == 0);
        failures += HeldStep(4, HIObjectSetAuxiliaryAccessibilityAttribute(one, 7, describedName, NULL) == noError && markedGone == 0);
        failures += HeldStep(5, HIObjectSetAuxiliaryAccessibilityAttribute(one, 7, describedName, NULL) == noError && markedGone == 0);
        failures += HeldStep(6, HIObjectSetAuxiliaryAccessibilityAttribute(one, 0, describedName, laterValue) == noError && markedGone == 1);
        CFRelease(laterValue);
        failures += HeldStep(7, markedGone == 1);
        failures += HeldStep(8, HIObjectOverrideAccessibilityContainment(one, standIn, NULL, standIn) == noError);
        CFRelease(standIn);
        failures += HeldStep(9, markedGone == 1);
        failures += HeldStep(10, HIObjectOverrideAccessibilityContainment(one, standIn, NULL, NULL) == noError && markedGone == 1);
        failures += HeldStep(11, HIObjectOverrideAccessibilityContainment(one, NULL, standInLater, NULL) == noError && markedGone == 2);
        CFRelease(standInLater);
        failures += HeldStep(12, markedGone == 2);
        failures += HeldStep(13, HIObjectSetAuxiliaryAccessibilityAttribute(NULL, 0, describedName, describedName) == parameterError);
        failures += HeldStep(14, HIObjectSetAuxiliaryAccessibilityAttribute(one, 0, NULL, describedName) == parameterError);
        failures += HeldStep(15, HIObjectOverrideAccessibilityContainment(NULL, NULL, NULL, NULL) == parameterError);
        CFRelease(describedName);
        if (customNow) CFRelease(customNow);
        if (customBack) CFRelease(customBack);
        CFRelease(custom);
        if (archivedData) CFRelease(archivedData);
        HIObjectRef all[] = { one, two, ignored, oneBack, twoBack };
        for (int index = 0; index < 5; index++) if (all[index]) CFRelease(all[index]);
        // What was held for the first object went with it.
        if (markedGone != 4) {
            printf("HIObjectSetAuxiliaryAccessibilityAttribute: %d of 4 objects went, the last two with their holder\n", markedGone);
            failures++;
        }
        // Nothing kept any of them.
        OSStatus gone = HIObjectUnregisterClass(archivedClassRef);
        if (gone != noError) {
            printf("HIArchive: an object was kept: %d\n", (int)gone);
            failures++;
        }
        CFRelease(archivedClass);
        CFRelease(laterClass);
    }
    {
        // The theme's settings, as Mac OS X 10.5.8 lists them.
        static const struct { UInt32 tag; SInt32 size; } settings[] = {
            { 'coll', 1 }, { 'hcol', 6 }, { 'name', 5 }, { 'sbar', 2 }, { 'sbth', 2 }, { 'tint', 6 }, { 'varn', 5 } };
        Collection theme = NewCollection();
        OSStatus got = GetTheme(theme);
        SInt32 themeItems = CountCollectionItems(theme);
        Boolean alike = themeItems == 7;
        for (int index = 0; alike && index < 7; index++) {
            SInt32 size = 0;
            alike = GetTaggedCollectionItem(theme, settings[index].tag, 1, &size, NULL) == 0 && size == settings[index].size;
        }
        if (got != noError || !alike || SetTheme(theme) != noError || PlayThemeSound('xxxx') != noError || BeginThemeDragSound(0) != noError
            || EndThemeDragSound() != noError) {
            printf("GetTheme: %d, %d items\n", (int)got, (int)themeItems);
            failures++;
        }
        DisposeCollection(theme);
        // The application's object.
        HIObjectRef application = HIApplicationGetCurrent();
        if (application == NULL || HIObjectGetEventTarget(application) != GetApplicationEventTarget() || HIApplicationGetCurrent() != application) {
            printf("HIApplicationGetCurrent: not the application target's\n");
            failures++;
        }
        CFStringRef closeName = HICopyAccessibilityRoleDescription(CFSTR("AXButton"), CFSTR("AXCloseButton")),
                    pressName = HICopyAccessibilityActionDescription(CFSTR("AXPress")),
                    unknownName = HICopyAccessibilityRoleDescription(CFSTR("AXNothing"), NULL);
        if (closeName == NULL || CFStringCompare(closeName, CFSTR("close button"), 0) != 0 || pressName == NULL
            || CFStringCompare(pressName, CFSTR("press"), 0) != 0 || unknownName != NULL) {
            printf("HICopyAccessibilityRoleDescription: wrong names\n");
            failures++;
        }
        if (closeName) CFRelease(closeName);
        if (pressName) CFRelease(pressName);
        // An accessibility element is an object and an identifier; two of the same are equal, and a notification for
        // one has no one to go to.
        {
            const UInt64 large = 0x123456789ABCDEF0ULL;
            AXUIElementRef element = AXUIElementCreateWithHIObjectAndIdentifier(application, large),
                           same = AXUIElementCreateWithHIObjectAndIdentifier(application, large),
                           other = AXUIElementCreateWithHIObjectAndIdentifier(application, 0),
                           none = AXUIElementCreateWithHIObjectAndIdentifier(NULL, 1);
            UInt64 read = 0, ofOther = 1, ofAString = 1;
            if (element) AXUIElementGetIdentifier(element, &read);
            if (other) AXUIElementGetIdentifier(other, &ofOther);
            AXUIElementGetIdentifier((AXUIElementRef)CFSTR("no element"), &ofAString);
            if (element == NULL || same == NULL || other == NULL || none != NULL || element == same || !CFEqual(element, same)
                || CFEqual(element, other) || CFHash(element) != CFHash(same) || AXUIElementGetHIObject(element) != application
                || read != large || ofOther != 0 || ofAString != 0 || AXUIElementGetHIObject((AXUIElementRef)CFSTR("no element")) != NULL
                || AXUIElementGetHIObject(NULL) != NULL) {
                printf("AXUIElementCreateWithHIObjectAndIdentifier: elements %p %p %p %p, identifiers %llx %llx %llx\n", (void *)element,
                       (void *)same, (void *)other, (void *)none, (unsigned long long)read, (unsigned long long)ofOther, (unsigned long long)ofAString);
                failures++;
            }
            AXNotificationHIObjectNotify(CFSTR("AXValueChanged"), application, large);
            if (element) CFRelease(element);
            if (same) CFRelease(same);
            if (other) CFRelease(other);
        }
        // A dialog with no items, compositing.
        Handle noItems = NewHandle(2);
        *(SInt16 *)*noItems = -1;
        const Rect featuresBounds = { 60, 60, 160, 260 };
        DialogRef featured = NewFeaturesDialog(NULL, &featuresBounds, (ConstStr255Param)"\1F", false, 4, (WindowRef)-1, false, NULL, noItems,
                                               kDialogFlagsUseThemeBackground | kDialogFlagsUseCompositing);
        WindowAttributes featuredAttributes = 0;
        if (featured) GetWindowAttributes(GetDialogWindow(featured), &featuredAttributes);
        if (featured == NULL || !(featuredAttributes & kWindowCompositingAttribute)) {
            printf("NewFeaturesDialog: %p, attributes %x\n", (void *)featured, (unsigned)featuredAttributes);
            failures++;
        }
        if (featured) DisposeDialog(featured);
    }
    {
        // A menu's font, attributed text and item views.
        MenuRef viewed = NULL, twin = NULL, enclosing = NULL;
        CreateNewMenu(174, 0, &viewed);
        AppendMenuItemTextWithCFString(viewed, CFSTR("One"), 0, 0, NULL);
        AppendMenuItemTextWithCFString(viewed, CFSTR("Two"), 0, 0, NULL);
        // Any object will do for a font: the menu only keeps it.
        CTFontRef menuFont = (CTFontRef)CFSTR("a font"), fontBack = NULL, itemFont = (CTFontRef)1;
        OSStatus fontSet = HIMenuSetFont(viewed, 0, menuFont);
        HIMenuCopyFont(viewed, 0, &fontBack);
        HIMenuCopyFont(viewed, 1, &itemFont);
        CFAttributedStringRef styled = CFAttributedStringCreate(NULL, CFSTR("Styled"), NULL), styledBack = NULL;
        OSStatus textSet = HIMenuSetAttributedItemText(viewed, 2, styled);
        MenuItemDataRec both = { .whichData = kMenuItemDataAttributedText | kMenuItemDataFont };
        CopyMenuItemData(viewed, 2, false, &both);
        HIMenuCopyAttributedItemText(viewed, 2, &styledBack);
        if (fontSet != noError || fontBack != menuFont || itemFont != NULL || textSet != noError || styledBack == NULL
            || CFStringCompare(CFAttributedStringGetString(styledBack), CFSTR("Styled"), 0) != 0 || both.whichData != kMenuItemDataAttributedText
            || both.attributedText == NULL || both.font != NULL || HIMenuSetFont(viewed, 9, menuFont) == noError
            || HIMenuSetFont(NULL, 0, menuFont) == noError) {
            printf("HIMenuSetFont: %d, %p, %p; text %d, %p\n", (int)fontSet, (void *)fontBack, (void *)itemFont, (int)textSet, (void *)styledBack);
            failures++;
        }
        if (fontBack) CFRelease(fontBack);
        if (styledBack) CFRelease(styledBack);
        if (both.attributedText) CFRelease(both.attributedText);
        CFRelease(styled);
        CFStringRef viewClass = CFSTR("com.example.itemview"), classBack = NULL;
        HIObjectClassRef viewClassRef = NULL;
        const EventTypeSpec itemViewKinds[] = {
            { kEventClassHIObject, kEventHIObjectConstruct }, { kEventClassHIObject, kEventHIObjectInitialize },
            { kEventClassHIObject, kEventHIObjectDestruct } };
        HIObjectRegisterSubclass(viewClass, kHIViewClassID, 0, ItemViewHandler, 3, itemViewKinds, NULL, &viewClassRef);
        HIViewRef noView = (HIViewRef)1, itemView = NULL, sameView = NULL, content = (HIViewRef)1;
        EventRef startEvent = (EventRef)1;
        MenuItemIndex enclosingItem = 0;
        OSStatus none = HIMenuGetItemView(viewed, 2, kThemeMenuTypePullDown, &noView);
        OSStatus classSet = HIMenuSetItemViewClass(viewed, 2, viewClass, NULL);
        HIMenuCopyItemViewClass(viewed, 2, &classBack, &startEvent);
        OSStatus viewMade = HIMenuGetItemView(viewed, 2, kThemeMenuTypePullDown, &itemView);
        HIMenuGetItemView(viewed, 2, kThemeMenuTypePullDown, &sameView);
        OSStatus contentGot = HIMenuGetContentView(viewed, kThemeMenuTypePullDown, &content);
        DuplicateMenu(viewed, &twin);
        DeleteMenuItem(viewed, 1);
        Boolean isInMenu = HIMenuItemViewGetEnclosingMenuItem(itemView, &enclosing, &enclosingItem);
        if (none != noError || noView != NULL || classSet != noError || classBack == NULL || CFStringCompare(classBack, viewClass, 0) != 0
            || startEvent != NULL || viewMade != noError || itemView == NULL || sameView != itemView || itemViewMenu != viewed || itemViewItem != 2
            || contentGot != noError || content != NULL || !isInMenu || enclosing != viewed || enclosingItem != 1 || itemViewsGone != 0
            || HIMenuItemViewCancelMenuTracking(itemView, true, 0) != noError || HIMenuSetSelection(viewed, 0, 1) != noError
            || HIMenuSetSelection(viewed, 0, 5) == noError) {
            printf("HIMenuGetItemView: %d, %d, %d, %p; menu %p, item %d; in a menu %d, item %d\n", (int)none, (int)classSet, (int)viewMade,
                   (void *)itemView, (void *)itemViewMenu, itemViewItem, isInMenu, enclosingItem);
            failures++;
        }
        if (classBack) CFRelease(classBack);
        DisposeMenu(twin);
        int goneWithTwin = itemViewsGone;
        DisposeMenu(viewed);
        OSStatus viewClassGone = HIObjectUnregisterClass(viewClassRef);
        if (goneWithTwin != 0 || itemViewsGone != 1 || viewClassGone != noError) {
            printf("HIMenuSetItemViewClass: views gone %d, then %d; class %d\n", goneWithTwin, itemViewsGone, (int)viewClassGone);
            failures++;
        }
    }
    {
        // Menus from resources.
        MenuDefSpec ownDefinition = { .defType = kMenuDefProcPtr, .u.defProc = (MenuDefUPP)main }, readDefinition;
        OSStatus registeredMenu = RegisterMenuDefinition(88, &ownDefinition);
        MenuRef read = GetMenu(180), missingMenu = GetMenu(999);
        Str255 readTitle = "", readText = "";
        MenuCommand readCommand = 0;
        UInt8 readModifiers = 0;
        MenuItemAttributes readAttributes = 0;
        Style readStyle = 0;
        CharParameter readKey = 0;
        if (read) {
            GetMenuTitle(read, readTitle);
            GetMenuItemText(read, 3, readText);
            GetMenuItemCommandID(read, 3, &readCommand);
            GetMenuItemModifiers(read, 3, &readModifiers);
            GetMenuItemAttributes(read, 3, &readAttributes);
            GetItemStyle(read, 3, &readStyle);
            GetItemCmd(read, 1, &readKey);
        }
        if (registeredMenu != noError || read == NULL || missingMenu != NULL || GetMenuID(read) != 200 || CountMenuItems(read) != 3
            || memcmp(readTitle, "\4File", 5) != 0 || memcmp(readText, "\11Close All", 10) != 0 || readCommand != 'clsa' || readModifiers != 2
            || !(readAttributes & kMenuItemAttrDynamic) || readStyle != 1 || readKey != 'W' || IsMenuItemEnabled(read, 2)
            || !IsMenuItemEnabled(read, 3) || GetMenuDefinition(read, &readDefinition) != noError
            || readDefinition.u.defProc != ownDefinition.u.defProc) {
            printf("GetMenu: %p, %d items, command %x, modifiers %d, attributes %x\n", (void *)read, read ? CountMenuItems(read) : -1,
                   (unsigned)readCommand, readModifiers, (unsigned)readAttributes);
            failures++;
        }
        RegisterMenuDefinition(88, NULL);
        MenuBarHandle savedBar = GetMenuBar(), readBar = GetNewMBar(181), missingBar = GetNewMBar(999);
        Boolean leftAlone = GetMenuHandle(200) == NULL;
        if (readBar) SetMenuBar(readBar);
        MenuRef listed = GetMenuHandle(200);
        if (readBar == NULL || missingBar != NULL || !leftAlone || listed == NULL || listed == read
            || GetMenuDefinition(listed, &readDefinition) == noError) {
            printf("GetNewMBar: %p, menu %p\n", (void *)readBar, (void *)listed);
            failures++;
        }
        if (readBar) DisposeMenuBar(readBar);
        if (GetMenuHandle(200) != listed) {
            printf("DisposeMenuBar: took the menus out of the bar\n");
            failures++;
        }
        // The bar has the last references to the menus read, which go with it.
        SetMenuBar(savedBar);
        DisposeMenuBar(savedBar);
        if (read) {
            InsertResMenu(read, 'TEXT', 1);
            AppendResMenu(read, 'TEXT');
            AppendResMenu(read, 'WIND');
            GetMenuItemText(read, 2, readText);
            GetMenuItemText(read, 5, readTitle);
            if (CountMenuItems(read) != 5 || memcmp(readText, "\5Words", 6) != 0 || memcmp(readTitle, "\5Words", 6) != 0) {
                printf("AppendResMenu: %d items\n", CountMenuItems(read));
                failures++;
            }
            DisposeMenu(read);
        }
    }
    {
        // Font menus. The fonts there are differ, but each item has its family.
        MenuRef fontMenu = NULL, notFonts = NULL;
        ItemCount fontSubmenus = 99, fontSubmenusAgain = 99;
        FMFontFamily fontFamily = -1;
        FMFontStyle fontStyle = -1;
        CreateNewMenu(730, 0, &fontMenu);
        CreateNewMenu(731, 0, &notFonts);
        AppendMenuItemText(fontMenu, (const unsigned char *)"\005Times");
        AppendMenuItemText(fontMenu, (const unsigned char *)"\014No Such Font");
        OSStatus fontsMade = CreateStandardFontMenu(fontMenu, 1, 740, kHierarchicalFontMenuOption, &fontSubmenus);
        MenuItemIndex fontItems = CountMenuItems(fontMenu);
        OSStatus fontsUpdated = UpdateStandardFontMenu(fontMenu, &fontSubmenusAgain);
        if (fontsMade != noError || fontsUpdated != noError || fontSubmenus != fontSubmenusAgain || CountMenuItems(fontMenu) != fontItems
            || UpdateStandardFontMenu(notFonts, NULL) != -50 || CreateStandardFontMenu(NULL, 0, 0, 0, NULL) != -5623) {
            printf("CreateStandardFontMenu: %d, %d; %lu submenus then %lu\n", (int)fontsMade, (int)fontsUpdated,
                   (unsigned long)fontSubmenus, (unsigned long)fontSubmenusAgain);
            failures++;
        }
        if (GetFontFamilyFromMenuSelection(fontMenu, 1, &fontFamily, &fontStyle) != noError || fontFamily != 20 || fontStyle != 0
            || GetFontFamilyFromMenuSelection(fontMenu, fontItems, &fontFamily, &fontStyle) != -5622
            || GetFontFamilyFromMenuSelection(fontMenu, fontItems + 1, &fontFamily, &fontStyle) != -5622) {
            printf("GetFontFamilyFromMenuSelection: %d, %d\n", fontFamily, fontStyle);
            failures++;
        }
        for (MenuItemIndex item = 2; item < fontItems; item++) {
            if (GetFontFamilyFromMenuSelection(fontMenu, item, &fontFamily, &fontStyle) != noError || fontStyle != 0) {
                printf("GetFontFamilyFromMenuSelection: item %d has no family\n", item);
                failures++;
            }
        }
        for (ItemCount submenu = 0; submenu < fontSubmenus; submenu++) DeleteMenu((MenuID)(740 + submenu));
        DisposeMenu(fontMenu);
        DisposeMenu(notFonts);

        failures += testControlDump();
        failures += testTextInput();
        failures += testTextServicesDialog();

        // MLTE's, over a menu with one item of the program's own.
        MenuRef textFonts = NULL, sameFonts = NULL;
        TXNFontMenuObject textFontMenu = NULL;
        TXNObject fontText = NULL;
        CreateNewMenu(732, 0, &textFonts);
        AppendMenuItemText(textFonts, (const unsigned char *)"\005Times");
        TXNCreateObject(NULL, 0, &fontText);
        TXNSetData(fontText, kTXNTextData, "fonts", 5, kTXNStartOffset, kTXNEndOffset);
        TXNSelectAll(fontText);
        if (TXNNewFontMenuObject(textFonts, 732, 750, &textFontMenu) != noError || TXNGetFontMenuHandle(textFontMenu, &sameFonts) != noError
            || sameFonts != textFonts || TXNPrepareFontMenu(NULL, textFontMenu) != noError || IsMenuItemEnabled(textFonts, 0)
            || TXNPrepareFontMenu(fontText, textFontMenu) != noError || !IsMenuItemEnabled(textFonts, 0)) {
            printf("TXNNewFontMenuObject: %p, menu %p\n", (void *)textFontMenu, (void *)sameFonts);
            failures++;
        }
        OSStatus unfocused = TXNDoFontMenuSelection(fontText, textFontMenu, 732, 1);
        TXNFocus(fontText, true);
        OSStatus chosen = TXNDoFontMenuSelection(fontText, textFontMenu, 732, 1);
        OSStatus otherMenu = TXNDoFontMenuSelection(fontText, textFontMenu, 7, 1);
        TXNContinuousFlags sameFont = 0;
        TXNTypeAttributes chosenFont = { kTXNQDFontFamilyIDAttribute, kTXNQDFontFamilyIDAttributeSize, { 0 } };
        TXNGetContinuousTypeAttributes(fontText, &sameFont, 1, &chosenFont);
        if (unfocused != -50 || chosen != noError || otherMenu != -50 || chosenFont.data.dataValue != 20) {
            printf("TXNDoFontMenuSelection: %d, %d, %d; font %u\n", (int)unfocused, (int)chosen, (int)otherMenu,
                   (unsigned)chosenFont.data.dataValue);
            failures++;
        }
        TXNDeleteObject(fontText);
        if (TXNDisposeFontMenuObject(textFontMenu) != noError || TXNDisposeFontMenuObject(textFontMenu) != -50) {
            printf("TXNDisposeFontMenuObject\n");
            failures++;
        }
    }
    {
        // A window and a menu bar from a nib.
        CFBundleRef nibBundle = makeNibBundle(argv[0]);
        IBNibRef nib = NULL, noNib = NULL;
        OSStatus nibOpened = CreateNibReferenceWithCFBundle(nibBundle, CFSTR("main"), &nib);
        OSStatus nibMissing = CreateNibReferenceWithCFBundle(nibBundle, CFSTR("other"), &noNib);
        WindowRef nibWindow = NULL, noWindow = NULL;
        MenuRef nibMenu = NULL;
        OSStatus windowMade = CreateWindowFromNib(nib, CFSTR("Prefs"), &nibWindow);
        OSStatus nameMissing = CreateWindowFromNib(nib, CFSTR("Nothing"), &noWindow), wrongType = CreateMenuFromNib(nib, CFSTR("Prefs"), &nibMenu);
        if (nibOpened != noError || nibMissing != kIBCarbonRuntimeCantFindNibFile || noNib != NULL || windowMade != noError || nibWindow == NULL
            || nameMissing != kIBCarbonRuntimeCantFindObject || wrongType != kIBCarbonRuntimeObjectNotOfRequestedType || nibMenu != NULL) {
            printf("CreateNibReference: bundle %p, %d, %d; window %d, %d; menu %d\n", (void *)nibBundle, (int)nibOpened, (int)nibMissing,
                   (int)windowMade, (int)nameMissing, (int)wrongType);
            failures++;
        }
        if (nibWindow) {
            ControlRef inNib[4] = { NULL }, defaultInNib = NULL, holder = NULL;
            SInt32 nibValues[4] = { 0 };
            Str255 nibTitle = "";
            Rect nibBounds = { 0, 0, 0, 0 };
            WindowAttributes nibAttributes = 0;
            for (int index = 0; index < 4; index++) {
                ControlID wanted = { 'nibs', index + 1 };
                GetControlByID(nibWindow, &wanted, &inNib[index]);
                if (inNib[index]) nibValues[index] = GetControl32BitValue(inNib[index]);
            }
            GetWindowDefaultButton(nibWindow, &defaultInNib);
            GetWTitle(nibWindow, nibTitle);
            GetWindowBounds(nibWindow, kWindowContentRgn, &nibBounds);
            GetWindowAttributes(nibWindow, &nibAttributes);
            if (inNib[1]) GetSuperControl(inNib[1], &holder);
            UInt32 nibCommand = 0;
            if (inNib[0]) GetControlCommandID(inNib[0], &nibCommand);
            UInt16 radios = 0;
            if (inNib[3]) CountSubControls(inNib[3], &radios);
            if (IsWindowVisible(nibWindow) || memcmp(nibTitle, "\5Prefs", 6) != 0 || nibBounds.top != 60 || nibBounds.right != 370
                || !(nibAttributes & kWindowStandardHandlerAttribute) || defaultInNib == NULL || defaultInNib != inNib[0] || nibCommand != 'ok  '
                || nibValues[1] != 1 || nibValues[2] != 2 || nibValues[3] != 2 || radios != 2 || holder == NULL) {
                printf("CreateWindowFromNib: title %.5s, top %d, attributes %x, default %p, values %d, %d, %d, %d radio buttons, in %p\n",
                       (char *)nibTitle + 1, nibBounds.top, (unsigned)nibAttributes, (void *)defaultInNib, (int)nibValues[1], (int)nibValues[2],
                       (int)nibValues[3], radios, (void *)holder);
                failures++;
            }
            DisposeWindow(nibWindow);
        }
        MenuBarHandle barBefore = GetMenuBar();
        OSStatus barSet = SetMenuBarFromNib(nib, CFSTR("MainMenu"));
        DisposeNibReference(nib);
        MenuRef fileMenu = GetMenuHandle(211);
        Str255 openText = "";
        CharParameter openKey = 0;
        UInt8 openModifiers = 0;
        MenuCommand openCommand = 0;
        if (fileMenu) {
            GetMenuItemText(fileMenu, 1, openText);
            GetItemCmd(fileMenu, 1, &openKey);
            GetMenuItemModifiers(fileMenu, 1, &openModifiers);
            GetMenuItemCommandID(fileMenu, 1, &openCommand);
        }
        if (barSet != noError || fileMenu == NULL || CountMenuItems(fileMenu) != 2 || memcmp(openText, "\11Open & Go", 10) != 0 || openKey != 'O'
            || openModifiers != kMenuOptionModifier || openCommand != 'open') {
            printf("SetMenuBarFromNib: %d, menu %p, key %d, modifiers %d, command %x\n", (int)barSet, (void *)fileMenu, openKey, openModifiers,
                   (unsigned)openCommand);
            failures++;
        }
        // The application menu of a nib ends with a separator and Quit.
        MenuRef applicationMenu = GetMenuHandle(212);
        Str255 quitText = "";
        CharParameter quitKey = 0;
        MenuCommand quitCommand = 0;
        if (applicationMenu) {
            GetMenuItemText(applicationMenu, 3, quitText);
            GetItemCmd(applicationMenu, 3, &quitKey);
            GetMenuItemCommandID(applicationMenu, 3, &quitCommand);
        }
        if (applicationMenu == NULL || CountMenuItems(applicationMenu) != 3 || quitText[0] < 4 || memcmp(quitText + 1, "Quit", 4) != 0
            || quitKey != 'Q' || quitCommand != kHICommandQuit) {
            printf("SetMenuBarFromNib: the application menu %p has %d items, the last with %d letters, key %d, command %x\n",
                   (void *)applicationMenu, applicationMenu ? CountMenuItems(applicationMenu) : 0, quitText[0], quitKey, (unsigned)quitCommand);
            failures++;
        }
        SetMenuBar(barBefore);
        DisposeMenuBar(barBefore);
        if (nibBundle) CFRelease(nibBundle);
    }
    {
        // A proxy's drag carries its file; a modified window's file stays.
        Rect proxyContent = { 100, 100, 200, 300 }, proxyEdge;
        WindowRef proxied = NULL;
        FSSpec proxySpec;
        memset(&proxySpec, 0, sizeof proxySpec);
        memcpy(&proxySpec, "\xFF\x9C\0\0\0\2\1a", 8);
        DragRef proxyDrag = NULL, noProxyDrag = NULL;
        RgnHandle proxyOutline = NewRgn();
        Point pressed = { 92, 200 };
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &proxyContent, &proxied);
        ShowWindow(proxied);
        Boolean startsModified = IsWindowModified(proxied);
        OSStatus without = BeginWindowProxyDrag(proxied, &noProxyDrag, NULL);
        SetWindowProxyFSSpec(proxied, &proxySpec);
        OSStatus modified = TrackWindowProxyDrag(proxied, pressed);
        SetWindowModified(proxied, 0);
        OSStatus unmoved = TrackWindowProxyDrag(proxied, pressed);
        OSStatus begun = BeginWindowProxyDrag(proxied, &proxyDrag, proxyOutline);
        HFSFlavor carried;
        memset(&carried, 0, sizeof carried);
        Size carriedSize = sizeof carried;
        OSErr read = GetFlavorData(proxyDrag, (DragItemRef)1, kDragFlavorTypeHFS, &carried, &carriedSize, 0);
        GetRegionBounds(proxyOutline, &proxyEdge);
        if (!startsModified || without != -5602 || modified != -5615 || unmoved != -5607 || begun != noError
            || read != noError || carriedSize != sizeof carried
            || memcmp(&carried.fileSpec, &proxySpec, sizeof proxySpec) != 0 || proxyEdge.right - proxyEdge.left != 16 || proxyEdge.bottom > 100) {
            printf("BeginWindowProxyDrag: %d, %d, %d, %d, %d, %d; %ld bytes\n", startsModified, (int)without, (int)modified,
                   (int)unmoved, (int)begun, read, (long)carriedSize);
            failures++;
        }
        // The mouse moves into the content and lets go: once with the
        // caller's drag, once with one HIWindowTrackProxyDrag makes.
        const HIPoint dragged = { 200, 150 };
        EventRef proxyEvents[2] = { NULL, NULL };
        const UInt32 proxyKinds[] = { kEventMouseDragged, kEventMouseUp };
        for (int index = 0; index < 2; index++) {
            CreateEvent(NULL, kEventClassMouse, proxyKinds[index], 0, 0, &proxyEvents[index]);
            SetEventParameter(proxyEvents[index], kEventParamMouseLocation, typeHIPoint, sizeof dragged, &dragged);
        }
        OSStatus followed[2] = { 1, 1 };
        dragReceives = 0;
        dragReceiveResult = noError;
        InstallReceiveHandler(TakeDrop, proxied, NULL);
        for (int round = 0; round < 2; round++) {
            PostEventToQueue(GetMainEventQueue(), proxyEvents[0], kEventPriorityStandard);
            PostEventToQueue(GetMainEventQueue(), proxyEvents[1], kEventPriorityStandard);
            EventRef pressEvent = NULL;
            const HIPoint pressPlace = { 200, 92 };
            CreateEvent(NULL, kEventClassMouse, kEventMouseDown, 0, 0, &pressEvent);
            SetEventParameter(pressEvent, kEventParamMouseLocation, typeHIPoint, sizeof pressPlace, &pressPlace);
            followed[round] = round == 0 ? TrackWindowProxyFromExistingDrag(proxied, pressed, proxyDrag, proxyOutline)
                                         : HIWindowTrackProxyDrag(proxied, pressEvent, NULL);
            ReleaseEvent(pressEvent);
        }
        if (followed[0] != noError || followed[1] != noError || dragReceives != 2) {
            printf("TrackWindowProxyFromExistingDrag: %d, %d, %d receives\n", (int)followed[0], (int)followed[1], dragReceives);
            failures++;
        }
        RemoveReceiveHandler(TakeDrop, proxied);
        if (EndWindowProxyDrag(proxied, proxyDrag) != noError || EndWindowProxyDrag(proxied, proxyDrag) != -1850) {
            printf("EndWindowProxyDrag: the drag was kept\n");
            failures++;
        }
        for (int index = 0; index < 2; index++) ReleaseEvent(proxyEvents[index]);
        DisposeRgn(proxyOutline);
        DisposeWindow(proxied);
    }
    {
        // Dock tiles: a collapsed window's and the application's.
        extern void GetCPixel(short h, short v, RGBColor *color);
        extern void PaintRect(const Rect *r);
        extern Rect *GetPortBounds(CGrafPtr port, Rect *rect);
        Rect tileContent = { 100, 100, 200, 300 }, tileBounds = { 0, 0, 0, 0 }, tileMark = { 10, 10, 20, 20 };
        WindowRef tiled = NULL;
        CGrafPtr tile = NULL, again = NULL;
        GrafPtr beforeTile = NULL;
        RGBColor marked = { 1, 1, 1 }, unmarked = { 0, 0, 0 };
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &tileContent, &tiled);
        ShowWindow(tiled);
        OSStatus tooEarly = CreateQDContextForCollapsedWindowDockTile(tiled, &tile);
        CollapseWindow(tiled, 1);
        OSStatus made = CreateQDContextForCollapsedWindowDockTile(tiled, &tile);
        CreateQDContextForCollapsedWindowDockTile(tiled, &again);
        GetPort(&beforeTile);
        if (tile) {
            GetPortBounds(tile, &tileBounds);
            SetPort(tile);
            PaintRect(&tileMark);
            GetCPixel(15, 15, &marked);
            GetCPixel(50, 50, &unmarked);
            SetPort(beforeTile);
        }
        OSStatus other = ReleaseQDContextForCollapsedWindowDockTile(tiled, NULL);
        OSStatus released = ReleaseQDContextForCollapsedWindowDockTile(tiled, tile);
        if (tooEarly != -5615 || made != noError || again != tile || tileBounds.right != 128 || tileBounds.bottom != 128
            || marked.red != 0 || unmarked.red != 0xFFFF || other != parameterError || released != noError
            || ReleaseQDContextForCollapsedWindowDockTile(tiled, tile) != parameterError) {
            printf("CreateQDContextForCollapsedWindowDockTile: %d, %d, %d, %d; %d by %d\n", (int)tooEarly, (int)made, (int)other,
                   (int)released, tileBounds.right, tileBounds.bottom);
            failures++;
        }
        CGrafPtr own = BeginQDContextForApplicationDockTile(), locked = BeginQDContextForApplicationDockTile();
        EndQDContextForApplicationDockTile(own);
        CGrafPtr later = BeginQDContextForApplicationDockTile();
        EndQDContextForApplicationDockTile(later);
        if (own == NULL || locked != NULL || later == NULL) {
            printf("BeginQDContextForApplicationDockTile: the tile isn't locked and unlocked\n");
            failures++;
        }
        // The same tiles with Core Graphics: what a context fills is in the tile's pixels, from its bottom left.
        CGContextRef tileContext = NULL, sameContext = NULL;
        HISize tileSize = { 0, 0 };
        RGBColor filled = { 0, 0, 0 }, unfilled = { 0, 0, 0 };
        tile = NULL;
        CreateQDContextForCollapsedWindowDockTile(tiled, &tile);
        OSStatus contextMade = HIWindowCreateCollapsedDockTileContext(tiled, &tileContext, &tileSize);
        HIWindowCreateCollapsedDockTileContext(tiled, &sameContext, NULL);
        if (tileContext && tile) {
            CGContextSetRGBFillColor(tileContext, 1, 0, 0, 1);
            CGContextFillRect(tileContext, CGRectMake(0, 0, 10, 10));
            CGContextFlush(tileContext);
            SetPort(tile);
            GetCPixel(5, 122, &filled);
            GetCPixel(5, 5, &unfilled);
            SetPort(beforeTile);
        }
        OSStatus noContext = HIWindowReleaseCollapsedDockTileContext(tiled, NULL);
        OSStatus contextReleased = HIWindowReleaseCollapsedDockTileContext(tiled, tileContext);
        CollapseWindow(tiled, 0);
        CGContextRef notCollapsed = NULL;
        OSStatus expanded = HIWindowCreateCollapsedDockTileContext(tiled, &notCollapsed, NULL);
        CollapseWindow(tiled, 1);
        if (contextMade != noError || tileContext == NULL || sameContext != tileContext || tileSize.width != 128 || tileSize.height != 128
            || filled.red != 0xFFFF || filled.green != 0 || unfilled.green != 0xFFFF || noContext != parameterError
            || contextReleased != noError || expanded != -5615 || HIWindowCreateCollapsedDockTileContext(NULL, &notCollapsed, NULL) != -5600) {
            printf("HIWindowCreateCollapsedDockTileContext: %d, %d, %d, %d; %g by %g; red %u, green %u and %u\n", (int)contextMade,
                   (int)noContext, (int)contextReleased, (int)expanded, (double)tileSize.width, (double)tileSize.height,
                   filled.red, filled.green, unfilled.green);
            failures++;
        }
        HISize applicationSize = { 0, 0 };
        CGContextRef ownContext = BeginCGContextForApplicationDockTile(), lockedContext = HIApplicationCreateDockTileContext(NULL);
        CGrafPtr lockedPort = BeginQDContextForApplicationDockTile();
        EndCGContextForApplicationDockTile(ownContext);
        CGContextRef sized = HIApplicationCreateDockTileContext(&applicationSize);
        EndCGContextForApplicationDockTile(sized);
        CGrafPtr unlocked = BeginQDContextForApplicationDockTile();
        EndQDContextForApplicationDockTile(unlocked);
        if (ownContext == NULL || lockedContext != NULL || lockedPort != NULL || sized == NULL || unlocked == NULL
            || applicationSize.width != 128 || applicationSize.height != 128) {
            printf("BeginCGContextForApplicationDockTile: %d, %d, %d, %d, %d; %g by %g\n", ownContext != NULL, lockedContext != NULL,
                   lockedPort != NULL, sized != NULL, unlocked != NULL, (double)applicationSize.width, (double)applicationSize.height);
            failures++;
        }
        // Images: one of 4 by 4 whose top half is red and bottom half blue, with its bytes red, green, blue and alpha.
        UInt8 source[64] = { 0 }, target[64] = { 0 };
        CGColorSpaceRef imageSpace = CGColorSpaceCreateDeviceRGB();
        CGContextRef sourceContext = CGBitmapContextCreate(source, 4, 4, 8, 16, imageSpace, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        CGContextRef targetContext = CGBitmapContextCreate(target, 4, 4, 8, 16, imageSpace, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        CGContextSetRGBFillColor(sourceContext, 0, 0, 1, 1);
        CGContextFillRect(sourceContext, CGRectMake(0, 0, 4, 4));
        CGContextSetRGBFillColor(sourceContext, 1, 0, 0, 1);
        CGContextFillRect(sourceContext, CGRectMake(0, 2, 4, 2));
        CGImageRef halves = CGBitmapContextCreateImage(sourceContext);
        HIRect all = { { 0, 0 }, { 4, 4 } };
        // In a context whose y grows downwards, as a view's, the image is still the right way up.
        CGContextTranslateCTM(targetContext, 0, 4);
        CGContextScaleCTM(targetContext, 1, -1);
        OSStatus imageDrawn = HIViewDrawCGImage(targetContext, &all, halves);
        CGContextFlush(targetContext);
        if (imageDrawn != noError || target[0] != 255 || target[2] != 0 || target[3] != 255 || target[48] != 0 || target[50] != 255
            || HIViewDrawCGImage(NULL, &all, halves) != parameterError || HIViewDrawCGImage(targetContext, NULL, halves) != parameterError
            || HIViewDrawCGImage(targetContext, &all, NULL) != parameterError) {
            printf("HIViewDrawCGImage: %d; top %u, %u, %u; bottom %u, %u\n", (int)imageDrawn, target[0], target[2], target[3],
                   target[48], target[50]);
            failures++;
        }
        CGImageRef untouched = NULL, dimmed = NULL, chosen = NULL, none = (CGImageRef)halves;
        OSStatus kept = HICreateTransformedCGImage(halves, kHITransformNone, &untouched);
        OSStatus dimming = HICreateTransformedCGImage(halves, kHITransformDisabled, &dimmed);
        OSStatus choosing = HICreateTransformedCGImage(halves, kHITransformSelected, &chosen);
        OSStatus noImage = HICreateTransformedCGImage(NULL, kHITransformDisabled, &none);
        UInt8 dimmedAlpha = 0, chosenRed = 0, chosenAlpha = 0;
        CGContextClearRect(targetContext, CGRectMake(0, 0, 4, 4));
        HIViewDrawCGImage(targetContext, &all, dimmed);
        CGContextFlush(targetContext);
        dimmedAlpha = target[3];
        CGContextClearRect(targetContext, CGRectMake(0, 0, 4, 4));
        HIViewDrawCGImage(targetContext, &all, chosen);
        CGContextFlush(targetContext);
        chosenRed = target[0];
        chosenAlpha = target[3];
        if (kept != noError || untouched != halves || dimming != noError || dimmed == NULL || dimmed == halves || CGImageGetWidth(dimmed) != 4
            || dimmedAlpha < 120 || dimmedAlpha > 135 || choosing != noError || chosen == NULL || chosenAlpha != 255 || chosenRed < 120
            || chosenRed > 135 || noImage != parameterError || none != NULL || HICreateTransformedCGImage(halves, 0, NULL) != parameterError) {
            printf("HICreateTransformedCGImage: %d, %d, %d, %d; alpha %u; red %u, alpha %u\n", (int)kept, (int)dimming, (int)choosing,
                   (int)noImage, dimmedAlpha, chosenRed, chosenAlpha);
            failures++;
        }
        OSStatus tileImage = SetApplicationDockTileImage(halves), overlaid = OverlayApplicationDockTileImage(dimmed);
        if (tileImage != noError || overlaid != noError || SetApplicationDockTileImage(NULL) != parameterError
            || OverlayApplicationDockTileImage(NULL) != parameterError || RestoreApplicationDockTileImage() != noError) {
            printf("SetApplicationDockTileImage: %d, %d\n", (int)tileImage, (int)overlaid);
            failures++;
        }
        CGImageRelease(untouched);
        CGImageRelease(dimmed);
        CGImageRelease(chosen);
        // An image of pixel maps: a red one, and a mask whose left half is black.
        extern PixMapHandle GetGWorldPixMap(GWorldPtr world);
        Rect mapBounds = { 0, 0, 4, 4 }, maskLeft = { 0, 0, 4, 2 };
        const RGBColor pureRed = { 0xFFFF, 0, 0 }, pureBlack = { 0, 0, 0 };
        GWorldPtr redWorld = NULL, maskWorld = NULL;
        NewGWorld(&redWorld, 32, &mapBounds, NULL, NULL, 0);
        NewGWorld(&maskWorld, 32, &mapBounds, NULL, NULL, 0);
        SetPort((GrafPtr)redWorld);
        RGBForeColor(&pureRed);
        PaintRect(&mapBounds);
        SetPort((GrafPtr)maskWorld);
        EraseRect(&mapBounds);
        RGBForeColor(&pureBlack);
        PaintRect(&maskLeft);
        SetPort(beforeTile);
        CGImageRef masked = NULL, opaque = NULL, unmade = halves;
        OSStatus maskedMade = CreateCGImageFromPixMaps(GetGWorldPixMap(redWorld), GetGWorldPixMap(maskWorld), &masked);
        OSStatus opaqueMade = CreateCGImageFromPixMaps(GetGWorldPixMap(redWorld), NULL, &opaque);
        OSStatus noPixels = CreateCGImageFromPixMaps(NULL, NULL, &unmade);
        CGContextClearRect(targetContext, CGRectMake(0, 0, 4, 4));
        HIViewDrawCGImage(targetContext, &all, masked);
        CGContextFlush(targetContext);
        if (maskedMade != noError || masked == NULL || CGImageGetWidth(masked) != 4 || CGImageGetHeight(masked) != 4 || target[0] != 255
            || target[1] != 0 || target[3] != 255 || target[15] != 0 || opaqueMade != noError || opaque == NULL || noPixels != parameterError
            || unmade != NULL) {
            printf("CreateCGImageFromPixMaps: %d, %d, %d; left %u, %u, %u; right %u\n", (int)maskedMade, (int)opaqueMade, (int)noPixels,
                   target[0], target[1], target[3], target[15]);
            failures++;
        }
        CGImageRelease(masked);
        CGImageRelease(opaque);
        DisposeGWorld(redWorld);
        DisposeGWorld(maskWorld);
        // An image of a view is of the view's size, with the view at its top left.
        Rect picturedBounds = { 10, 10, 30, 90 }, picturedContent = { 100, 100, 200, 300 };
        WindowRef picturedWindow = NULL;
        ControlRef pictured = NULL;
        CGImageRef picture = NULL, refused = halves;
        HIRect picturedFrame = { { 9, 9 }, { 9, 9 } };
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &picturedContent, &picturedWindow);
        ShowWindow(picturedWindow);
        CreatePushButtonControl(picturedWindow, &picturedBounds, CFSTR("OK"), &pictured);
        OSStatus picturing = HIViewCreateOffscreenImage(pictured, 0, &picturedFrame, &picture);
        OSStatus optioned = HIViewCreateOffscreenImage(pictured, 1, NULL, &refused);
        if (picturing != noError || picture == NULL || CGImageGetWidth(picture) != 80 || CGImageGetHeight(picture) != 20
            || picturedFrame.origin.x != 0 || picturedFrame.origin.y != 0 || picturedFrame.size.width != 80 || picturedFrame.size.height != 20
            || optioned != parameterError || HIViewCreateOffscreenImage(pictured, 0, NULL, NULL) != parameterError
            || HIViewCreateOffscreenImage(NULL, 0, NULL, &refused) == noError) {
            printf("HIViewCreateOffscreenImage: %d, %d; %d by %d at %g, %g\n", (int)picturing, (int)optioned,
                   picture ? (int)CGImageGetWidth(picture) : 0, picture ? (int)CGImageGetHeight(picture) : 0,
                   (double)picturedFrame.origin.x, (double)picturedFrame.origin.y);
            failures++;
        }
        CGImageRelease(picture);
        // A view's text is black, and gray while the view is disabled.
        UInt8 enabledText = 9, disabledText = 9;
        OSStatus colored = HIViewSetUpTextColor(pictured, targetContext);
        CGContextFillRect(targetContext, CGRectMake(0, 0, 4, 4));
        CGContextFlush(targetContext);
        enabledText = target[0];
        DisableControl(pictured);
        HIViewSetUpTextColor(pictured, targetContext);
        CGContextFillRect(targetContext, CGRectMake(0, 0, 4, 4));
        CGContextFlush(targetContext);
        disabledText = target[0];
        if (colored != noError || enabledText != 0 || disabledText < 120 || disabledText > 135 || target[3] != 255
            || HIViewSetUpTextColor(pictured, NULL) != parameterError || HIViewSetUpTextColor(NULL, targetContext) == noError
            || HIViewFlashDirtyArea(picturedWindow) != noError || HIViewFlashDirtyArea(NULL) != -5600) {
            printf("HIViewSetUpTextColor: %d; %u, then %u\n", (int)colored, enabledText, disabledText);
            failures++;
        }
        DisposeWindow(picturedWindow);
        CGImageRelease(halves);
        CGContextRelease(sourceContext);
        CGContextRelease(targetContext);
        CGColorSpaceRelease(imageSpace);
        // A view in a toolbar's place, which the window then owns.
        HIViewRef tools = NULL;
        HIScrollViewCreate(kHIScrollViewOptionsVertScroll, &tools);
        OSStatus nothingToShow = ShowHideWindowToolbar(tiled, true, false);
        OSStatus viewSet = HIWindowSetToolbarView(tiled, tools), viewShown = ShowHideWindowToolbar(tiled, true, false);
        Boolean viewVisible = IsWindowToolbarVisible(tiled);
        HIToolbarRef noToolbar = (HIToolbarRef)1;
        GetWindowToolbar(tiled, &noToolbar);
        Boolean viewKept = IsValidControlHandle(tools);
        HIWindowSetToolbarView(tiled, NULL);
        Boolean viewLeft = IsValidControlHandle(tools);
        if (tools == NULL || nothingToShow != -5615 || viewSet != noError || viewShown != noError || !viewVisible || noToolbar != NULL
            || !viewKept || viewLeft || IsWindowToolbarVisible(tiled)) {
            printf("HIWindowSetToolbarView: %d, %d, %d; kept %d, then %d\n", (int)nothingToShow, (int)viewSet, (int)viewShown,
                   viewKept, viewLeft);
            failures++;
        }
        // A menu's image, in the current port.
        MenuRef imaged = NewMenu(777, (ConstStr255Param)"\1i");
        Rect scrolled = { 0, 0, 60, 60 };
        RGBColor movedTo = { 1, 1, 1 }, movedFrom = { 0, 0, 0 }, erased = { 0, 0, 0 };
        CollapseWindow(tiled, 0);
        SetPort(GetWindowPort(tiled));
        PaintRect(&tileMark);
        OSStatus scroll = ScrollMenuImage(imaged, &scrolled, 0, 30, NULL);
        GetCPixel(15, 45, &movedTo);
        GetCPixel(15, 15, &movedFrom);
        OSStatus erase = EraseMenuBackground(imaged, &scrolled, NULL);
        GetCPixel(15, 45, &erased);
        SetPort(beforeTile);
        if (scroll != noError || erase != noError || movedTo.red != 0 || movedFrom.red != 0xFFFF || erased.red != 0xFFFF
            || EraseMenuBackground(NULL, &scrolled, NULL) != -5623 || EraseMenuBackground(imaged, NULL, NULL) != parameterError) {
            printf("ScrollMenuImage: %d, %d; %x, %x, %x\n", (int)scroll, (int)erase, movedTo.red, movedFrom.red, erased.red);
            failures++;
        }
        DisposeMenu(imaged);
        DisposeWindow(tiled);
    }
    {
        // Views of the program's own class, drawn and told of changes by events.
        extern void GetCPixel(short h, short v, RGBColor *color);
        EventTypeSpec ownKinds[] = {
            { kEventClassHIObject, kEventHIObjectConstruct }, { kEventClassHIObject, kEventHIObjectInitialize },
            { kEventClassHIObject, kEventHIObjectDestruct }, { kEventClassControl, kEventControlInitialize },
            { kEventClassControl, kEventControlDispose }, { kEventClassControl, kEventControlAddedSubControl },
            { kEventClassControl, kEventControlRemovingSubControl }, { kEventClassControl, kEventControlOwningWindowChanged },
            { kEventClassControl, kEventControlBoundsChanged }, { kEventClassControl, kEventControlValueFieldChanged },
            { kEventClassControl, kEventControlVisibilityChanged }, { kEventClassControl, kEventControlHitTest },
            { kEventClassControl, kEventControlTrack }, { kEventClassControl, kEventControlSetFocusPart },
            { kEventClassControl, kEventControlSetData }, { kEventClassControl, kEventControlGetData },
            { kEventClassControl, kEventControlDraw },
        };
        CFStringRef ownName = CFStringCreateWithCString(NULL, "org.tunki.own-view", kCFStringEncodingUTF8);
        CFStringRef viewName = CFStringCreateWithCString(NULL, "com.apple.hiview", kCFStringEncodingUTF8);
        HIObjectClassRef ownClass = NULL;
        HIObjectRef made[2] = { NULL, NULL };
        OSStatus ownRegistered = HIObjectRegisterSubclass(ownName, viewName, 0, NewEventHandlerUPP(OwnViewHandler),
                                                          sizeof ownKinds / sizeof *ownKinds, ownKinds, NULL, &ownClass);
        ownEvents[0] = 0;
        OSStatus ownMade = HIObjectCreate(ownName, NULL, &made[0]);
        char ownCreated[sizeof ownEvents];
        strcpy(ownCreated, ownEvents);
        HIObjectCreate(ownName, NULL, &made[1]);
        UInt32 declared = 0;
        GetControlFeatures((ControlRef)made[0], &declared);
        if (ownRegistered != noError || ownMade != noError || !made[0] || !made[1] || ownFeatures != 0x20040 || declared != 0x20042
            || strcmp(ownCreated, "construct:* init:* initialize:*")) {
            printf("HIObjectCreate: a program's view: %d, %d, features %x and %x, sent %s\n", (int)ownRegistered, (int)ownMade,
                   (unsigned)ownFeatures, (unsigned)declared, ownCreated);
            failures++;
        } else {
            HIViewRef outer = (HIViewRef)made[0], inner = (HIViewRef)made[1], ownContent = NULL;
            ((OwnView *)HIObjectDynamicCast(made[0], ownName))->name = 'a';
            ((OwnView *)HIObjectDynamicCast(made[1], ownName))->name = 'b';
            Rect ownBounds = { 100, 100, 400, 500 };
            WindowRef ownWindow = NULL;
            CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes | kWindowCompositingAttribute, &ownBounds, &ownWindow);
            ShowWindow(ownWindow);
            HIViewFindByID(HIViewGetRoot(ownWindow), kHIViewWindowContentID, &ownContent);
            HIRect outerFrame = { { 20, 30 }, { 200, 150 } }, innerFrame = { { 40, 50 }, { 60, 40 } };
            HIViewSetVisible(outer, true);
            HIViewSetVisible(inner, true);
            HIViewSetFrame(outer, &outerFrame);
            HIViewSetFrame(inner, &innerFrame);
            ownEvents[0] = 0;
            HIViewAddSubview(ownContent, outer);
            HIViewAddSubview(outer, inner);
            // Each is now its container's to release. Changing a view draws it at once.
            if (strcmp(ownEvents, "window:a added:a window:b draw:b")) {
                printf("HIViewAddSubview: a program's views were sent %s\n", ownEvents);
                failures++;
            }
            // Drawn in its own coordinates, and nothing outside it.
            GrafPtr beforeOwn = NULL;
            RGBColor ownMark = { 1, 1, 1 }, ownBeside = { 0, 0, 0 }, ownOuter = { 1, 1, 1 };
            RGBColor ownRed = { 0, 1, 1 }, ownBelowRed = { 0, 0, 0 };
            ownEvents[0] = 0;
            ownContexts = ownShapes = 0;
            HIViewSetNeedsDisplay(outer, true);
            HIViewRender(outer);
            GetPort(&beforeOwn);
            SetPort(GetWindowPort(ownWindow));
            GetCPixel(65, 85, &ownMark);
            GetCPixel(75, 95, &ownBeside);
            GetCPixel(25, 35, &ownOuter);
            GetCPixel(85, 95, &ownRed);
            GetCPixel(85, 105, &ownBelowRed);
            SetPort(beforeOwn);
            // The context's coordinates are the view's, downwards from its top: red 20 across and 10 down, white under
            // it, and what QuickDraw painted at the corner is still there.
            if (ownContexts == 0 || ownShapes == 0 || ownRed.red != 0xFFFF || ownRed.green != 0 || ownRed.blue != 0
                || ownBelowRed.red != 0xFFFF || ownBelowRed.green != 0xFFFF) {
                printf("kEventControlDraw's context: %d and %d shapes; %x %x %x, under it %x %x\n", ownContexts, ownShapes,
                       ownRed.red, ownRed.green, ownRed.blue, ownBelowRed.red, ownBelowRed.green);
                failures++;
            }
            if (strcmp(ownEvents, "draw:b") || ownMark.red != 0 || ownOuter.red != 0 || ownBeside.red != 0xFFFF) {
                printf("kEventControlDraw: sent %s; %x and %x, beside %x\n", ownEvents, ownMark.red, ownOuter.red, ownBeside.red);
                failures++;
            }
            // Its changes.
            ownEvents[0] = 0;
            innerFrame.origin.x = 45;
            HIViewSetFrame(inner, &innerFrame);
            HIViewSetFrame(inner, &innerFrame);
            HIViewSetMaximum(inner, 100);
            HIViewSetValue(inner, 50);
            HIViewSetValue(inner, 50);
            HIViewSetVisible(outer, false);
            HIViewSetVisible(outer, true);
            if (strncmp(ownEvents, "bounds:b ", 9) || ownArea.left != 45 || ownArea.top != 50 || ownArea.right != 105
                || !strstr(ownEvents, "value:b") || !strstr(ownEvents, "visible:b visible:a")) {
                printf("A program's view: its changes were sent as %s, at %d, %d\n", ownEvents, ownArea.left, ownArea.top);
                failures++;
            }
            // Asked where the mouse is, for its data, and for its shape.
            Point ownPoint = { 87, 70 };
            ControlPartCode ownPart = 0;
            ControlRef ownFound = FindControlUnderMouse(ownPoint, ownWindow, &ownPart);
            SInt32 ownValue = 77, ownRead = 0;
            Size ownSize = 0;
            OSErr ownSet = SetControlData(inner, 0, 'mine', sizeof ownValue, &ownValue);
            OSErr ownGot = GetControlData(inner, 0, 'mine', sizeof ownRead, &ownRead, &ownSize);
            RgnHandle ownRegion = NewRgn();
            OSStatus ownWhole = GetControlRegion(inner, kControlStructureMetaPart, ownRegion), ownNoPart = GetControlRegion(inner, 7, ownRegion);
            if (ownFound != inner || ownPart != 7 || ownPlace.h != 5 || ownPlace.v != 7 || ownSet != 0 || ownGot != 0 || ownRead != 77
                || ownSize != 4 || ownWhole != noError || ownNoPart != -30588) {
                printf("A program's view: part %d at %d, %d; data %d, %d, %d; regions %d, %d\n", ownPart, ownPlace.h, ownPlace.v,
                       ownSet, ownGot, (int)ownRead, (int)ownWhole, (int)ownNoPart);
                failures++;
            }
            DisposeRgn(ownRegion);
            // Clicked and focused.
            ownEvents[0] = 0;
            ControlPartCode ownClicked = HandleControlClick(inner, ownPoint, 0, NULL);
            char ownTracked[sizeof ownEvents];
            strcpy(ownTracked, ownEvents);
            ownEvents[0] = 0;
            OSStatus ownFocused = HIViewSetFocus(inner, 3, 0);
            ControlRef ownFocus = NULL;
            GetKeyboardFocus(ownWindow, &ownFocus);
            if (ownClicked != 7 || strcmp(ownTracked, "track:b") || ownFocused != noError || ownFocus != inner || !strstr(ownEvents, "focus:b")) {
                printf("A program's view: clicked %d, sent %s; focused %d, sent %s\n", ownClicked, ownTracked, (int)ownFocused, ownEvents);
                failures++;
            }
            ownEvents[0] = 0;
            DisposeWindow(ownWindow);
            if (!strstr(ownEvents, "dispose:a") || !strstr(ownEvents, "dispose:b") || !strstr(ownEvents, "destruct:a")
                || !strstr(ownEvents, "destruct:b") || strstr(ownEvents, "destruct:b") < strstr(ownEvents, "dispose:b")
                || HIObjectUnregisterClass(ownClass) != noError) {
                printf("DisposeWindow: a program's views were sent %s\n", ownEvents);
                failures++;
            }
        }
        CFRelease(ownName);
        CFRelease(viewName);
    }
    {
        // Controls of a class of event handlers, windows from what isn't documented, and the display.
        EventTypeSpec classKinds[] = { { kEventClassControl, kEventControlInitialize }, { kEventClassControl, kEventControlDispose } };
        CFStringRef classedName = CFStringCreateWithCString(NULL, "org.tunki.classed", kCFStringEncodingUTF8);
        ToolboxObjectClassRef classed = NULL;
        OSStatus classRegistered = RegisterToolboxObjectClass(classedName, NULL, 2, classKinds, NewEventHandlerUPP(ClassedControlHandler),
                                                              &classInitialized, &classed);
        Rect classContent = { 100, 100, 300, 400 }, classPlace = { 10, 20, 40, 90 }, classRead = { 0, 0, 0, 0 };
        WindowRef classWindow = NULL;
        CreateNewWindow(kDocumentWindowClass, kWindowStandardDocumentAttributes, &classContent, &classWindow);
        ControlDefSpec classSpec;
        classSpec.defType = kControlDefObjectClass;
        classSpec.u.classRef = classed;
        ControlRef classControl = NULL;
        OSStatus classMade = CreateCustomControl(classWindow, &classPlace, &classSpec, NULL, &classControl);
        OSStatus inUse = UnregisterToolboxObjectClass(classed);
        if (classControl) GetControlBounds(classControl, &classRead);
        Boolean classIn = classControl && GetControlOwner(classControl) == classWindow && IsControlVisible(classControl);
        CGDirectDisplayID greatest = 99;
        HIRect greatestBounds = { { 0, 0 }, { 0, 0 } };
        OSStatus greatestAnswer = HIWindowGetGreatestAreaDisplay(classWindow, kWindowStructureRgn, 1, &greatest, &greatestBounds);
        WindowRef fromNothing = classWindow;
        Collection described = NewCollection();
        OSStatus stored = StoreWindowIntoCollection(classWindow, described), unstored = CreateWindowFromCollection(described, &fromNothing);
        DisposeCollection(described);
        if (greatestAnswer != noError || greatest != 0 || greatestBounds.origin.y != GetMBarHeight() || greatestBounds.size.width <= 0
            || HIWindowGetGreatestAreaDisplay(classWindow, kWindowStructureRgn, 3, NULL, NULL) != parameterError
            || HIWindowGetGreatestAreaDisplay(NULL, kWindowStructureRgn, 1, NULL, NULL) != -5600) {
            printf("HIWindowGetGreatestAreaDisplay: %d, display %d, from %g\n", (int)greatestAnswer, (int)greatest, (double)greatestBounds.origin.y);
            failures++;
        }
        if (stored != -4 || unstored != -4 || fromNothing != NULL || CreateWindowFromResource(999, &fromNothing) != -192
            || StoreWindowIntoCollection(NULL, NULL) != -5600 || CreateWindowFromCollection(NULL, &fromNothing) != parameterError) {
            printf("StoreWindowIntoCollection: %d, %d\n", (int)stored, (int)unstored);
            failures++;
        }
        DisposeWindow(classWindow);
        OSStatus classGone = UnregisterToolboxObjectClass(classed);
        if (classRegistered != noError || classMade != noError || !classIn || classRead.top != 10 || classRead.right != 90
            || classInitialized != 1 || classCollections != 1 || classDisposed != 1 || inUse != -22081 || classGone != noError) {
            printf("RegisterToolboxObjectClass: %d, %d; in its window %d; initialized %d, with a collection %d, disposed %d; %d, then %d\n",
                   (int)classRegistered, (int)classMade, classIn, classInitialized, classCollections, classDisposed, (int)inUse, (int)classGone);
            failures++;
        }
        CFRelease(classedName);
        CFArrayRef serviceKeys = NULL;
        if (CopyServicesMenuCommandKeys(&serviceKeys) != noError || !serviceKeys || CFArrayGetCount(serviceKeys) != 0
            || CopyServicesMenuCommandKeys(NULL) != parameterError) {
            printf("CopyServicesMenuCommandKeys: no empty array\n");
            failures++;
        }
        if (serviceKeys) CFRelease(serviceKeys);
        // The about box, with the program's own strings; another replaces it.
        CFStringRef aboutKey = CFStringCreateWithCString(NULL, "HIAboutBoxName", kCFStringEncodingUTF8);
        CFStringRef aboutName = CFStringCreateWithCString(NULL, "Tested", kCFStringEncodingUTF8);
        const void *aboutKeys[] = { aboutKey }, *aboutValues[] = { aboutName };
        CFDictionaryRef aboutOptions = CFDictionaryCreate(NULL, aboutKeys, aboutValues, 1, &kCFTypeDictionaryKeyCallBacks,
                                                          &kCFTypeDictionaryValueCallBacks);
        OSStatus aboutShown = HIAboutBox(aboutOptions);
        WindowRef aboutBox = FrontWindow();
        Rect aboutBounds = { 0, 0, 0, 0 };
        WindowAttributes aboutAttributes = 0;
        if (aboutBox) {
            GetWindowBounds(aboutBox, kWindowContentRgn, &aboutBounds);
            GetWindowAttributes(aboutBox, &aboutAttributes);
        }
        OSStatus aboutAgain = HIAboutBox(NULL);
        WindowRef secondBox = FrontWindow();
        if (aboutShown != noError || !aboutBox || !IsWindowVisible(secondBox) || aboutBounds.right - aboutBounds.left != 300
            || !(aboutAttributes & kWindowCloseBoxAttribute) || aboutAgain != noError || !secondBox
            || GetNextWindow(secondBox) == aboutBox || HIAboutBox((CFDictionaryRef)aboutName) != parameterError) {
            printf("HIAboutBox: %d, then %d; %d wide\n", (int)aboutShown, (int)aboutAgain, aboutBounds.right - aboutBounds.left);
            failures++;
        }
        if (secondBox) DisposeWindow(secondBox);
        CFRelease(aboutOptions);
        CFRelease(aboutKey);
        CFRelease(aboutName);
    }
#endif
    printf("%s\n", failures ? "FAIL" : "ok");
    return failures != 0;
}
