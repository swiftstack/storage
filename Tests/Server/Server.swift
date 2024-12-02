import Testing
import HTTP
import Stream
import FileSystem
import MessagePack

@testable import Server

@Test("server")
func server() async throws {
    try await withTempPath { path in
        let storage = try Storage(at: path)
        let sharedStorage = SharedStorage(for: storage)
        _ = try Server(for: sharedStorage)
    }
}
