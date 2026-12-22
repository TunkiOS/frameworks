#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INNotebookItemType : NSInteger;
typedef enum INNotebookItemType INNotebookItemType;

/// What can be in a notebook.
enum API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos) INNotebookItemType : NSInteger {
    /// It isn't known.
    INNotebookItemTypeUnknown = 0,
    /// Note.
    INNotebookItemTypeNote,
    /// Task list.
    INNotebookItemTypeTaskList,
    /// Task.
    INNotebookItemTypeTask
};

#ifdef __cplusplus
}
#endif
