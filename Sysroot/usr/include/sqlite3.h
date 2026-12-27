/* SQLite, the database in a file: what most programs call of it. See
 * https://www.sqlite.org/c3ref/intro.html. */
#ifndef _SYSROOT_SQLITE3_H
#define _SYSROOT_SQLITE3_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct sqlite3 sqlite3;
typedef struct sqlite3_stmt sqlite3_stmt;
typedef struct sqlite3_value sqlite3_value;
typedef struct sqlite3_context sqlite3_context;
typedef struct sqlite3_blob sqlite3_blob;
typedef struct sqlite3_backup sqlite3_backup;
typedef long long int sqlite3_int64;
typedef unsigned long long int sqlite3_uint64;
typedef const char *sqlite3_filename;

/* What frees a value when SQLite is done with it. Two stand for no function:
 * the value stays as it is, or SQLite is to copy it. */
typedef void (*sqlite3_destructor_type)(void *);
#define SQLITE_STATIC ((sqlite3_destructor_type)0)
#define SQLITE_TRANSIENT ((sqlite3_destructor_type)-1)

/* What the functions give. */
#define SQLITE_OK 0
#define SQLITE_ERROR 1
#define SQLITE_INTERNAL 2
#define SQLITE_PERM 3
#define SQLITE_ABORT 4
#define SQLITE_BUSY 5
#define SQLITE_LOCKED 6
#define SQLITE_NOMEM 7
#define SQLITE_READONLY 8
#define SQLITE_INTERRUPT 9
#define SQLITE_IOERR 10
#define SQLITE_CORRUPT 11
#define SQLITE_NOTFOUND 12
#define SQLITE_FULL 13
#define SQLITE_CANTOPEN 14
#define SQLITE_PROTOCOL 15
#define SQLITE_EMPTY 16
#define SQLITE_SCHEMA 17
#define SQLITE_TOOBIG 18
#define SQLITE_CONSTRAINT 19
#define SQLITE_MISMATCH 20
#define SQLITE_MISUSE 21
#define SQLITE_NOLFS 22
#define SQLITE_AUTH 23
#define SQLITE_FORMAT 24
#define SQLITE_RANGE 25
#define SQLITE_NOTADB 26
#define SQLITE_NOTICE 27
#define SQLITE_WARNING 28
#define SQLITE_ROW 100
#define SQLITE_DONE 101

/* Kinds of values. */
#define SQLITE_INTEGER 1
#define SQLITE_FLOAT 2
#define SQLITE_TEXT 3
#define SQLITE_BLOB 4
#define SQLITE_NULL 5

/* How to open a database. */
#define SQLITE_OPEN_READONLY 0x00000001
#define SQLITE_OPEN_READWRITE 0x00000002
#define SQLITE_OPEN_CREATE 0x00000004
#define SQLITE_OPEN_URI 0x00000040
#define SQLITE_OPEN_MEMORY 0x00000080
#define SQLITE_OPEN_NOMUTEX 0x00008000
#define SQLITE_OPEN_FULLMUTEX 0x00010000
#define SQLITE_OPEN_SHAREDCACHE 0x00020000
#define SQLITE_OPEN_PRIVATECACHE 0x00040000

/* The text a function of the program's takes, and what is so of it. */
#define SQLITE_UTF8 1
#define SQLITE_DETERMINISTIC 0x000000800

/* How much of the log a checkpoint waits for. */
#define SQLITE_CHECKPOINT_PASSIVE 0
#define SQLITE_CHECKPOINT_FULL 1
#define SQLITE_CHECKPOINT_RESTART 2
#define SQLITE_CHECKPOINT_TRUNCATE 3

/* The library. */
const char *sqlite3_libversion(void);
int sqlite3_libversion_number(void);
int sqlite3_threadsafe(void);
void sqlite3_free(void *);

/* A connection to a database. */
int sqlite3_open(const char *filename, sqlite3 **database);
int sqlite3_open_v2(const char *filename, sqlite3 **database, int flags, const char *system);
int sqlite3_close(sqlite3 *);
int sqlite3_close_v2(sqlite3 *);
int sqlite3_exec(sqlite3 *, const char *sql, int (*row)(void *, int, char **, char **), void *context, char **error);
int sqlite3_extended_result_codes(sqlite3 *, int on);
int sqlite3_errcode(sqlite3 *);
int sqlite3_extended_errcode(sqlite3 *);
const char *sqlite3_errmsg(sqlite3 *);
const char *sqlite3_errstr(int);
sqlite3_int64 sqlite3_last_insert_rowid(sqlite3 *);
int sqlite3_changes(sqlite3 *);
int sqlite3_total_changes(sqlite3 *);
void sqlite3_interrupt(sqlite3 *);
int sqlite3_busy_timeout(sqlite3 *, int milliseconds);
int sqlite3_get_autocommit(sqlite3 *);
int sqlite3_db_readonly(sqlite3 *, const char *name);
sqlite3_filename sqlite3_db_filename(sqlite3 *, const char *name);
int sqlite3_wal_autocheckpoint(sqlite3 *, int pages);
int sqlite3_wal_checkpoint_v2(sqlite3 *, const char *name, int mode, int *pages, int *done);

/* A statement. */
int sqlite3_prepare_v2(sqlite3 *, const char *sql, int bytes, sqlite3_stmt **statement, const char **rest);
int sqlite3_step(sqlite3_stmt *);
int sqlite3_reset(sqlite3_stmt *);
int sqlite3_finalize(sqlite3_stmt *);
const char *sqlite3_sql(sqlite3_stmt *);
char *sqlite3_expanded_sql(sqlite3_stmt *);
sqlite3 *sqlite3_db_handle(sqlite3_stmt *);

/* The values of a statement's parameters, the first being 1. */
int sqlite3_bind_blob(sqlite3_stmt *, int index, const void *, int bytes, void (*free)(void *));
int sqlite3_bind_double(sqlite3_stmt *, int index, double);
int sqlite3_bind_int(sqlite3_stmt *, int index, int);
int sqlite3_bind_int64(sqlite3_stmt *, int index, sqlite3_int64);
int sqlite3_bind_null(sqlite3_stmt *, int index);
int sqlite3_bind_text(sqlite3_stmt *, int index, const char *, int bytes, void (*free)(void *));
int sqlite3_bind_zeroblob(sqlite3_stmt *, int index, int bytes);
int sqlite3_bind_parameter_count(sqlite3_stmt *);
int sqlite3_bind_parameter_index(sqlite3_stmt *, const char *name);
const char *sqlite3_bind_parameter_name(sqlite3_stmt *, int index);
int sqlite3_clear_bindings(sqlite3_stmt *);

/* The columns of a row, the first being 0. */
int sqlite3_column_count(sqlite3_stmt *);
const char *sqlite3_column_name(sqlite3_stmt *, int column);
int sqlite3_column_type(sqlite3_stmt *, int column);
const void *sqlite3_column_blob(sqlite3_stmt *, int column);
int sqlite3_column_bytes(sqlite3_stmt *, int column);
double sqlite3_column_double(sqlite3_stmt *, int column);
int sqlite3_column_int(sqlite3_stmt *, int column);
sqlite3_int64 sqlite3_column_int64(sqlite3_stmt *, int column);
const unsigned char *sqlite3_column_text(sqlite3_stmt *, int column);

/* Functions and orders of the program's own. */
int sqlite3_create_function_v2(sqlite3 *, const char *name, int arguments, int encoding, void *data,
                               void (*call)(sqlite3_context *, int, sqlite3_value **),
                               void (*step)(sqlite3_context *, int, sqlite3_value **),
                               void (*final)(sqlite3_context *), void (*destroy)(void *));
int sqlite3_create_window_function(sqlite3 *, const char *name, int arguments, int encoding, void *data,
                                   void (*step)(sqlite3_context *, int, sqlite3_value **),
                                   void (*final)(sqlite3_context *), void (*value)(sqlite3_context *),
                                   void (*inverse)(sqlite3_context *, int, sqlite3_value **), void (*destroy)(void *));
int sqlite3_create_collation_v2(sqlite3 *, const char *name, int encoding, void *data,
                                int (*compare)(void *, int, const void *, int, const void *), void (*destroy)(void *));
void *sqlite3_user_data(sqlite3_context *);
void *sqlite3_aggregate_context(sqlite3_context *, int bytes);
const void *sqlite3_value_blob(sqlite3_value *);
int sqlite3_value_bytes(sqlite3_value *);
double sqlite3_value_double(sqlite3_value *);
sqlite3_int64 sqlite3_value_int64(sqlite3_value *);
const unsigned char *sqlite3_value_text(sqlite3_value *);
int sqlite3_value_type(sqlite3_value *);
void sqlite3_result_blob(sqlite3_context *, const void *, int bytes, void (*free)(void *));
void sqlite3_result_double(sqlite3_context *, double);
void sqlite3_result_error(sqlite3_context *, const char *, int bytes);
void sqlite3_result_int64(sqlite3_context *, sqlite3_int64);
void sqlite3_result_null(sqlite3_context *);
void sqlite3_result_text(sqlite3_context *, const char *, int bytes, void (*free)(void *));
void sqlite3_result_zeroblob(sqlite3_context *, int bytes);

/* Part of a value at a time. */
int sqlite3_blob_open(sqlite3 *, const char *database, const char *table, const char *column, sqlite3_int64 row,
                      int write, sqlite3_blob **blob);
int sqlite3_blob_reopen(sqlite3_blob *, sqlite3_int64 row);
int sqlite3_blob_close(sqlite3_blob *);
int sqlite3_blob_bytes(sqlite3_blob *);
int sqlite3_blob_read(sqlite3_blob *, void *, int bytes, int offset);
int sqlite3_blob_write(sqlite3_blob *, const void *, int bytes, int offset);

/* A copy of a database, made while it is used. */
sqlite3_backup *sqlite3_backup_init(sqlite3 *to, const char *to_name, sqlite3 *from, const char *from_name);
int sqlite3_backup_step(sqlite3_backup *, int pages);
int sqlite3_backup_finish(sqlite3_backup *);
int sqlite3_backup_remaining(sqlite3_backup *);
int sqlite3_backup_pagecount(sqlite3_backup *);

#ifdef __cplusplus
}
#endif

#endif
