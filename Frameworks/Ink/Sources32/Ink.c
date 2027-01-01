// InkTextBounds, which gives a rectangle back by value, as Swift's C
// functions can't the way the processors' C conventions do.
#if !defined(__APPLE__) && !defined(__LP64__)
typedef struct { float x, y, width, height; } HIRect;

// InkTextBounds: an empty rectangle, as there is no Ink text object.
HIRect InkTextBounds(void *iTextRef) {
    (void)iTextRef;
    return (HIRect){ 0, 0, 0, 0 };
}
#endif
