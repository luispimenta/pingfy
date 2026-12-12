import Foundation

struct PingOutput {
    private var buffer = Data()

    mutating func lines(from data: Data) -> [String] {
        if data.isEmpty {
            let tail = String(decoding: buffer, as: UTF8.self)
            buffer.removeAll()
            return tail.isEmpty ? [] : [tail]
        }

        buffer.append(data)
        var lines: [String] = []
        var start = buffer.startIndex
        while let newline = buffer[start...].firstIndex(of: 10) {
            let end = newline > start && buffer[newline - 1] == 13 ? newline - 1 : newline
            lines.append(String(decoding: buffer[start..<end], as: UTF8.self))
            start = newline + 1
        }
        buffer.removeSubrange(..<start)
        return lines
    }
}
