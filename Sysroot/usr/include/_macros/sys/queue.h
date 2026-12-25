/* Function-like macros of <sys/queue.h>: the BSD linked lists and queues
 * (man 3 queue). */
#ifndef _SYSROOT_MACROS_SYS_QUEUE_H_
#define _SYSROOT_MACROS_SYS_QUEUE_H_

/* The value of x, with a hint to the optimizer that it is rarely nonzero. */
#ifndef __improbable
#define __improbable(x) __builtin_expect((long)(x), 0L)
#endif

/* From the address of a member to the struct type that contains it. */
#define __sysroot_owner(link, type, member) \
    ((struct type *)(void *)((char *)(link) - __builtin_offsetof(struct type, member)))

/* Exchange two lvalues of one type. */
#define __sysroot_exchange(type, x, y) \
    do { \
        type __sysroot_held = (x); \
        (x) = (y); \
        (y) = __sysroot_held; \
    } while (0)

/* Singly-linked lists. The head points to the first element and each
 * element to the next; the last holds a null pointer. */
#define SLIST_HEAD(name, type) \
    struct name { \
        struct type *slh_first; \
    }
#define SLIST_ENTRY(type) \
    struct { \
        struct type *sle_next; \
    }
#define SLIST_HEAD_INITIALIZER(head) { 0 }
#define SLIST_FIRST(head) ((head)->slh_first)
#define SLIST_NEXT(elm, field) ((elm)->field.sle_next)
#define SLIST_EMPTY(head) (!SLIST_FIRST(head))

#define SLIST_INIT(head) \
    do { \
        SLIST_FIRST(head) = 0; \
    } while (0)

/* Traversal. The _SAFE form reads the next element into tvar before the
 * body runs, so the body may remove or free var. The _PREVPTR form keeps in
 * varp the address of the pointer that led to var. */
#define SLIST_FOREACH(var, head, field) \
    for ((var) = SLIST_FIRST(head); (var); (var) = SLIST_NEXT(var, field))
#define SLIST_FOREACH_SAFE(var, head, field, tvar) \
    for ((var) = SLIST_FIRST(head); \
         (var) && ((tvar) = SLIST_NEXT(var, field), 1); \
         (var) = (tvar))
#define SLIST_FOREACH_PREVPTR(var, varp, head, field) \
    for ((varp) = &SLIST_FIRST(head); \
         ((var) = *(varp)) != 0; \
         (varp) = &SLIST_NEXT(var, field))

/* Insertion after an element and at the head. */
#define SLIST_INSERT_AFTER(slistelm, elm, field) \
    do { \
        SLIST_NEXT(elm, field) = SLIST_NEXT(slistelm, field); \
        SLIST_NEXT(slistelm, field) = (elm); \
    } while (0)
#define SLIST_INSERT_HEAD(head, elm, field) \
    do { \
        SLIST_NEXT(elm, field) = SLIST_FIRST(head); \
        SLIST_FIRST(head) = (elm); \
    } while (0)

/* Removal: of the element after elm, of the first, and of any, which is
 * searched for from the head. */
#define SLIST_REMOVE_AFTER(elm, field) \
    do { \
        SLIST_NEXT(elm, field) = SLIST_NEXT(SLIST_NEXT(elm, field), field); \
    } while (0)
#define SLIST_REMOVE_HEAD(head, field) \
    do { \
        SLIST_FIRST(head) = SLIST_NEXT(SLIST_FIRST(head), field); \
    } while (0)
#define SLIST_REMOVE(head, elm, type, field) \
    do { \
        struct type **__sysroot_link = &SLIST_FIRST(head); \
        while (*__sysroot_link != (elm)) \
            __sysroot_link = &SLIST_NEXT(*__sysroot_link, field); \
        *__sysroot_link = SLIST_NEXT(*__sysroot_link, field); \
    } while (0)

/* Singly-linked tail queues. The head also holds the address of the
 * pointer that ends the queue: its own first pointer when it is empty, and
 * otherwise the last element's next pointer. */
#define STAILQ_HEAD(name, type) \
    struct name { \
        struct type *stqh_first; \
        struct type **stqh_last; \
    }
#define STAILQ_ENTRY(type) \
    struct { \
        struct type *stqe_next; \
    }
#define STAILQ_HEAD_INITIALIZER(head) { 0, &(head).stqh_first }
#define STAILQ_FIRST(head) ((head)->stqh_first)
#define STAILQ_NEXT(elm, field) ((elm)->field.stqe_next)
#define STAILQ_EMPTY(head) (!STAILQ_FIRST(head))
#define STAILQ_LAST(head, type, field) \
    (STAILQ_EMPTY(head) ? (struct type *)0 \
     : __sysroot_owner((head)->stqh_last, type, field.stqe_next))

#define STAILQ_INIT(head) \
    do { \
        STAILQ_FIRST(head) = 0; \
        (head)->stqh_last = &STAILQ_FIRST(head); \
    } while (0)

/* Traversal, as for the lists above. */
#define STAILQ_FOREACH(var, head, field) \
    for ((var) = STAILQ_FIRST(head); (var); (var) = STAILQ_NEXT(var, field))
#define STAILQ_FOREACH_SAFE(var, head, field, tvar) \
    for ((var) = STAILQ_FIRST(head); \
         (var) && ((tvar) = STAILQ_NEXT(var, field), 1); \
         (var) = (tvar))

/* Move every element of head2 to the end of head1. */
#define STAILQ_CONCAT(head1, head2) \
    do { \
        if (!STAILQ_EMPTY(head2)) { \
            *(head1)->stqh_last = STAILQ_FIRST(head2); \
            (head1)->stqh_last = (head2)->stqh_last; \
            STAILQ_INIT(head2); \
        } \
    } while (0)

/* Insertion after an element, at the head and at the tail. */
#define STAILQ_INSERT_AFTER(head, tqelm, elm, field) \
    do { \
        STAILQ_NEXT(elm, field) = STAILQ_NEXT(tqelm, field); \
        STAILQ_NEXT(tqelm, field) = (elm); \
        if (!STAILQ_NEXT(elm, field)) \
            (head)->stqh_last = &STAILQ_NEXT(elm, field); \
    } while (0)
#define STAILQ_INSERT_HEAD(head, elm, field) \
    do { \
        STAILQ_NEXT(elm, field) = STAILQ_FIRST(head); \
        STAILQ_FIRST(head) = (elm); \
        if (!STAILQ_NEXT(elm, field)) \
            (head)->stqh_last = &STAILQ_NEXT(elm, field); \
    } while (0)
#define STAILQ_INSERT_TAIL(head, elm, field) \
    do { \
        STAILQ_NEXT(elm, field) = 0; \
        *(head)->stqh_last = (elm); \
        (head)->stqh_last = &STAILQ_NEXT(elm, field); \
    } while (0)

/* Removal: of the element after elm, of the first, and of any. */
#define STAILQ_REMOVE_AFTER(head, elm, field) \
    do { \
        STAILQ_NEXT(elm, field) = STAILQ_NEXT(STAILQ_NEXT(elm, field), field); \
        if (!STAILQ_NEXT(elm, field)) \
            (head)->stqh_last = &STAILQ_NEXT(elm, field); \
    } while (0)
#define STAILQ_REMOVE_HEAD(head, field) \
    do { \
        STAILQ_FIRST(head) = STAILQ_NEXT(STAILQ_FIRST(head), field); \
        if (STAILQ_EMPTY(head)) \
            (head)->stqh_last = &STAILQ_FIRST(head); \
    } while (0)
#define STAILQ_REMOVE(head, elm, type, field) \
    do { \
        struct type **__sysroot_link = &STAILQ_FIRST(head); \
        while (*__sysroot_link != (elm)) \
            __sysroot_link = &STAILQ_NEXT(*__sysroot_link, field); \
        *__sysroot_link = STAILQ_NEXT(*__sysroot_link, field); \
        if (!*__sysroot_link) \
            (head)->stqh_last = __sysroot_link; \
    } while (0)

/* Exchange the contents of two queues. An empty one ends at its own head. */
#define STAILQ_SWAP(head1, head2, type) \
    do { \
        __sysroot_exchange(struct type *, (head1)->stqh_first, (head2)->stqh_first); \
        __sysroot_exchange(struct type **, (head1)->stqh_last, (head2)->stqh_last); \
        if (STAILQ_EMPTY(head1)) \
            (head1)->stqh_last = &STAILQ_FIRST(head1); \
        if (STAILQ_EMPTY(head2)) \
            (head2)->stqh_last = &STAILQ_FIRST(head2); \
    } while (0)

/* Lists. Each element also holds the address of the pointer that points to
 * it, in the head or in the element before, so it can leave the list
 * without a search. */
#define LIST_HEAD(name, type) \
    struct name { \
        struct type *lh_first; \
    }
#define LIST_ENTRY(type) \
    struct { \
        struct type *le_next; \
        struct type **le_prev; \
    }
#define LIST_HEAD_INITIALIZER(head) { 0 }
#define LIST_FIRST(head) ((head)->lh_first)
#define LIST_NEXT(elm, field) ((elm)->field.le_next)
#define LIST_EMPTY(head) (!LIST_FIRST(head))

#define LIST_INIT(head) \
    do { \
        LIST_FIRST(head) = 0; \
    } while (0)

/* Traversal, as for the lists above. */
#define LIST_FOREACH(var, head, field) \
    for ((var) = LIST_FIRST(head); (var); (var) = LIST_NEXT(var, field))
#define LIST_FOREACH_SAFE(var, head, field, tvar) \
    for ((var) = LIST_FIRST(head); \
         (var) && ((tvar) = LIST_NEXT(var, field), 1); \
         (var) = (tvar))

/* Put elm where the pointer link points, ahead of what was there. */
#define __sysroot_list_link(link, elm, field) \
    do { \
        LIST_NEXT(elm, field) = (link); \
        if (LIST_NEXT(elm, field)) \
            LIST_NEXT(elm, field)->field.le_prev = &LIST_NEXT(elm, field); \
        (elm)->field.le_prev = &(link); \
        (link) = (elm); \
    } while (0)

/* Insertion after an element, before one, and at the head. */
#define LIST_INSERT_AFTER(listelm, elm, field) \
    __sysroot_list_link(LIST_NEXT(listelm, field), elm, field)
#define LIST_INSERT_HEAD(head, elm, field) \
    __sysroot_list_link(LIST_FIRST(head), elm, field)
#define LIST_INSERT_BEFORE(listelm, elm, field) \
    do { \
        LIST_NEXT(elm, field) = (listelm); \
        (elm)->field.le_prev = (listelm)->field.le_prev; \
        *(elm)->field.le_prev = (elm); \
        (listelm)->field.le_prev = &LIST_NEXT(elm, field); \
    } while (0)

/* Removal of any element. */
#define LIST_REMOVE(elm, field) \
    do { \
        if (LIST_NEXT(elm, field)) \
            LIST_NEXT(elm, field)->field.le_prev = (elm)->field.le_prev; \
        *(elm)->field.le_prev = LIST_NEXT(elm, field); \
    } while (0)

/* Exchange the contents of two lists. */
#define LIST_SWAP(head1, head2, type, field) \
    do { \
        __sysroot_exchange(struct type *, LIST_FIRST(head1), LIST_FIRST(head2)); \
        if (LIST_FIRST(head1)) \
            LIST_FIRST(head1)->field.le_prev = &LIST_FIRST(head1); \
        if (LIST_FIRST(head2)) \
            LIST_FIRST(head2)->field.le_prev = &LIST_FIRST(head2); \
    } while (0)

/* Tail queues. Doubly linked like the lists, with the address of the
 * pointer that ends the queue in the head. */
#define TAILQ_HEAD(name, type) \
    struct name { \
        struct type *tqh_first; \
        struct type **tqh_last; \
        TRACEBUF \
    }
#define TAILQ_ENTRY(type) \
    struct { \
        struct type *tqe_next; \
        struct type **tqe_prev; \
        TRACEBUF \
    }
#define TAILQ_HEAD_INITIALIZER(head) { 0, &(head).tqh_first }
#define TAILQ_FIRST(head) ((head)->tqh_first)
#define TAILQ_NEXT(elm, field) ((elm)->field.tqe_next)
#define TAILQ_EMPTY(head) (!TAILQ_FIRST(head))

/* A head and an entry have the same shape: a forward pointer, then the
 * address of a forward pointer. So the address of any forward pointer can
 * be read as a struct headname, and following its second member twice gives
 * the element one step back, or null at the front of the queue. */
#define __sysroot_tailq_back(link, headname) \
    (*((struct headname *)(void *)(link))->tqh_last)
#define TAILQ_LAST(head, headname) \
    __sysroot_tailq_back((head)->tqh_last, headname)
#define TAILQ_PREV(elm, headname, field) \
    __sysroot_tailq_back((elm)->field.tqe_prev, headname)

#define TAILQ_INIT(head) \
    do { \
        TAILQ_FIRST(head) = 0; \
        (head)->tqh_last = &TAILQ_FIRST(head); \
    } while (0)

/* Traversal in either direction. After a loop that ran to its end var is
 * null. */
#define TAILQ_FOREACH(var, head, field) \
    for ((var) = TAILQ_FIRST(head); (var); (var) = TAILQ_NEXT(var, field))
#define TAILQ_FOREACH_SAFE(var, head, field, tvar) \
    for ((var) = TAILQ_FIRST(head); \
         (var) && ((tvar) = TAILQ_NEXT(var, field), 1); \
         (var) = (tvar))
#define TAILQ_FOREACH_REVERSE(var, head, headname, field) \
    for ((var) = TAILQ_LAST(head, headname); \
         (var); \
         (var) = TAILQ_PREV(var, headname, field))
#define TAILQ_FOREACH_REVERSE_SAFE(var, head, headname, field, tvar) \
    for ((var) = TAILQ_LAST(head, headname); \
         (var) && ((tvar) = TAILQ_PREV(var, headname, field), 1); \
         (var) = (tvar))

/* Move every element of head2 to the end of head1. */
#define TAILQ_CONCAT(head1, head2, field) \
    do { \
        if (!TAILQ_EMPTY(head2)) { \
            TAILQ_FIRST(head2)->field.tqe_prev = (head1)->tqh_last; \
            *(head1)->tqh_last = TAILQ_FIRST(head2); \
            (head1)->tqh_last = (head2)->tqh_last; \
            TAILQ_INIT(head2); \
        } \
    } while (0)

/* Record link as what points back from the element at next, or from the
 * head when next is null. */
#define __sysroot_tailq_back_to(head, next, link, field) \
    do { \
        if (next) \
            (next)->field.tqe_prev = (link); \
        else \
            (head)->tqh_last = (link); \
    } while (0)

/* Insertion after an element, before one, at the head and at the tail. */
#define TAILQ_INSERT_AFTER(head, listelm, elm, field) \
    do { \
        TAILQ_NEXT(elm, field) = TAILQ_NEXT(listelm, field); \
        (elm)->field.tqe_prev = &TAILQ_NEXT(listelm, field); \
        __sysroot_tailq_back_to(head, TAILQ_NEXT(elm, field), &TAILQ_NEXT(elm, field), field); \
        TAILQ_NEXT(listelm, field) = (elm); \
    } while (0)
#define TAILQ_INSERT_BEFORE(listelm, elm, field) \
    do { \
        TAILQ_NEXT(elm, field) = (listelm); \
        (elm)->field.tqe_prev = (listelm)->field.tqe_prev; \
        *(elm)->field.tqe_prev = (elm); \
        (listelm)->field.tqe_prev = &TAILQ_NEXT(elm, field); \
    } while (0)
#define TAILQ_INSERT_HEAD(head, elm, field) \
    do { \
        TAILQ_NEXT(elm, field) = TAILQ_FIRST(head); \
        (elm)->field.tqe_prev = &TAILQ_FIRST(head); \
        __sysroot_tailq_back_to(head, TAILQ_NEXT(elm, field), &TAILQ_NEXT(elm, field), field); \
        TAILQ_FIRST(head) = (elm); \
    } while (0)
#define TAILQ_INSERT_TAIL(head, elm, field) \
    do { \
        TAILQ_NEXT(elm, field) = 0; \
        (elm)->field.tqe_prev = (head)->tqh_last; \
        *(head)->tqh_last = (elm); \
        (head)->tqh_last = &TAILQ_NEXT(elm, field); \
    } while (0)

/* Removal of any element. */
#define TAILQ_REMOVE(head, elm, field) \
    do { \
        __sysroot_tailq_back_to(head, TAILQ_NEXT(elm, field), (elm)->field.tqe_prev, field); \
        *(elm)->field.tqe_prev = TAILQ_NEXT(elm, field); \
    } while (0)

/* Exchange the contents of two queues. */
#define TAILQ_SWAP(head1, head2, type, field) \
    do { \
        __sysroot_exchange(struct type *, (head1)->tqh_first, (head2)->tqh_first); \
        __sysroot_exchange(struct type **, (head1)->tqh_last, (head2)->tqh_last); \
        __sysroot_tailq_back_to(head1, TAILQ_FIRST(head1), &TAILQ_FIRST(head1), field); \
        __sysroot_tailq_back_to(head2, TAILQ_FIRST(head2), &TAILQ_FIRST(head2), field); \
    } while (0)

/* Circular queues. The head and the elements form a ring: the head holds
 * the first and the last element, and the pointers that leave either end
 * hold the head's address, so a traversal ends at the head, not at null. */
#define CIRCLEQ_HEAD(name, type) \
    struct name { \
        struct type *cqh_first; \
        struct type *cqh_last; \
    }
#define CIRCLEQ_ENTRY(type) \
    struct { \
        struct type *cqe_next; \
        struct type *cqe_prev; \
    }
#define CIRCLEQ_FIRST(head) ((head)->cqh_first)
#define CIRCLEQ_LAST(head) ((head)->cqh_last)
#define CIRCLEQ_NEXT(elm, field) ((elm)->field.cqe_next)
#define CIRCLEQ_PREV(elm, field) ((elm)->field.cqe_prev)

/* The head's address in an element pointer's type, as the end marker. */
#define __sysroot_circleq_end(head) \
    ((__typeof__(CIRCLEQ_FIRST(head)))(void *)(head))
#define CIRCLEQ_EMPTY(head) (CIRCLEQ_FIRST(head) == __sysroot_circleq_end(head))
#define CIRCLEQ_FOREACH(var, head, field) \
    for ((var) = CIRCLEQ_FIRST(head); \
         (var) != __sysroot_circleq_end(head); \
         (var) = CIRCLEQ_NEXT(var, field))

#define CIRCLEQ_INIT(head) \
    do { \
        CIRCLEQ_FIRST(head) = __sysroot_circleq_end(head); \
        CIRCLEQ_LAST(head) = __sysroot_circleq_end(head); \
    } while (0)

/* Point the ring's neighbours before and after, either of which may be the
 * head, at a new next and a new previous element. */
#define __sysroot_circleq_join(head, before, after, newnext, newprev, field) \
    do { \
        if ((before) == __sysroot_circleq_end(head)) \
            CIRCLEQ_FIRST(head) = (newnext); \
        else \
            CIRCLEQ_NEXT(before, field) = (newnext); \
        if ((after) == __sysroot_circleq_end(head)) \
            CIRCLEQ_LAST(head) = (newprev); \
        else \
            CIRCLEQ_PREV(after, field) = (newprev); \
    } while (0)

/* Insertion after an element, before one, at the head and at the tail. */
#define CIRCLEQ_INSERT_AFTER(head, listelm, elm, field) \
    do { \
        CIRCLEQ_NEXT(elm, field) = CIRCLEQ_NEXT(listelm, field); \
        CIRCLEQ_PREV(elm, field) = (listelm); \
        __sysroot_circleq_join(head, CIRCLEQ_PREV(elm, field), CIRCLEQ_NEXT(elm, field), elm, elm, field); \
    } while (0)
#define CIRCLEQ_INSERT_BEFORE(head, listelm, elm, field) \
    do { \
        CIRCLEQ_NEXT(elm, field) = (listelm); \
        CIRCLEQ_PREV(elm, field) = CIRCLEQ_PREV(listelm, field); \
        __sysroot_circleq_join(head, CIRCLEQ_PREV(elm, field), CIRCLEQ_NEXT(elm, field), elm, elm, field); \
    } while (0)
#define CIRCLEQ_INSERT_HEAD(head, elm, field) \
    do { \
        CIRCLEQ_NEXT(elm, field) = CIRCLEQ_FIRST(head); \
        CIRCLEQ_PREV(elm, field) = __sysroot_circleq_end(head); \
        __sysroot_circleq_join(head, CIRCLEQ_PREV(elm, field), CIRCLEQ_NEXT(elm, field), elm, elm, field); \
    } while (0)
#define CIRCLEQ_INSERT_TAIL(head, elm, field) \
    do { \
        CIRCLEQ_NEXT(elm, field) = __sysroot_circleq_end(head); \
        CIRCLEQ_PREV(elm, field) = CIRCLEQ_LAST(head); \
        __sysroot_circleq_join(head, CIRCLEQ_PREV(elm, field), CIRCLEQ_NEXT(elm, field), elm, elm, field); \
    } while (0)

/* Removal of any element. */
#define CIRCLEQ_REMOVE(head, elm, field) \
    do { \
        __sysroot_circleq_join(head, CIRCLEQ_PREV(elm, field), CIRCLEQ_NEXT(elm, field), \
            CIRCLEQ_NEXT(elm, field), CIRCLEQ_PREV(elm, field), field); \
    } while (0)

#endif
