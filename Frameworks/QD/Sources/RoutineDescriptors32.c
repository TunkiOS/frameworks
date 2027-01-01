// The universal procedure pointers of QuickDraw that Graphite leaves out. One
// is the routine's own address here: making one gives the routine back,
// disposing of one does nothing, and invoking one calls the routine.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stdint.h>

typedef int32_t (*QDStdGlyphsProcPtr)(void *dataStream, unsigned long size);
typedef void (*QDJShieldCursorProcPtr)(short left, short top, short right, short bottom);
typedef void (*DragGrayRgnProcPtr)(void);

/// Gives a routine that draws glyphs for a port, to be called through InvokeQDStdGlyphsUPP.
QDStdGlyphsProcPtr NewQDStdGlyphsUPP(QDStdGlyphsProcPtr userRoutine) { return userRoutine; }
/// Ends the use of a glyph routine's pointer.
void DisposeQDStdGlyphsUPP(QDStdGlyphsProcPtr userUPP) { (void)userUPP; }
/// Calls a glyph routine, and gives its result.
int32_t InvokeQDStdGlyphsUPP(void *dataStream, unsigned long size, QDStdGlyphsProcPtr userUPP) { return userUPP(dataStream, size); }

/// Gives a routine that hides the cursor in a rectangle, to be called through InvokeQDJShieldCursorUPP.
QDJShieldCursorProcPtr NewQDJShieldCursorUPP(QDJShieldCursorProcPtr userRoutine) { return userRoutine; }
/// Ends the use of a cursor routine's pointer.
void DisposeQDJShieldCursorUPP(QDJShieldCursorProcPtr userUPP) { (void)userUPP; }
/// Calls a cursor routine with a rectangle's edges.
void InvokeQDJShieldCursorUPP(short left, short top, short right, short bottom, QDJShieldCursorProcPtr userUPP) { userUPP(left, top, right, bottom); }

/// Gives a routine that is called while a gray outline is dragged, to be called through InvokeDragGrayRgnUPP.
DragGrayRgnProcPtr NewDragGrayRgnUPP(DragGrayRgnProcPtr userRoutine) { return userRoutine; }
/// Ends the use of a dragging routine's pointer.
void DisposeDragGrayRgnUPP(DragGrayRgnProcPtr userUPP) { (void)userUPP; }
/// Calls a dragging routine.
void InvokeDragGrayRgnUPP(DragGrayRgnProcPtr userUPP) { userUPP(); }

#endif
