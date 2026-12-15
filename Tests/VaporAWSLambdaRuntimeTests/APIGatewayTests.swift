import AWSLambdaEvents
import Vapor
@testable import VaporAWSLambdaRuntime
import XCTest

final class APIGatewayTests: XCTestCase {
    func testProtobufResponse() {
        let body = Data([0x0A, 0x03, 0x00, 0xFF, 0x80])
        let response = APIGateway.Response(response: Vapor.Response(
            headers: HTTPHeaders([("Content-Type", "application/protobuf")]),
            body: .init(data: body)
        ))

        XCTAssertEqual(response.isBase64Encoded, true)
        XCTAssertEqual(response.body, body.base64EncodedString())
    }

    func testCreateAPIGatewayResponse() {
        let body = #"{"hello": "world"}"#
        let vaporResponse = Vapor.Response(
            status: .ok,
            headers: HTTPHeaders([
                ("Content-Type", "application/json"),
            ]),
            body: .init(string: body)
        )

        let response = APIGateway.Response(response: vaporResponse)

        XCTAssertEqual(response.body, body)
        XCTAssertEqual(response.multiValueHeaders?.count, 2)
        XCTAssertEqual(response.multiValueHeaders?["Content-Type"]?.first, "application/json")
        XCTAssertEqual(response.multiValueHeaders?["content-length"]?.first, String(body.count))
    }
}
