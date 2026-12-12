import Darwin
import Foundation

struct PingTarget: Sendable {
    let address: String
    let isIPv6: Bool

    init?(_ input: String) {
        let address = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !address.isEmpty, address.utf8.count <= 254 else { return nil }

        if address.contains(":") {
            let parts = address.split(separator: "%", omittingEmptySubsequences: false)
            guard parts.count <= 2 else { return nil }
            if parts.count == 2 {
                guard parts[1].range(of: #"^[A-Za-z0-9_-]+$"#, options: .regularExpression) != nil else {
                    return nil
                }
            }
            var ipv6 = in6_addr()
            guard inet_pton(AF_INET6, String(parts[0]), &ipv6) == 1 else { return nil }
            isIPv6 = true
        } else {
            let name = address.hasSuffix(".") ? String(address.dropLast()) : address
            let labels = name.split(separator: ".", omittingEmptySubsequences: false)
            guard name.utf8.count <= 253, !labels.isEmpty, labels.allSatisfy({
                $0.range(of: #"^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$"#,
                         options: .regularExpression) != nil
            }) else { return nil }
            isIPv6 = false
        }

        self.address = address
    }
}
