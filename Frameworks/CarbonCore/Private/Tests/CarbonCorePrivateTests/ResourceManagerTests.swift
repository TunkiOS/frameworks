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

    @Test func addingChangingAndRemoving() {
        let handle = memory.newHandle(3)
        memory.setBytes([1, 2, 3], of: handle)
        resources.add(handle, type: Self.text, id: 200, name: "New")
        #expect(resources.lastError == 0 && resources.isResource(handle))
        #expect(resources.get(type: Self.text, id: 200) == handle)
        #expect(resources.info(of: handle)?.name == "New")
        #expect(resources.isChanged(handle))
        // One that is a resource already, and no handle at all.
        resources.add(handle, type: Self.text, id: 201, name: nil)
        #expect(resources.lastError == ResourceStatus.addFailed)
        resources.add(12345, type: Self.text, id: 201, name: nil)
        #expect(resources.lastError == ResourceStatus.addFailed)
        resources.write(handle)
        #expect(resources.lastError == 0 && !resources.isChanged(handle))
        resources.remove(handle)
        #expect(resources.lastError == 0 && !resources.isResource(handle) && memory.isHandle(handle))
        #expect(resources.get(type: Self.text, id: 200) == 0)
        memory.disposeHandle(handle)
    }

    @Test func aChangedResourceIsReadBackAfterItIsReleased() {
        let handle = resources.get(type: Self.text, id: 129)
        memory.setBytes([9, 8, 7], of: handle)
        resources.markChanged(handle)
        #expect(resources.isChanged(handle))
        resources.write(handle)
        resources.release(handle)
        #expect(memory.bytes(of: resources.get(type: Self.text, id: 129)) == [9, 8, 7])
    }

    @Test func infoAndAttributes() {
        let handle = resources.get(type: Self.text, id: 129)
        resources.setInfo(of: handle, id: 128, name: nil)
        #expect(resources.lastError != 0 && resources.info(of: handle)?.id == 129)
        resources.setInfo(of: handle, id: 300, name: "Other")
        #expect(resources.lastError == 0)
        #expect(resources.get(type: Self.text, id: 300) == handle && resources.info(of: handle)?.name == "Other")
        #expect(resources.get(type: Self.text, id: 129) == 0)
        resources.setAttributes(of: 12345, to: 0)
        #expect(resources.lastError == ResourceStatus.notFound)
    }

    @Test func partsOfAResource() {
        let handle = resources.get(type: Self.text, id: 128)
        #expect(resources.read(handle, at: 1, count: 3) == Array("ell".utf8))
        #expect(resources.read(handle, at: -1, count: 3).isEmpty && resources.lastError == ResourceStatus.parameter)
        resources.write(Array("p!!".utf8), to: handle, at: 3)
        // The file's bytes, and not the handle's.
        #expect(resources.read(handle, at: 0, count: 100) == Array("help!!".utf8))
        #expect(memory.bytes(of: handle) == Array("hello".utf8))
        resources.setSizeOnDisk(of: handle, to: 2)
        #expect(resources.read(handle, at: 0, count: 100) == Array("he".utf8))
        resources.setSizeOnDisk(of: handle, to: 4)
        #expect(resources.read(handle, at: 0, count: 100) == Array("he".utf8) + [0, 0])
    }

    @Test func aConverterChangesBytesBothWays() {
        resources.convert = { _, _, bytes, _ in bytes.reversed() }
        let handle = resources.get(type: Self.text, id: 129)
        #expect(memory.bytes(of: handle) == [3, 2, 1])
        memory.setBytes([6, 5, 4], of: handle)
        resources.markChanged(handle)
        #expect(resources.read(handle, at: 0, count: 3) == [4, 5, 6])
    }

    @Test func filesThatAreNotOpen() {
        #expect(resources.fileAttributes(of: 999) == nil && resources.lastError == ResourceStatus.fileNotFound)
        resources.update(999)
        #expect(resources.lastError == ResourceStatus.fileNotFound)
        #expect(resources.openFile(path: "/nowhere") == nil)
        #expect(resources.fileAttributes(of: resources.currentFile) != nil && resources.lastError == 0)
    }
}
