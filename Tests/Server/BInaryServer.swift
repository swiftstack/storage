import Testing
import IPC
import Event
import Stream
import Network
import FileSystem
import MessagePack

@testable import Server

@Test("BinaryProtocol")
func binaryProtocol() async throws {
    Task {
        await #expect(throws: Never.self) {
            try await withTempPath { path in
                let storage = try await createStorage(at: path)

                let server = try BinaryServer(
                    for: storage,
                    at: "127.0.0.1",
                    on: 3001)

                let output = OutputByteStream()

                let request: BinaryProtocol.Request = .rpc(
                    name: "test",
                    arguments: ["username": "test"])
                let result = await server.handle(request)
                try await result.encode(to: output)

                let input = InputByteStream(output.bytes)
                let response = try await BinaryProtocol.Response
                    .decode(from: input)
                guard case .input(let stream) = response else {
                    throw Error.invalidResponse
                    return
                }
                let user = try await MessagePack.decode(Test.self, from: stream)
                #expect(user.id == "1")
                #expect(user.name == "test")
            }
        }

        await loop.terminate()
    }

    await loop.run()
}

@Test("BinaryFullStack")
func binaryFullStack() async throws {
    let condition = Condition()

    Task {
        await #expect(throws: Never.self) {
            try await withTempPath { path in
                let storage = try await createStorage(at: path)

                let server = try BinaryServer(
                    for: storage,
                    at: "127.0.0.1",
                    on: 3003)

                await condition.notify()

                try await server.start()
            }
        }
    }

    Task {
        await condition.wait()

        await #expect(throws: Never.self) {
            let client = TCP.Client(host: "127.0.0.1", port: 3003)
            let networkStream = try await client.connect()
            let stream = BufferedStream(baseStream: networkStream)

            let request: BinaryProtocol.Request = .rpc(
                name: "test",
                arguments: ["username": "test"])
            try await request.encode(to: stream)
            try await stream.flush()

            let response = try await BinaryProtocol.Response
                .decode(from: stream)
            guard case .input(let stream) = response else {
                throw Error.invalidResponse
                return
            }
            let user = try await MessagePack.decode(Test.self, from: stream)
            #expect(user == Test(id: "1", name: "test"))
        }

        await loop.terminate()
    }

    await loop.run()
}
