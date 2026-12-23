import Testing
import GraphiteCore
import GraphiteFiles
import GraphiteResources
@testable import CarbonCorePrivate

// The Resource Manager's handles, from the Resource Manager Reference.

@Suite struct ResourceManagerTests {

    private let memory = MemoryManager()
    private let resources: ResourceManager

    private static let text: UInt32 = 0x5445_5854  // 'TEXT'
    private static let window: UInt32 = 0x5749_4E44  // 'WIND'

    init() throws {
        resources = ResourceManager(chain: ResourceChain(fileSystem: FileSystem()), memory: memory)
        let bytes = try ResourceMap.write([
            (resource: Resource(type: "TEXT", id: 128, name: "Greeting"), bytes: Array("hello".utf8)),
            (resource: Resource(type: "TEXT", id: 129), bytes: [1, 2, 3]),
            (resource: Resource(type: "WIND", id: 128), bytes: [UInt8](repeating: 0, count: 20)),
        ])
        resources.open(bytes: bytes)
    }

    @Test func aResourceIsOneHandle() {
        let first = resources.get(type: Self.text, id: 128)
        #expect(first != 0 && resources.lastError == 0)
        #expect(memory.bytes(of: first) == Array("hello".utf8))
        #expect(memory.state(of: first).contains(.resource))
        #expect(resources.get(type: Self.text, id: 128) == first)
        #expect(resources.get(type: Self.text, named: "Greeting") == first)
        #expect(resources.info(of: first)?.id == 128)
        #expect(resources.info(of: first)?.name == "Greeting")
        #expect(resources.get(type: Self.text, id: 999) == 0 && resources.lastError == ResourceStatus.notFound)
    }

    @Test func releasingAndDetaching() {
        let handle = resources.get(type: Self.text, id: 129)
        resources.detach(handle)
        #expect(!memory.state(of: handle).contains(.resource))
        #expect(memory.isHandle(handle))
        let again = resources.get(type: Self.text, id: 129)
        #expect(again != handle)
        resources.release(again)
        #expect(!memory.isHandle(again))
        resources.release(handle)
        #expect(resources.lastError == ResourceStatus.notFound)
        memory.disposeHandle(handle)
    }

    @Test func disposingAResourceHandleForgetsIt() {
        let handle = resources.get(type: Self.window, id: 128)
        memory.disposeHandle(handle)
        #expect(!resources.isResource(handle))
        #expect(resources.get(type: Self.window, id: 128) != 0)
    }

    @Test func unloadedResourcesAreEmptyUntilLoaded() {
        resources.loads = false
        let handle = resources.get(type: Self.text, id: 128)
        resources.loads = true
        #expect(handle != 0 && memory.block(of: handle) == 0)
        resources.load(handle)
        #expect(memory.bytes(of: handle) == Array("hello".utf8))
    }

    @Test func countsTypesAndIndexes() {
        #expect(resources.count(type: Self.text) == 2)
        #expect(Set(resources.types()) == [Self.text, Self.window])
        #expect(resources.type(at: 3) == 0)
        #expect(resources.get(type: Self.text, index: 2) != 0)
        #expect(resources.home(of: resources.get(type: Self.text, id: 128)) == resources.currentFile)
        #expect(resources.home(of: 12345) == -1)
    }

    @Test func closingAFileDisposesItsHandles() {
        let handle = resources.get(type: Self.text, id: 128)
        resources.close(resources.currentFile)
        #expect(!memory.isHandle(handle))
        #expect(resources.get(type: Self.text, id: 128) == 0)
    }
}
