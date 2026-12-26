// The sizes the 32-bit SDK gives the records of HIToolboxDeclared32.h and
// HIToolboxPortableTypes32.h, checked where they are compiled.
// Written by Scripts/hitoolbox-placeholders.py: do not edit.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <HIToolbox/HIToolbox.h>

_Static_assert(sizeof(struct TXNTextBoxOptionsData) == 20, "struct TXNTextBoxOptionsData");
_Static_assert(_Alignof(struct TXNTextBoxOptionsData) == 2, "struct TXNTextBoxOptionsData");
_Static_assert(sizeof(TXNTextBoxOptionsData) == 20, "TXNTextBoxOptionsData");
_Static_assert(_Alignof(TXNTextBoxOptionsData) == 2, "TXNTextBoxOptionsData");
_Static_assert(sizeof(struct Picture) == 10, "struct Picture");
_Static_assert(_Alignof(struct Picture) == 2, "struct Picture");
_Static_assert(sizeof(Picture) == 10, "Picture");
_Static_assert(_Alignof(Picture) == 2, "Picture");
#endif
