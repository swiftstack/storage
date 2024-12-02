import FileSystem

@testable import Server

struct Test: Codable, Equatable, Entity {
    let id: String
    let name: String
}

enum Error: Swift.Error {
    case invalidResponse
}

func createStorage(at path: Path) async throws -> SharedStorage {
    let storage = try Storage(at: path)
    let container = try storage.container(for: Test.self)
    try container.insert(Test(id: "1", name: "test"))

    let shared = SharedStorage(for: storage)

    struct Arguments: Decodable {
        let username: String
    }

    await shared.registerProcedure(
        name: "test",
        arguments: Arguments.self,
        requires: Test.self
    ) { arguments, _ in
        let name = arguments.username
        return container.first(where: \.name, equals: name)
    }
    return shared
}
