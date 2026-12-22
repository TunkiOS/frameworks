import CoreSpotlight
import Foundation
import UniformTypeIdentifiers

// Indexing and searching a program's own items, against a build of this framework.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }

/// Waits for what a block gives to the function it is given.
func wait<T>(line: UInt = #line, _ body: (@escaping (T) -> Void) -> Void) -> T {
    let done = DispatchSemaphore(value: 0)
    var result: T?
    body { result = $0; done.signal() }
    check(done.wait(timeout: .now() + 20) == .success, "an answer", line: line)
    return result!
}
func code(_ error: Error?) -> Int { (error as NSError?)?.code ?? 0 }

func attributes() {
    let set = CSSearchableItemAttributeSet(contentType: UTType(filenameExtension: "png")!)
    check(set.contentType == "public.png" && set.title == nil && set.contentTypeTree == nil, "a new set")
    set.title = "T"
    set.keywords = ["k"]
    set.duration = 5
    set.userCreated = true
    set.thumbnailURL = URL(fileURLWithPath: "/t")
    set.authors = [CSPerson(displayName: "N", handles: ["h"], handleIdentifier: "email")]
    let copy = set.copy() as! CSSearchableItemAttributeSet
    check(copy == set, "a copy")
    copy.title = "B"
    check(set.title == "T" && copy != set && set.value(forKey: "title") as? String == "T", "a set of its own")
    let key = CSCustomAttributeKey(keyName: "my_key")!
    set.setValue("v" as NSString, forCustomKey: key)
    let data = try! NSKeyedArchiver.archivedData(withRootObject: set, requiringSecureCoding: true)
    let read = try! NSKeyedUnarchiver.unarchivedObject(ofClass: CSSearchableItemAttributeSet.self, from: data)!
    check(read == set && read.duration == 5 && read.userCreated == true && read.authors?.first?.displayName == "N", "an archive")
    check(read.value(forCustomKey: CSCustomAttributeKey(keyName: "my_key")!) as? String == "v", "a custom attribute")
    set.title = nil
    check(set.title == nil && NSUserActivity(activityType: "x").contentAttributeSet == nil, "no attributes")
}

func keys() {
    let key = CSCustomAttributeKey(keyName: "my_key")!
    check(key.isSearchable && !key.isSearchableByDefault && !key.isUnique && !key.isMultiValued, "a new key")
    check(CSCustomAttributeKey(keyName: "1x a") != nil && CSCustomAttributeKey(keyName: "a.b") == nil && CSCustomAttributeKey(keyName: "é") == nil, "names")
}

func items() {
    let set = CSSearchableItemAttributeSet(contentType: UTType(filenameExtension: "txt")!)
    let item = CSSearchableItem(uniqueIdentifier: nil, domainIdentifier: "d", attributeSet: set)
    check(UUID(uuidString: item.uniqueIdentifier) != nil && item.attributeSet === set && !item.isUpdate, "a new item")
    check(set.domainIdentifier == "d", "the domain")
    item.domainIdentifier = "z"
    check(set.domainIdentifier == "z", "a new domain")
    let expiration = item.expirationDate!
    check((27...32).contains(expiration.timeIntervalSinceNow / 86400) && expiration.timeIntervalSince1970.truncatingRemainder(dividingBy: 86400) == 0, "a month")
    item.expirationDate = Date(timeIntervalSince1970: 0)
    item.expirationDate = nil
    check(item.expirationDate == expiration, "a month again")
    check((item.copy() as! CSSearchableItem) == item, "a copy")
}

func texts() {
    let text = CSLocalizedString(localizedStrings: ["en": "Hello"])
    check(text.localizedString() == "Hello" && text.length == 5 && text.isEqual(to: "Hello"), "a localized text")
}

func item(_ identifier: String, _ title: String, domain: String? = nil, pages: Int = 1) -> CSSearchableItem {
    let set = CSSearchableItemAttributeSet(contentType: UTType(filenameExtension: "txt")!)
    set.title = title
    set.pageCount = pages as NSNumber
    return CSSearchableItem(uniqueIdentifier: identifier, domainIdentifier: domain, attributeSet: set)
}

/// The identifiers of the items found, or the error's code.
func run(_ query: CSSearchQuery) -> (items: [CSSearchableItem], code: Int) {
    var items: [CSSearchableItem] = []
    query.foundItemsHandler = { items += $0 }
    let error: Error? = wait { done in
        query.completionHandler = { done($0) }
        query.start()
    }
    check(query.foundItemCount == items.count, "the count")
    return (items, code(error))
}
func find(_ text: String) -> [String] {
    let context = CSSearchQueryContext()
    context.fetchAttributes = ["title"]
    return run(CSSearchQuery(queryString: text, queryContext: context)).items.map(\.uniqueIdentifier)
}

func indexes() {
    let index = CSSearchableIndex(name: "tests")
    check(CSSearchableIndex.isIndexingAvailable() && CSSearchableIndex.default() === CSSearchableIndex.default(), "the default index")
    let new = [item("1", "Red apple", domain: "fruit.red", pages: 3), item("2", "Green apple", domain: "fruit.green"), item("3", "Table", domain: "fruits")]
    check(code(wait { index.indexSearchableItems(new, completionHandler: $0) }) == 0, "indexing")
    check(find("title == '*apple'") == ["1", "2"] && find("pageCount > 2") == ["1"] && find("title == 'table'c") == ["3"], "searches")

    let update = CSSearchableItem(uniqueIdentifier: "1", domainIdentifier: nil, attributeSet: CSSearchableItemAttributeSet(contentType: UTType(filenameExtension: "txt")!))
    update.attributeSet.pageCount = 9
    update.isUpdate = true
    _ = wait { index.indexSearchableItems([update], completionHandler: $0) } as Error?
    check(find("pageCount == 9 && title == 'Red*'") == ["1"], "an update")

    index.beginBatch()
    _ = wait { index.deleteSearchableItems(withIdentifiers: ["3"], completionHandler: $0) } as Error?
    check(find("title == Table") == [] && find("title == 'Table'") == ["3"], "a batch")
    check(code(wait { index.endBatch(withClientState: Data([1]), completionHandler: $0) }) == 0 && find("title == 'Table'") == [], "its end")
    check(wait { done in index.fetchLastClientState { state, _ in done(state) } } as Data? == Data([1]), "its state")
    check(code(wait { CSSearchableIndex.default().endBatch(withClientState: Data(), completionHandler: $0) }) != 0, "no batches")

    _ = wait { index.deleteSearchableItems(withDomainIdentifiers: ["fruit"], completionHandler: $0) } as Error?
    check(find("title == *") == [], "the domains within one")
}

func queries() {
    let index = CSSearchableIndex(name: "tests")
    _ = wait { index.indexSearchableItems([item("1", "Red apple"), item("2", "Apple pie", pages: 5)], completionHandler: $0) } as Error?
    let context = CSSearchQueryContext()
    check(context.fetchAttributes == [] && context.keyboardLanguage == nil, "a new context")
    context.fetchAttributes = ["title"]
    context.filterQueries = ["pageCount == 5"]
    let found = run(CSSearchQuery(queryString: "title == '*apple*'c", queryContext: context)).items
    check(found.map(\.attributeSet.title) == ["Apple pie"] && found[0].attributeSet.pageCount == nil, "the attributes asked for")
    check(run(CSSearchQuery(queryString: "title ==", queryContext: nil)).code == -2002, "no query")
    let cancelled = CSSearchQuery(queryString: "title == *", queryContext: nil)
    cancelled.cancel()
    check(cancelled.isCancelled, "a query that ended")

    let user = CSUserQueryContext()
    check(user.maxResultCount == 0 && user.maxRankedResultCount == 100 && !user.enableRankedResults, "a new user's context")
    check(run(CSUserQuery(userQueryString: "app", userQueryContext: user)).items.count == 2, "what was typed")
    user.maxResultCount = 1
    check(run(CSUserQuery(userQueryString: "APPLE", userQueryContext: user)).items.count == 1, "only one")
    let archive = try! NSKeyedArchiver.archivedData(withRootObject: user, requiringSecureCoding: true)
    check(try! NSKeyedUnarchiver.unarchivedObject(ofClass: CSUserQueryContext.self, from: archive)!.maxResultCount == 1, "an archived context")
    check(code(wait { index.deleteAllSearchableItems(completionHandler: $0) }) == 0 && find("title == *") == [], "nothing is left")
}

for test in [attributes, keys, items, texts, indexes, queries] { test() }
print("CoreSpotlight tests passed")
