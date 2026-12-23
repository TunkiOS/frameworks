import Foundation
import OpenDirectory

// OpenDirectory's methods answer nil or false with no error where that is no failure, which Swift's names for them
// can't say. These tests send the messages themselves.
func send<Function>(_ object: AnyObject, _ selector: String, _ type: Function.Type) -> (Function, Selector) {
    let selector = NSSelectorFromString(selector)
    precondition(object.responds(to: selector), "\(selector)")
    let method: IMP = object.method(for: selector)
    return (unsafeBitCast(method, to: type), selector)
}
typealias ErrorOut = AutoreleasingUnsafeMutablePointer<NSError?>
var code: Int?
/// Calls the body with an error, and notes its code.
func noting<Result>(_ body: (ErrorOut) -> Result) -> Result {
    var error: NSError?
    let result = body(&error)
    if let error { precondition(error.domain == ODFrameworkErrorDomain && error.localizedFailureReason != nil) }
    code = error?.code
    return result
}
func list(_ object: AnyObject, _ selector: String) -> [String]? {
    let (call, name) = send(object, selector, (@convention(c) (AnyObject, Selector, ErrorOut) -> NSArray?).self)
    return noting { call(object, name, $0) } as? [String]
}
func values(_ record: ODRecord, _ attribute: String) -> [String]? {
    let (call, name) = send(record, "valuesForAttribute:error:", (@convention(c) (AnyObject, Selector, NSString, ErrorOut) -> NSArray?).self)
    return noting { call(record, name, attribute as NSString, $0) } as? [String]
}
func details(_ record: ODRecord, _ attributes: [String]?) -> [String: [String]] {
    let (call, name) = send(record, "recordDetailsForAttributes:error:", (@convention(c) (AnyObject, Selector, NSArray?, ErrorOut) -> NSDictionary?).self)
    return noting { call(record, name, attributes as NSArray?, $0) } as! [String: [String]]
}
func record(_ node: ODNode, _ type: String, _ name: String, _ attributes: Any? = nil) -> ODRecord? {
    let (call, selector) = send(node, "recordWithRecordType:name:attributes:error:",
                                (@convention(c) (AnyObject, Selector, NSString, NSString, AnyObject?, ErrorOut) -> ODRecord?).self)
    return noting { call(node, selector, type as NSString, name as NSString, attributes as AnyObject?, $0) }
}
func isMember(_ group: ODRecord, _ user: ODRecord, _ selector: String = "isMemberRecord:error:") -> Bool {
    let (call, name) = send(group, selector, (@convention(c) (AnyObject, Selector, ODRecord, ErrorOut) -> Bool).self)
    return noting { call(group, name, user, $0) }
}
func failure(_ body: () throws -> Void) -> Int {
    do { try body() } catch { return (error as NSError).code }
    return 0
}

let users = "dsRecTypeStandard:Users", groups = "dsRecTypeStandard:Groups", prefix = "dsAttrTypeStandard:"

// Sessions and nodes.
let session = ODSession.default()!
precondition(session === ODSession.default() && session.description.hasSuffix("[uuid: 00000000-0000-0000-0000-000000000000]>"))
precondition(list(session, "nodeNamesAndReturnError:") == ["/Contacts", "/Local/Default", "/Search"])
let local = try ODNode(session: session, name: "/Local/Default"), search = try ODNode(session: session, type: 0x2201)
precondition(local.nodeName == "/Local/Default" && search.nodeName == "/Search")
precondition(local.description.contains("[name: /Local/Default] [uuid: "))
precondition(failure { _ = try ODNode(session: session, name: "/Nope") } == 2000 && failure { _ = try ODNode(session: session, type: 0x2999) } == 4100)
precondition(list(local, "subnodeNamesAndReturnError:") == nil && code == 10000)
precondition(list(search, "subnodeNamesAndReturnError:") == ["/Local/Default"] && code == nil)
precondition(list(search, "unreachableSubnodeNamesAndReturnError:") == nil && code == nil)
precondition(list(local, "supportedRecordTypesAndReturnError:")?.count == 25)
precondition(try! local.supportedAttributes(forRecordType: groups).count == 27)
precondition(failure { _ = try local.supportedAttributes(forRecordType: "bogus") } == 10000)
precondition(try! local.nodeDetails(forKeys: [prefix + "NodePath"]) as! [String: [String]] == [prefix + "NodePath": ["Local", "Default"]])

// Records.
let nobody = record(local, users, "nobody", prefix + "UserShell")!
precondition(nobody.recordName == "nobody" && nobody.recordType == users)
precondition(Set(details(nobody, nil).keys)
    == Set(["AppleMetaNodeLocation", "GeneratedUID", "RecordName", "RecordType", "UserShell"].map { prefix + $0 }))
precondition(details(nobody, [prefix + "UniqueID"]) == [prefix + "UniqueID": ["-2"]] && details(nobody, ["dsAttributesAll"]).count > 8)
precondition(values(nobody, prefix + "UserShell") == ["/usr/bin/false"] && values(nobody, prefix + "EMailAddress") == nil && code == nil)
precondition(nobody.description.contains("'dsAttrTypeStandard:RecordName': 'nobody'"))
precondition(record(local, users, "no such user") == nil && code == nil && record(local, "bogus", "root") == nil && code == 4200)
precondition(record(search, users, "root") != nil && record(try! ODNode(session: session, name: "/Contacts"), users, "root") == nil)
let group = record(local, groups, "nobody")!
precondition(isMember(group, nobody) && !isMember(nobody, group) && code == nil)
// The one no header declares, which macOS 27.0 has.
precondition(isMember(group, nobody, "isMemberRecordRefresh:error:") && !isMember(nobody, group, "isMemberRecordRefresh:error:"))

// What is refused.
precondition(failure { try nobody.setValue("x", forAttribute: prefix + "EMailAddress") } == 4001 && failure { try nobody.delete() } == 4001)
precondition(failure { try nobody.changePassword(nil, toPassword: "x") } == 4001 && failure { try nobody.verifyPassword("x") } == 5100)
precondition(failure { _ = try local.createRecord(withRecordType: users, name: "x", attributes: nil) } == 4001)
precondition(failure { try nobody.synchronize() } == 0 && nobody.secondsUntilPasswordExpires == -1 && !nobody.willPasswordExpire(100))

// Queries.
func query(_ types: Any?, _ attribute: String?, _ match: UInt32, _ values: Any?, _ limit: Int = 0) -> ODQuery {
    try! ODQuery(node: local, forRecordTypes: types, attribute: attribute, matchType: match, queryValues: values, returnAttributes: nil, maximumResults: limit)
}
func results(_ query: ODQuery) -> [ODRecord]? {
    let (call, name) = send(query, "resultsAllowingPartial:error:", (@convention(c) (AnyObject, Selector, Bool, ErrorOut) -> NSArray?).self)
    // The system's class of the same name can be loaded too, so the class is not checked.
    return noting { call(query, name, false, $0) }?.map { unsafeBitCast($0 as AnyObject, to: ODRecord.self) }
}
let one = query(users, prefix + "RecordName", 0x2001, "ROOT")
precondition(results(one)?.map(\.recordName) == ["root"] && results(one) == nil && code == nil)
one.synchronize()
precondition(results(one)?.count == 1 && one.copy() as AnyObject === one)
precondition(Set(results(query([users, groups], prefix + "RecordName", 0x2001, ["nobody", "daemon"]))!.map(\.recordType)) == [users, groups])
precondition(results(query("bogus", nil, 1, nil)) == nil && code == 4200 && results(query(users, "bogus", 0x2001, "x")) == [])
precondition(results(query(users, nil, 1, nil, 3))?.count == 3)

final class Listener: NSObject, ODQueryDelegate {
    var log: [String] = []
    func query(_ query: ODQuery!, foundResults results: [Any]!, error: (any Error)!) {
        log.append("\(results.map { String($0.count) } ?? "end") \(Thread.isMainThread)")
    }
}
let listener = Listener()
let scheduled = query(users, prefix + "RecordName", 0x2001, "root")
scheduled.delegate = listener
scheduled.schedule(in: .main, forMode: RunLoop.Mode.default.rawValue)
precondition(listener.log.isEmpty)
RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
precondition(listener.log == ["1 true", "end true"])
let queued = query(users, prefix + "RecordName", 0x2001, "root"), other = Listener()
queued.delegate = other
let queue = OperationQueue()
queued.operationQueue = queue
queue.waitUntilAllOperationsAreFinished()
precondition(other.log == ["1 false", "end false"])

// Configurations.
let map = ODAttributeMap(value: "cn")!
precondition(map.value == "cn" && ODAttributeMap(staticValue: "x")!.value == "#x")
map.setVariableSubstitution("$a")
precondition(map.value == "#$a")
let types = ODRecordMap()
types.setAttribute(map, forStandardAttribute: "A")
precondition(types.attributeMap(forStandardAttribute: "A") === map && types.standardAttributeTypes as! [String] == ["A"])
let mappings = ODMappings()
mappings.setRecordMap(types, forStandardRecordType: "T")
precondition(mappings.recordTypes as! [String] == ["T"] && mappings.recordMap(forStandardRecordType: "U") == nil)
mappings.setRecordMap(nil, forStandardRecordType: "T")
precondition(mappings.recordTypes.isEmpty)
let module = ODModuleEntry(name: "n", xpcServiceName: "s")!
module.setOption("o", value: "v")
precondition(module.option("o") as? String == "v" && module.name == "n" && UUID(uuidString: module.uuidString) != nil)
let configuration = ODConfiguration()
configuration.nodeName = "/LDAPv3/host"
precondition(configuration.nodeName == "/LDAPv3/host" && configuration.trustAccount == nil && failure { try configuration.addTrustType(ODTrustTypeJoined, trustAccount: nil, trustPassword: nil, username: nil, password: nil, joinExisting: false) } == 4001)
precondition(ODConfiguration.suggestedTrustAccount("averyveryverylonghostname") == "averyveryverylo")
precondition(ODConfiguration.suggestedTrustPassword(12).count == 12)
print("OpenDirectory tests passed")
