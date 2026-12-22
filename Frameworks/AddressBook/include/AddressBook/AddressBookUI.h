#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <AddressBook/ABPeoplePickerView.h>
#include <AddressBook/ABPersonView.h>
#include <AddressBook/ABActions.h>
#else
#include <AddressBook/ABPeoplePickerC.h>
#include <AddressBook/ABActionsC.h>
#endif
