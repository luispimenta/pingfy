import Foundation
import XCTest
@testable import Pingfy

final class PingTests: XCTestCase {
    func testAcceptsAddressesAndHostnames() {
        XCTAssertEqual(PingTarget("  8.8.8.8\n")?.address, "8.8.8.8")
        XCTAssertEqual(PingTarget("dns.google.")?.isIPv6, false)
        XCTAssertEqual(PingTarget("localhost")?.address, "localhost")
        XCTAssertEqual(PingTarget("::1")?.isIPv6, true)
        XCTAssertEqual(PingTarget("fe80::1%en0")?.isIPv6, true)
    }

    func testRejectsOptionsAndInputsThatAreNotHosts() {
        for value in ["", ".", "-i", "--help", "example..com", "example.com:80",
                      "https://example.com", "example.com\n-s", "fe80::1%-x!", "fe80::1%"] {
            XCTAssertNil(PingTarget(value), value)
        }
    }

    func testDeliversWholeLinesAcrossReadBoundaries() {
        var output = PingOutput()
        XCTAssertEqual(output.lines(from: Data("PING example\n64 bytes from 8.8.".utf8)), ["PING example"])
        XCTAssertEqual(
            output.lines(from: Data("8.8: icmp_seq=2 ttl=117 time=25.3 ms\r\nRequest timeout".utf8)),
            ["64 bytes from 8.8.8.8: icmp_seq=2 ttl=117 time=25.3 ms"]
        )
        XCTAssertEqual(output.lines(from: Data()), ["Request timeout"])
        XCTAssertEqual(output.lines(from: Data()), [])
    }
}
