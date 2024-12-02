import Testing
import FileSystem

@testable import Storage

struct User: Entity, Equatable, Comparable {
    let id: Int
    var name: String

    init(id: Int = .random(in: (Int.min...Int.max)), name: String) {
        self.id = id
        self.name = name
    }

    static func < (lhs: User, rhs: User) -> Bool {
        return lhs.id < rhs.id
    }
}

@Test("container init")
func containerInit() async throws {
    try await withTempPath { path in
        let storage = try Storage(at: path.appending("init"))
        let users = try storage.container(for: User.self)
        #expect(users.count == 0)
    }
}

@Test("container insert")
func containerInsert() async throws {
    try await withTempPath { path in
        let storage = try Storage(at: path.appending("insert"))
        let users = try storage.container(for: User.self)
        #expect(users.count == 0)
        try users.insert(User(name: "Tony"))
        #expect(users.count == 1)
    }
}

@Test("container first")
func containerFirst() async throws {
    try await withTempPath { path in
        let storage = try Storage(at: path.appending("first"))
        let users = try storage.container(for: User.self)
        try users.insert(User(name: "Tony"))

        let user = users.first(where: \.name, equals: "Tony")
        #expect(user?.name == "Tony")
    }
}

@Test("container select")
func containerSelect() async throws {
    try await withTempPath { path in
        let storage = try Storage(at: path.appending("select"))
        let users = try storage.container(for: User.self)
        let tonies = [
            User(name: "Tony"),
            User(name: "Tony")
        ]
        try users.insert(tonies[0])
        try users.insert(tonies[1])
        #expect(users.count == 2)

        let result = users.select(where: \.name, equals: "Tony")
        #expect(result.sorted() == tonies.sorted())
    }
}

@Test("container remove")
func containerRemove() async throws {
    try await withTempPath { path in
        let storage = try Storage(at: path.appending("remove"))
        let users = try storage.container(for: User.self)
        let tonies = [
            User(name: "Tony"),
            User(name: "Tony")
        ]
        try users.insert(tonies[0])
        try users.insert(tonies[1])

        let removed = users.remove(where: \.name, equals: "Tony")
        #expect(removed.sorted() == tonies.sorted())
        #expect(users.count == 0)
    }
}

@Test("container update")
func containerUpdate() async throws {
    try await withTempPath { path in
        let storage = try Storage(at: path.appending("update"))
        let users = try storage.container(for: User.self)
        let tonies = [
            User(name: "First"),
            User(name: "Second")
        ]
        try users.insert(tonies[0])
        try users.insert(tonies[1])

        let wut = users.first(where: \.name, equals: "First")
        var first = try #require(wut)

        first.name = "New"
        let unmodified = users.first(where: \.name, equals: "First")
        #expect(unmodified?.name == "First")

        try users.upsert(first)
        let notfound = users.first(where: \.name, equals: "First")
        #expect(notfound == nil)
    }
}
