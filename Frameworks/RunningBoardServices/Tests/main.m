// The classes of RunningBoardServices, called through this project's headers. Every check holds for Apple's framework on macOS 27.0
// too, but those under `ours`: Apple's asks the system's service, which refuses the made-up attributes here, and this one has no
// service to ask.
#import <RunningBoardServices/RunningBoardServices.h>
#import <unistd.h>

static int passed, failed;
#define CHECK(condition) do { if (condition) passed++; else { failed++; printf("line %d: %s\n", __LINE__, #condition); } } while (0)

/// The reason of the exception that a block raises, or nil if it raises none.
static NSString *raised(void (^block)(void)) {
    @try {
        block();
    } @catch (NSException *exception) {
        return [NSString stringWithFormat:@"%@: %@", exception.name, exception.reason];
    }
    return nil;
}
static NSString *without(NSString *text, id object) {
    return [text stringByReplacingOccurrencesOfString:[NSString stringWithFormat:@"%p", object] withString:@"ADDRESS"];
}

static void testTargets(void) {
    RBSTarget *target = [RBSTarget targetWithPid:4242], *same = [RBSTarget targetWithPid:4242];
    CHECK(target != same && [target isEqual:same] && target.hash == same.hash && target.hash == 4242);
    CHECK(![target isEqual:[RBSTarget targetWithPid:4243]] && ![target isEqual:@"4242"] && ![target isEqual:nil]);
    CHECK([target.description isEqual:@"4242"] && [target.shortDescription isEqual:@"4242"] && target.environment == nil && !target.isSystem);
    CHECK([without(target.debugDescription, target) isEqual:@"<RBSTarget: ADDRESS; pid: 4242; identity: (null); environment: (null)>"]);
    CHECK([target copy] == target && [RBSTarget conformsToProtocol:@protocol(NSCopying)]);

    RBSTarget *part = [RBSTarget targetWithPid:77 environmentIdentifier:@"env.one"];
    CHECK([part.description isEqual:@"77<env.one>"] && [part.shortDescription isEqual:@"77<env.one>"] && [part.environment isEqual:@"env.one"]);
    CHECK([part isEqual:[RBSTarget targetWithPid:77 environmentIdentifier:@"env.one"]] && ![part isEqual:[RBSTarget targetWithPid:77]]);
    CHECK(![part isEqual:[RBSTarget targetWithPid:77 environmentIdentifier:@"env.two"]] && part.hash == (77 ^ @"env.one".hash));
    CHECK([[RBSTarget targetWithPid:77 environmentIdentifier:nil] isEqual:[RBSTarget targetWithPid:77]]);
    CHECK([without(part.debugDescription, part) isEqual:@"<RBSTarget: ADDRESS; pid: 77; identity: (null); environment: env.one>"]);
    CHECK([[RBSTarget targetWithPid:5 environmentIdentifier:@""].description isEqual:@"5<>"]);
    NSMutableString *changing = [@"mut" mutableCopy];
    RBSTarget *kept = [RBSTarget targetWithPid:5 environmentIdentifier:changing];
    [changing appendString:@"X"];
    CHECK([kept.environment isEqual:@"mut"]);

    RBSTarget *own = RBSTarget.currentProcess;
    CHECK(own == RBSTarget.currentProcess && [own isEqual:[RBSTarget targetWithPid:getpid()]] && own.hash == (NSUInteger)getpid() && !own.isSystem);
    CHECK([own.description isEqual:@(getpid()).stringValue]);

    RBSTarget *system = RBSTarget.systemTarget;
    CHECK(system == RBSTarget.systemTarget && system.isSystem && system.hash == 0 && system.environment == nil);
    CHECK([system.description isEqual:@"system"] && [system.shortDescription isEqual:@"system"] && ![system isEqual:[RBSTarget targetWithPid:1]]);
    CHECK([without(system.debugDescription, system) isEqual:@"<RBSTarget: ADDRESS; pid: (n/a); identity: (null); environment: (null)>"]);

    for (NSNumber *number in @[@0, @-1, @-2, @(INT_MIN)]) {
        CHECK([raised(^{ [RBSTarget targetWithPid:number.intValue]; }) isEqual:@"NSInternalInconsistencyException: must specify a valid pid"]);
        CHECK([raised(^{ [RBSTarget targetWithPid:number.intValue environmentIdentifier:@"e"]; }) isEqual:@"NSInternalInconsistencyException: must specify a valid pid"]);
    }
    CHECK(raised(^{ [RBSTarget targetWithPid:1]; }) == nil);
    CHECK([raised(^{ (void)[[RBSTarget alloc] init]; }) isEqual:@"NSInternalInconsistencyException: -init is not allowed on RBSTarget"]);
    CHECK([raised(^{ (void)[RBSTarget new]; }) isEqual:@"NSInternalInconsistencyException: -init is not allowed on RBSTarget"]);
    // Making one with a class method leaves `init` forbidden afterwards.
    CHECK(raised(^{ (void)[[RBSTarget alloc] init]; }) != nil);
}

static void testAttributes(void) {
    RBSDomainAttribute *attribute = [RBSDomainAttribute attributeWithDomain:@"d.o" name:@"N"], *same = [RBSDomainAttribute attributeWithDomain:@"d.o" name:@"N"];
    CHECK([attribute.domain isEqual:@"d.o"] && [attribute.name isEqual:@"N"] && attribute.sourceEnvironment == nil && [attribute.fullyQualifiedName isEqual:@"d.o.N"]);
    CHECK(attribute != same && [attribute isEqual:same] && attribute.hash == same.hash && attribute.hash == (@"d.o".hash ^ @"N".hash));
    CHECK(![attribute isEqual:[RBSDomainAttribute attributeWithDomain:@"d.o" name:@"M"]] && ![attribute isEqual:[RBSDomainAttribute attributeWithDomain:@"d" name:@"N"]]);
    CHECK(![attribute isEqual:@"d.o.N"] && ![attribute isEqual:nil] && [attribute copy] == attribute);
    CHECK([attribute.description isEqual:@"<RBSDomainAttribute| domain:\"d.o\" name:\"N\" sourceEnvironment:\"(null)\">"]);
    CHECK([attribute isKindOfClass:RBSAttribute.class] && [RBSAttribute conformsToProtocol:@protocol(NSCopying)]);

    RBSDomainAttribute *sourced = [RBSDomainAttribute attributeWithDomain:@"d.o" name:@"N" sourceEnvironment:@"src"];
    CHECK([sourced.sourceEnvironment isEqual:@"src"] && [sourced.fullyQualifiedName isEqual:@"d.o.N"] && ![sourced isEqual:attribute]);
    CHECK(sourced.hash == (@"d.o".hash ^ @"N".hash ^ @"src".hash) && [sourced isEqual:[RBSDomainAttribute attributeWithDomain:@"d.o" name:@"N" sourceEnvironment:@"src"]]);
    CHECK([sourced.description isEqual:@"<RBSDomainAttribute| domain:\"d.o\" name:\"N\" sourceEnvironment:\"src\">"]);

    RBSDomainAttribute *empty = [RBSDomainAttribute attributeWithDomain:nil name:nil];
    CHECK(empty != nil && empty.domain == nil && empty.name == nil && empty.fullyQualifiedName == nil && empty.hash == 0);
    CHECK([empty.description isEqual:@"<RBSDomainAttribute| domain:\"(null)\" name:\"(null)\" sourceEnvironment:\"(null)\">"]);
    CHECK([empty isEqual:[RBSDomainAttribute attributeWithDomain:nil name:nil]]);
    CHECK([RBSDomainAttribute attributeWithDomain:nil name:@"n"].fullyQualifiedName == nil);
    CHECK([[RBSDomainAttribute attributeWithDomain:@"d" name:@""].fullyQualifiedName isEqual:@"d"]);
    CHECK([RBSDomainAttribute attributeWithDomain:@"" name:@"n"].fullyQualifiedName == nil && [RBSDomainAttribute attributeWithDomain:@"a/" name:@"b c"].fullyQualifiedName == nil);
    NSString *reason = raised(^{ (void)[RBSDomainAttribute attributeWithDomain:@"d" name:nil].fullyQualifiedName; });
    CHECK([reason hasPrefix:@"NSInvalidArgumentException: "] && [reason hasSuffix:@"nil argument"]);

    NSMutableString *changing = [@"dom" mutableCopy];
    RBSDomainAttribute *kept = [RBSDomainAttribute attributeWithDomain:changing name:changing];
    [changing appendString:@"X"];
    CHECK([kept.domain isEqual:@"dom"] && [kept.name isEqual:@"dom"]);
    kept.domain = @"changed";
    kept.name = @"Name2";
    kept.sourceEnvironment = @"there";
    CHECK([kept.domain isEqual:@"changed"] && [kept.name isEqual:@"Name2"] && [kept.fullyQualifiedName isEqual:@"changed.Name2"] && [kept.sourceEnvironment isEqual:@"there"]);
    kept.domain = changing;
    [changing appendString:@"Y"];
    CHECK([kept.domain isEqual:@"domX"]);

    CHECK([raised(^{ (void)[[RBSAttribute alloc] init]; }) isEqual:@"NSInternalInconsistencyException: -init is not allowed on RBSAttribute"]);
    CHECK([raised(^{ (void)[[RBSDomainAttribute alloc] init]; }) isEqual:@"NSInternalInconsistencyException: -init is not allowed on RBSAttribute"]);
    CHECK([raised(^{ (void)[RBSDomainAttribute new]; }) isEqual:@"NSInternalInconsistencyException: -init is not allowed on RBSAttribute"]);
}

static BOOL refused(RBSAssertion *assertion, NSInteger code, NSString *reason) {
    NSError *error;
    BOOL taken = [assertion acquireWithError:&error];
    return !taken && [error.domain isEqual:RBSAssertionErrorDomain] && error.code == code && (!reason || [error.localizedFailureReason isEqual:reason]) &&
           [error.userInfo.allKeys isEqual:@[NSLocalizedFailureReasonErrorKey]];
}

static void testAssertions(BOOL ours) {
    RBSDomainAttribute *attribute = [RBSDomainAttribute attributeWithDomain:@"org.example.test" name:@"Thing"];
    NSMutableArray *list = [@[attribute] mutableCopy];
    NSMutableString *why = [@"why" mutableCopy];
    RBSAssertion *assertion = [[RBSAssertion alloc] initWithExplanation:why target:RBSTarget.currentProcess attributes:list];
    [list removeAllObjects];
    [why appendString:@"?"];
    CHECK([assertion.explanation isEqual:@"why"] && assertion.target == RBSTarget.currentProcess && assertion.attributes.count == 1 && assertion.attributes[0] == attribute);
    CHECK(!assertion.isValid);

    // Ended before it was taken: it can't be taken any more, and ending it again works.
    NSError *error;
    CHECK([assertion invalidateWithError:&error] && !assertion.isValid && error == nil);
    CHECK(refused(assertion, 1, @"Assertion has already been invalidated") && !assertion.isValid);
    CHECK(refused(assertion, 1, @"Assertion has already been invalidated"));
    [assertion invalidate];
    CHECK([assertion invalidateWithError:NULL] && ![assertion acquireWithError:NULL]);

    // One that asks for nothing is refused, and has ended by that.
    for (NSArray *none in @[@[], NSNull.null]) {
        RBSAssertion *empty = [[RBSAssertion alloc] initWithExplanation:@"empty" target:RBSTarget.currentProcess attributes:none == (id)NSNull.null ? nil : none];
        CHECK(none == (id)NSNull.null ? empty.attributes == nil : empty.attributes.count == 0);
        CHECK(refused(empty, 2, @"Cannot acquire an assertion with no attributes") && !empty.isValid);
        CHECK(refused(empty, 1, @"Assertion has already been invalidated"));
    }

    // Another process, and the system: refused here because there is no service, and by Apple's because the attribute is made up.
    for (RBSTarget *target in @[[RBSTarget targetWithPid:1], RBSTarget.systemTarget]) {
        RBSAssertion *foreign = [[RBSAssertion alloc] initWithExplanation:@"other" target:target attributes:@[attribute]];
        CHECK(refused(foreign, 2, ours ? @"Only the process that asks can be the target here" : nil) && !foreign.isValid);
        CHECK(refused(foreign, 1, @"Assertion has already been invalidated"));
    }

    CHECK([raised(^{ (void)[[RBSAssertion alloc] initWithExplanation:@"e" target:nil attributes:@[attribute]]; }) isEqual:@"NSInternalInconsistencyException: Invalid parameter not satisfying: target"]);
    CHECK([raised(^{ (void)[[RBSAssertion alloc] initWithExplanation:nil target:RBSTarget.currentProcess attributes:@[attribute]]; })
        isEqual:@"NSInternalInconsistencyException: Invalid parameter not satisfying: explanation"]);
    CHECK([raised(^{ (void)[[RBSAssertion alloc] initWithExplanation:nil target:nil attributes:nil]; }) isEqual:@"NSInternalInconsistencyException: Invalid parameter not satisfying: target"]);
    CHECK([raised(^{ (void)[[RBSAssertion alloc] init]; }) isEqual:@"NSInternalInconsistencyException: -init is not allowed on RBSAssertion"]);

    RBSAssertion *held = [[RBSAssertion alloc] initWithExplanation:@"work" target:RBSTarget.currentProcess attributes:@[attribute]];
    if (!ours) {
        // Apple's service knows no such attribute.
        CHECK(refused(held, 2, nil) && !held.isValid && refused(held, 1, nil));
        return;
    }
    error = nil;
    CHECK([held acquireWithError:&error] && error == nil && held.isValid);
    CHECK([held acquireWithError:NULL] && held.isValid);
    [held invalidate];
    CHECK(!held.isValid && refused(held, 1, @"Assertion has already been invalidated"));

    RBSAssertion *byNumber = [[RBSAssertion alloc] initWithExplanation:@"work" target:[RBSTarget targetWithPid:getpid() environmentIdentifier:@"part"] attributes:@[attribute, attribute]];
    CHECK([byNumber acquireWithError:NULL] && byNumber.isValid && [byNumber invalidateWithError:&error] && !byNumber.isValid);

    // Taken and ended from many threads at once: it ends ended, and is never taken after it ended.
    RBSAssertion *shared = [[RBSAssertion alloc] initWithExplanation:@"shared" target:RBSTarget.currentProcess attributes:@[attribute]];
    dispatch_apply(64, dispatch_get_global_queue(0, 0), ^(size_t index) {
        if (index % 8 == 7) [shared invalidate]; else [shared acquireWithError:NULL];
        (void)[RBSTarget targetWithPid:(pid_t)index + 1];
        (void)[RBSDomainAttribute attributeWithDomain:@"d" name:@"n"];
    });
    CHECK(!shared.isValid && ![shared acquireWithError:NULL]);
    CHECK(raised(^{ (void)[[RBSTarget alloc] init]; }) != nil);
}

static void testNames(void) {
    CHECK([RBSAssertionErrorDomain isEqual:@"RBSAssertionErrorDomain"] && [RBSAssertionErrorDomainKey isEqual:@"RBSAssertionDomain"]);
    CHECK([RBSRequestErrorDomain isEqual:@"RBSRequestErrorDomain"] && [RBSServiceErrorDomain isEqual:@"RBSServiceErrorDomain"]);
}

int main(void) {
    @autoreleasepool {
        BOOL ours = ![[NSBundle bundleForClass:RBSTarget.class].bundlePath hasPrefix:@"/System/"];
        testTargets();
        testAttributes();
        testAssertions(ours);
        testNames();
        printf("%d passed, %d failed\n", passed, failed);
    }
    return failed != 0;
}
