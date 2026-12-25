/* <assert.h> has to take effect each time it is included, since NDEBUG may
 * have changed in between: this lets the header that includes this file be
 * read again. The assert macro itself is in _inlines/assert.h. */
#undef _SYSROOT_USR_INCLUDE_ASSERT_H_
