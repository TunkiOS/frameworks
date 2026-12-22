#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <AddressBook/ABTypedefs.h>
#include <AddressBook/ABGlobals.h>
#include <AddressBook/ABAddressBook.h>
#include <AddressBook/ABRecord.h>
#include <AddressBook/ABGroup.h>
#include <AddressBook/ABPerson.h>
#include <AddressBook/ABImageLoading.h>
#include <AddressBook/ABSearchElement.h>
#include <AddressBook/ABMultiValue.h>
#else
#include <AddressBook/ABTypedefs.h>
#include <AddressBook/ABGlobalsC.h>
#include <AddressBook/ABAddressBookC.h>
#include <AddressBook/ABActionsC.h>
#endif
