import Testing
import IPC
import HTTP
import Event
import FileSystem

@testable import Server

@Test("HTTPHandler")
func httpHandler() async throws {
    Task {
        await #expect(throws: Never.self) {
            try await withTempPath { path in
                let storage = try await createStorage(at: path)

                let server = try HTTPServer(
                    for: storage,
                    at: "127.0.0.1",
                    on: 4001)
                let request = Request(
                    url: "/call/test?username=test",
                    method: .get)
                let response = try await server.httpHandler(
                    request: request,
                    function: "test")
                let body = try await response.readBody(as: UTF8.self)
                #expect(body == "{\"id\":\"1\",\"name\":\"test\"}")
                let user = try await HTTP.Coder
                    .decode(Test.self, from: response)
                #expect(user == Test(id: "1", name: "test"))
            }
        }

        await loop.terminate()
    }

    await loop.run()
}

@Test("HTTPFullStask")
func httpFullStask() async throws {
    let condition = Condition()

    Task {
        await #expect(throws: Never.self) {
            try await withTempPath { path in
                let storage = try await createStorage(at: path)

                let server = try HTTPServer(
                    for: storage,
                    at: "127.0.0.1",
                    on: 4002)

                await condition.notify()

                try await server.start()
            }
        }
    }

    Task {
        await condition.wait()

        await #expect(throws: Never.self) {
            let client = HTTP.Client(host: "127.0.0.1", port: 4002)
            let response = try await client
                .get(path: "/call/test?username=test")
            let body = try await response.readBody(as: UTF8.self)
            #expect(body == "{\"id\":\"1\",\"name\":\"test\"}")
            let user = try await HTTP.Coder
                .decode(Test.self, from: response)
            #expect(user == Test(id: "1", name: "test"))
        }

        await loop.terminate()
    }

    await loop.run()
}
