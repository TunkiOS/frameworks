/* The C standard's assert macro of <assert.h>, defined anew on every
 * inclusion according to NDEBUG (so this file has no include guard). */
#undef assert
#ifdef NDEBUG
/* Disabled: the expression is not evaluated. */
#define assert(e) ((void)0)
#else
/* A void expression that does nothing when e holds. Otherwise it reports
 * e's text and where it stands, and ends the program. */
#define assert(e) \
    ((e) ? (void)0 : __assert_rtn(__func__, __ASSERT_FILE_NAME, __LINE__, #e))
#endif
