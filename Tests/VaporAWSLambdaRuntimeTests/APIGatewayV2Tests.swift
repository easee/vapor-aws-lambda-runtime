import AWSLambdaEvents
@testable import AWSLambdaRuntimeCore
import Logging
import NIO
import Vapor
@testable import VaporAWSLambdaRuntime
import XCTest

final class APIGatewayV2Tests: XCTestCase {
    private func makeResponse(_ response: Vapor.Response) throws -> APIGateway.V2.Response {
        let eventLoopGroup = MultiThreadedEventLoopGroup(numberOfThreads: 1)
        defer { XCTAssertNoThrow(try eventLoopGroup.syncShutdownGracefully()) }
        let eventLoop = eventLoopGroup.next()
        let allocator = ByteBufferAllocator()
        let logger = Logger(label: "test")

        let context = Lambda.Context(
            requestID: "abc123",
            traceID: AmazonHeaders.generateXRayTraceID(),
            invokedFunctionARN: "function-arn",
            deadline: .now() + .seconds(3),
            logger: logger,
            eventLoop: eventLoop,
            allocator: allocator
        )

        return try APIGateway.V2.Response.from(response: response, in: context).wait()
    }

    func testProtobufResponse() throws {
        let body = Data([0x0A, 0x03, 0x00, 0xFF, 0x80])
        let response = try makeResponse(Vapor.Response(
            headers: HTTPHeaders([("Content-Type", "application/protobuf")]),
            body: .init(data: body)
        ))

        XCTAssertEqual(response.isBase64Encoded, true)
        XCTAssertEqual(response.body, body.base64EncodedString())
    }

    func testCreateAPIGatewayV2Response() throws {
        let body = #"{"hello": "world"}"#
        let vaporResponse = Vapor.Response(
            status: .ok,
            headers: HTTPHeaders([
                ("Content-Type", "application/json"),
            ]),
            body: .init(string: body)
        )
        let response = try makeResponse(vaporResponse)

        XCTAssertEqual(response.body, body)
        XCTAssertEqual(response.headers?.count, 2)
        XCTAssertEqual(response.headers?["Content-Type"], "application/json")
        XCTAssertEqual(response.headers?["content-length"], String(body.count))
    }
}
