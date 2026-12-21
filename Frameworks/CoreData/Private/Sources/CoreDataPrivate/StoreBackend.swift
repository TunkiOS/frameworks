import Dispatch
import Synchronization
import CoreModel
import CoreModelSQLite

// The storage behind a persistent store, used synchronously, as Core Data's
// API is. Memory stores keep rows in a dictionary and evaluate requests with
// CoreModel's in-memory evaluation; SQLite stores are CoreModel-SQLite
// databases, whose actor the calls wait for.

/// Rows of a store, read and written synchronously.
protocol StoreBackend: AnyObject, Sendable {
    /// The rows a request matches.
    func fetch(_ request: FetchRequest) throws -> [ModelData]
    /// The row with the given key, if the store has it.
    func fetch(_ entity: EntityName, _ key: ObjectID) throws -> ModelData?
    /// The keys of every row of an entity.
    func keys(_ entity: EntityName) throws -> [ObjectID]
    /// Deletes rows, then writes (inserts or replaces) others, as one change.
    func write(_ rows: [ModelData], deleting removals: [(EntityName, ObjectID)]) throws
}

/// Rows kept in memory.
final class MemoryBackend: StoreBackend {
    private let rows = Mutex<[EntityName: [ObjectID: ModelData]]>([:])

    func fetch(_ request: FetchRequest) throws -> [ModelData] {
        let all = rows.withLock { tables in tables.values.flatMap(\.values) }
        return request.evaluate(all)
    }

    func fetch(_ entity: EntityName, _ key: ObjectID) throws -> ModelData? {
        rows.withLock { $0[entity]?[key] }
    }

    func keys(_ entity: EntityName) throws -> [ObjectID] {
        rows.withLock { Array(($0[entity] ?? [:]).keys) }
    }

    func write(_ written: [ModelData], deleting removals: [(EntityName, ObjectID)]) throws {
        rows.withLock { tables in
            let removed = Set(removals.map(\.1))
            for (entity, key) in removals { tables[entity]?[key] = nil }
            // Links to removed rows go, as a database's foreign keys would.
            if !removed.isEmpty {
                for entity in tables.keys {
                    for (key, var row) in tables[entity] ?? [:] {
                        var changed = false
                        for (name, link) in row.relationships {
                            switch link {
                            case .toOne(let target) where removed.contains(target):
                                row.relationships[name] = .null
                                changed = true
                            case .toMany(let targets) where targets.contains(where: removed.contains):
                                row.relationships[name] = .toMany(targets.filter { !removed.contains($0) })
                                changed = true
                            default:
                                break
                            }
                        }
                        if changed { tables[entity]?[key] = row }
                    }
                }
            }
            for row in written { tables[row.entity, default: [:]][row.id] = row }
        }
    }
}

/// Rows in an SQLite database file.
final class SQLiteBackend: StoreBackend {
    private let database: SQLiteDatabase

    init(path: String, model: Model) throws {
        database = try SQLiteDatabase(path: path, model: model)
    }

    func fetch(_ request: FetchRequest) throws -> [ModelData] {
        let database = database
        return try waitFor { try await database.fetch(request) }
    }

    func fetch(_ entity: EntityName, _ key: ObjectID) throws -> ModelData? {
        let database = database
        return try waitFor { try await database.fetch(entity, for: key) }
    }

    func keys(_ entity: EntityName) throws -> [ObjectID] {
        let database = database
        return try waitFor { try await database.fetchID(FetchRequest(entity: entity)) }
    }

    func write(_ rows: [ModelData], deleting removals: [(EntityName, ObjectID)]) throws {
        let database = database
        try waitFor {
            for (entity, key) in removals { try await database.delete(entity, for: key) }
            if !rows.isEmpty { try await database.insert(rows) }
        }
    }
}

/// Runs async work and waits for it on the calling thread.
func waitFor<T>(_ operation: @escaping @Sendable () async throws -> T) throws -> T {
    let outcome = Outcome<T>()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        do { outcome.result = .success(try await operation()) } catch { outcome.result = .failure(error) }
        done.signal()
    }
    done.wait()
    return try outcome.result!.get()
}

/// The result `waitFor` hands from the task to the waiting thread; the
/// semaphore orders the write before the read.
private final class Outcome<T>: @unchecked Sendable {
    var result: Result<T, any Error>?
}
