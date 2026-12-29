// XCTest's Objective-C interface, as far as this repository declares it: what the
// Swift overlay in Overlays/XCTest is written over. The README lists what is left out.
#pragma once
#import <Foundation/Foundation.h>
#import <XCTest/XCTestErrors.h>
#import <XCTest/XCAbstractTest.h>
#import <XCTest/XCTActivity.h>
#import <XCTest/XCTAttachmentLifetime.h>
#import <XCTest/XCTAttachment.h>
#import <XCTest/XCTSourceCodeContext.h>
#import <XCTest/XCTIssue.h>
#import <XCTest/XCTExpectedFailure.h>
#import <XCTest/XCTContext.h>
#import <XCTest/XCTestCase.h>
#import <XCTest/XCTestAssertionsImpl.h>
#import <XCTest/XCTestExpectation.h>
#import <XCTest/XCTWaiter.h>
#import <XCTest/XCTestCase+AsynchronousTesting.h>
// The classes of UI tests are XCUIAutomation's; a program that imports XCTest has them too.
#import <XCUIAutomation/XCUIAutomation.h>
