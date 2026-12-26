/*
 * Lists made of links inside their own elements. See queue(3).
 *
 *   SLIST   one way, the smallest
 *   STAILQ  one way, with an end to add to
 *   LIST    an element can be taken out without looking for it
 *   TAILQ   that, an end to add to, and both directions
 *
 * These are the macros of queue(3); macOS has a few more. The names of the
 * structures' members are macOS's, since programs use them directly.
 *
 * In the last two an element knows where the pointer to it is kept: in the
 * element before it, or in the head.
 */
#ifndef _SYSROOT_SYS_QUEUE_H
#define _SYSROOT_SYS_QUEUE_H

#include <sys/cdefs.h>

/* One way. */

#define SLIST_HEAD(name, type) struct name { struct type *slh_first; }
#define SLIST_HEAD_INITIALIZER(head) { 0 }
#define SLIST_ENTRY(type) struct { struct type *sle_next; }

#define SLIST_FIRST(head) ((head)->slh_first)
#define SLIST_NEXT(element, field) ((element)->field.sle_next)
#define SLIST_EMPTY(head) (!SLIST_FIRST(head))
#define SLIST_INIT(head) do { SLIST_FIRST(head) = 0; } while (0)

#define SLIST_FOREACH(each, head, field) \
    for ((each) = SLIST_FIRST(head); (each); (each) = SLIST_NEXT(each, field))
#define SLIST_FOREACH_SAFE(each, head, field, after) \
    for ((each) = SLIST_FIRST(head); (each) && ((after) = SLIST_NEXT(each, field), 1); (each) = (after))

#define SLIST_INSERT_HEAD(head, element, field) do { \
    SLIST_NEXT(element, field) = SLIST_FIRST(head); \
    SLIST_FIRST(head) = (element); \
} while (0)
#define SLIST_INSERT_AFTER(place, element, field) do { \
    SLIST_NEXT(element, field) = SLIST_NEXT(place, field); \
    SLIST_NEXT(place, field) = (element); \
} while (0)

#define SLIST_REMOVE_HEAD(head, field) do { \
    SLIST_FIRST(head) = SLIST_NEXT(SLIST_FIRST(head), field); \
} while (0)
/* The element has to be in the list. */
#define SLIST_REMOVE(head, element, type, field) do { \
    struct type **_sysroot_link = &SLIST_FIRST(head); \
    while (*_sysroot_link != (element)) _sysroot_link = &SLIST_NEXT(*_sysroot_link, field); \
    *_sysroot_link = SLIST_NEXT(element, field); \
} while (0)

/* One way, with an end: the head has the address of the link to fill next. */

#define STAILQ_HEAD(name, type) struct name { struct type *stqh_first; struct type **stqh_last; }
#define STAILQ_HEAD_INITIALIZER(head) { 0, &(head).stqh_first }
#define STAILQ_ENTRY(type) struct { struct type *stqe_next; }

#define STAILQ_FIRST(head) ((head)->stqh_first)
#define STAILQ_NEXT(element, field) ((element)->field.stqe_next)
#define STAILQ_EMPTY(head) (!STAILQ_FIRST(head))
#define STAILQ_LAST(head, type, field) \
    (STAILQ_EMPTY(head) ? (struct type *)0 \
                        : (struct type *)(void *)((char *)(head)->stqh_last - __builtin_offsetof(struct type, field.stqe_next)))
#define STAILQ_INIT(head) do { \
    STAILQ_FIRST(head) = 0; \
    (head)->stqh_last = &STAILQ_FIRST(head); \
} while (0)

#define STAILQ_FOREACH(each, head, field) \
    for ((each) = STAILQ_FIRST(head); (each); (each) = STAILQ_NEXT(each, field))
#define STAILQ_FOREACH_SAFE(each, head, field, after) \
    for ((each) = STAILQ_FIRST(head); (each) && ((after) = STAILQ_NEXT(each, field), 1); (each) = (after))

#define STAILQ_INSERT_HEAD(head, element, field) do { \
    if (STAILQ_EMPTY(head)) (head)->stqh_last = &STAILQ_NEXT(element, field); \
    STAILQ_NEXT(element, field) = STAILQ_FIRST(head); \
    STAILQ_FIRST(head) = (element); \
} while (0)
#define STAILQ_INSERT_TAIL(head, element, field) do { \
    STAILQ_NEXT(element, field) = 0; \
    *(head)->stqh_last = (element); \
    (head)->stqh_last = &STAILQ_NEXT(element, field); \
} while (0)
#define STAILQ_INSERT_AFTER(head, place, element, field) do { \
    if (!STAILQ_NEXT(place, field)) (head)->stqh_last = &STAILQ_NEXT(element, field); \
    STAILQ_NEXT(element, field) = STAILQ_NEXT(place, field); \
    STAILQ_NEXT(place, field) = (element); \
} while (0)

#define STAILQ_REMOVE_HEAD(head, field) do { \
    STAILQ_FIRST(head) = STAILQ_NEXT(STAILQ_FIRST(head), field); \
    if (STAILQ_EMPTY(head)) (head)->stqh_last = &STAILQ_FIRST(head); \
} while (0)
#define STAILQ_REMOVE(head, element, type, field) do { \
    struct type **_sysroot_link = &STAILQ_FIRST(head); \
    while (*_sysroot_link != (element)) _sysroot_link = &STAILQ_NEXT(*_sysroot_link, field); \
    *_sysroot_link = STAILQ_NEXT(element, field); \
    if (!*_sysroot_link) (head)->stqh_last = _sysroot_link; \
} while (0)

/* The second list's elements go to the end of the first; it is empty then. */
#define STAILQ_CONCAT(head, other) do { \
    if (!STAILQ_EMPTY(other)) { \
        *(head)->stqh_last = STAILQ_FIRST(other); \
        (head)->stqh_last = (other)->stqh_last; \
        STAILQ_INIT(other); \
    } \
} while (0)

/* Both ways, without an end. */

#define LIST_HEAD(name, type) struct name { struct type *lh_first; }
#define LIST_HEAD_INITIALIZER(head) { 0 }
#define LIST_ENTRY(type) struct { struct type *le_next; struct type **le_prev; }

#define LIST_FIRST(head) ((head)->lh_first)
#define LIST_NEXT(element, field) ((element)->field.le_next)
#define LIST_EMPTY(head) (!LIST_FIRST(head))
#define LIST_INIT(head) do { LIST_FIRST(head) = 0; } while (0)

#define LIST_FOREACH(each, head, field) \
    for ((each) = LIST_FIRST(head); (each); (each) = LIST_NEXT(each, field))
#define LIST_FOREACH_SAFE(each, head, field, after) \
    for ((each) = LIST_FIRST(head); (each) && ((after) = LIST_NEXT(each, field), 1); (each) = (after))

/* The element where a link points now, which then follows the element. */
#define _SYSROOT_LIST_INSERT(where, element, field) do { \
    (element)->field.le_prev = (where); \
    LIST_NEXT(element, field) = *(element)->field.le_prev; \
    if (LIST_NEXT(element, field)) \
        LIST_NEXT(element, field)->field.le_prev = &LIST_NEXT(element, field); \
    *(element)->field.le_prev = (element); \
} while (0)
#define LIST_INSERT_HEAD(head, element, field) _SYSROOT_LIST_INSERT(&LIST_FIRST(head), element, field)
#define LIST_INSERT_AFTER(place, element, field) _SYSROOT_LIST_INSERT(&LIST_NEXT(place, field), element, field)
#define LIST_INSERT_BEFORE(place, element, field) _SYSROOT_LIST_INSERT((place)->field.le_prev, element, field)

#define LIST_REMOVE(element, field) do { \
    if (LIST_NEXT(element, field)) \
        LIST_NEXT(element, field)->field.le_prev = (element)->field.le_prev; \
    *(element)->field.le_prev = LIST_NEXT(element, field); \
} while (0)

/* Both ways, with an end. A head and an entry are laid out alike, a pointer
 * to an element and then the address of one, so that what comes before an
 * element is found from the address of the pointer to it: that is the start
 * of an entry or of the head, and the address after it leads one further
 * back. Before the first element that gives what follows the last: none. */

struct _sysroot_tailq_links {
    void *_sysroot_after;
    void **_sysroot_link;
} __attribute__((__may_alias__));
#define _SYSROOT_TAILQ_BEFORE(address, name) \
    ((__typeof__(((struct name *)0)->tqh_first))*((struct _sysroot_tailq_links *)(void *)(address))->_sysroot_link)

#define TAILQ_HEAD(name, type) struct name { struct type *tqh_first; struct type **tqh_last; }
#define TAILQ_HEAD_INITIALIZER(head) { 0, &(head).tqh_first }
#define TAILQ_ENTRY(type) struct { struct type *tqe_next; struct type **tqe_prev; }

#define TAILQ_FIRST(head) ((head)->tqh_first)
#define TAILQ_LAST(head, name) _SYSROOT_TAILQ_BEFORE((head)->tqh_last, name)
#define TAILQ_NEXT(element, field) ((element)->field.tqe_next)
#define TAILQ_PREV(element, name, field) _SYSROOT_TAILQ_BEFORE((element)->field.tqe_prev, name)
#define TAILQ_EMPTY(head) (!TAILQ_FIRST(head))
#define TAILQ_INIT(head) do { \
    TAILQ_FIRST(head) = 0; \
    (head)->tqh_last = &TAILQ_FIRST(head); \
} while (0)

#define TAILQ_FOREACH(each, head, field) \
    for ((each) = TAILQ_FIRST(head); (each); (each) = TAILQ_NEXT(each, field))
#define TAILQ_FOREACH_SAFE(each, head, field, after) \
    for ((each) = TAILQ_FIRST(head); (each) && ((after) = TAILQ_NEXT(each, field), 1); (each) = (after))
#define TAILQ_FOREACH_REVERSE(each, head, name, field) \
    for ((each) = TAILQ_LAST(head, name); (each); (each) = TAILQ_PREV(each, name, field))
#define TAILQ_FOREACH_REVERSE_SAFE(each, head, name, field, after) \
    for ((each) = TAILQ_LAST(head, name); (each) && ((after) = TAILQ_PREV(each, name, field), 1); (each) = (after))

#define TAILQ_INSERT_HEAD(head, element, field) do { \
    TAILQ_NEXT(element, field) = TAILQ_FIRST(head); \
    if (TAILQ_NEXT(element, field)) \
        TAILQ_NEXT(element, field)->field.tqe_prev = &TAILQ_NEXT(element, field); \
    else \
        (head)->tqh_last = &TAILQ_NEXT(element, field); \
    (element)->field.tqe_prev = &TAILQ_FIRST(head); \
    TAILQ_FIRST(head) = (element); \
} while (0)
#define TAILQ_INSERT_TAIL(head, element, field) do { \
    TAILQ_NEXT(element, field) = 0; \
    (element)->field.tqe_prev = (head)->tqh_last; \
    *(head)->tqh_last = (element); \
    (head)->tqh_last = &TAILQ_NEXT(element, field); \
} while (0)
#define TAILQ_INSERT_AFTER(head, place, element, field) do { \
    TAILQ_NEXT(element, field) = TAILQ_NEXT(place, field); \
    if (TAILQ_NEXT(element, field)) \
        TAILQ_NEXT(element, field)->field.tqe_prev = &TAILQ_NEXT(element, field); \
    else \
        (head)->tqh_last = &TAILQ_NEXT(element, field); \
    (element)->field.tqe_prev = &TAILQ_NEXT(place, field); \
    TAILQ_NEXT(place, field) = (element); \
} while (0)
#define TAILQ_INSERT_BEFORE(place, element, field) do { \
    TAILQ_NEXT(element, field) = (place); \
    (element)->field.tqe_prev = (place)->field.tqe_prev; \
    *(element)->field.tqe_prev = (element); \
    (place)->field.tqe_prev = &TAILQ_NEXT(element, field); \
} while (0)

#define TAILQ_REMOVE(head, element, field) do { \
    if (TAILQ_NEXT(element, field)) \
        TAILQ_NEXT(element, field)->field.tqe_prev = (element)->field.tqe_prev; \
    else \
        (head)->tqh_last = (element)->field.tqe_prev; \
    *(element)->field.tqe_prev = TAILQ_NEXT(element, field); \
} while (0)

#define TAILQ_CONCAT(head, other, field) do { \
    if (!TAILQ_EMPTY(other)) { \
        TAILQ_FIRST(other)->field.tqe_prev = (head)->tqh_last; \
        *(head)->tqh_last = TAILQ_FIRST(other); \
        (head)->tqh_last = (other)->tqh_last; \
        TAILQ_INIT(other); \
    } \
} while (0)

#endif
