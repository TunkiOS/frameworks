// The file list of Navigation Services' dialogs: the List Manager's calls
// that take a Point or a Cell by value, which Swift's C functions can't pass
// as the processors' C conventions do, and the list's definition procedure,
// which is called with a Cell. A row's data is a byte of flags, then the
// name in Mac OS Roman.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <stddef.h>
#include <stdint.h>

typedef struct { int16_t v, h; } Point;
typedef Point Cell;
typedef struct { int16_t top, left, bottom, right; } Rect;
typedef struct OpaqueListRecord **ListHandle;
typedef void (*ListDefinition)(short message, unsigned char selected, Rect *bounds, Cell cell, short offset, short length,
                               ListHandle list);
typedef struct {
    uint32_t defType;
    ListDefinition userProc;
} ListDefSpec;

extern int32_t CreateCustomList(const Rect *view, const Rect *dataBounds, Point cellSize, const ListDefSpec *spec, void *window,
                                unsigned char drawIt, unsigned char hasGrow, unsigned char scrollHoriz, unsigned char scrollVert,
                                ListHandle *list);
extern unsigned char LClick(Point where, uint16_t modifiers, ListHandle list);
extern void LSetCell(const void *data, short length, Cell cell, ListHandle list);
extern void LGetCell(void *data, short *length, Cell cell, ListHandle list);
extern void LSetSelect(unsigned char setIt, Cell cell, ListHandle list);
extern unsigned char LGetSelect(unsigned char next, Cell *cell, ListHandle list);
extern void EraseRect(const Rect *bounds);
extern void InvertRect(const Rect *bounds);
extern void MoveTo(short h, short v);
extern void DrawText(const void *text, short firstByte, short byteCount);
extern void TextMode(short mode);

enum { drawMessage = 1, hiliteMessage = 2, userProcedure = 0, sourceOr = 1, grayishTextOr = 49, dimmedRow = 1 };

// Draws a row: its name, gray for a row that can't be selected, and
// inverted for a selected one.
static void drawRow(short message, unsigned char selected, Rect *bounds, Cell cell, short offset, short length,
                    ListHandle list) {
    (void)offset;
    (void)length;
    if (bounds == NULL) return;
    if (message == hiliteMessage) {
        InvertRect(bounds);
        return;
    }
    if (message != drawMessage) return;
    unsigned char data[256];
    short held = sizeof data;
    LGetCell(data, &held, cell, list);
    EraseRect(bounds);
    if (held > 1) {
        TextMode((data[0] & dimmedRow) != 0 ? grayishTextOr : sourceOr);
        MoveTo(bounds->left + 6, bounds->bottom - 4);
        DrawText(data, 1, held - 1);
        TextMode(sourceOr);
    }
    if (selected) InvertRect(bounds);
}

// A list of one column and no rows yet, with a vertical scroll bar, in a
// window; rows are as high as given and as wide as the view.
__attribute__((visibility("hidden")))
int32_t NavFileListNew(const Rect *view, int32_t rowHeight, void *window, ListHandle *list) {
    Rect noRows = { 0, 0, 0, 1 };
    Point cellSize = { (int16_t)rowHeight, 0 };
    ListDefSpec spec = { userProcedure, drawRow };
    return CreateCustomList(view, &noRows, cellSize, &spec, window, 1, 0, 0, 1, list);
}

// A click at a place in the window's coordinates; true for a double click.
__attribute__((visibility("hidden")))
int32_t NavFileListClick(ListHandle list, const Point *where, int32_t modifiers) {
    return LClick(*where, (uint16_t)modifiers, list) != 0;
}

__attribute__((visibility("hidden")))
void NavFileListSetRow(ListHandle list, int32_t row, const void *data, int32_t length) {
    Cell cell = { (int16_t)row, 0 };
    LSetCell(data, (short)length, cell, list);
}

__attribute__((visibility("hidden")))
void NavFileListSelectRow(ListHandle list, int32_t row, int32_t selected) {
    Cell cell = { (int16_t)row, 0 };
    LSetSelect(selected != 0, cell, list);
}

// The first selected row at or after one; -1 for none.
__attribute__((visibility("hidden")))
int32_t NavFileListSelectedRow(ListHandle list, int32_t from) {
    Cell cell = { (int16_t)from, 0 };
    return LGetSelect(1, &cell, list) ? cell.v : -1;
}
#endif
