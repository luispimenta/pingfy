import Foundation

@MainActor
final class PingMonitor {
    var onUpdate: ((String) -> Void)?

    private var session: Session?

    func start(_ target: PingTarget) {
        stop()
        onUpdate?("Aguardando resposta de \(target.address)…")
        launch(target, usingIPv6: target.isIPv6)
    }

    func stop() {
        guard let session else { return }
        self.session = nil
        session.pipe.fileHandleForReading.readabilityHandler = nil
        if session.process.isRunning {
            session.process.terminate()
        }
    }

    private func launch(_ target: PingTarget, usingIPv6: Bool) {
        let session = Session()
        let process = session.process
        process.executableURL = URL(fileURLWithPath: usingIPv6 ? "/sbin/ping6" : "/sbin/ping")
        process.arguments = ["-n", target.address]
        var environment = ProcessInfo.processInfo.environment
        environment["LC_ALL"] = "C"
        process.environment = environment
        process.standardOutput = session.pipe
        process.standardError = session.pipe
        self.session = session

        let sessionID = session.id
        session.pipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if data.isEmpty {
                handle.readabilityHandler = nil
            }
            DispatchQueue.main.async { [weak self] in
                guard let self, let session = self.session, session.id == sessionID else { return }
                self.consume(data, from: session, target: target, usingIPv6: usingIPv6)
            }
        }

        do {
            try process.run()
        } catch {
            stop()
            onUpdate?("Não foi possível iniciar o ping. \(error.localizedDescription)")
        }
    }

    private func consume(_ data: Data, from session: Session, target: PingTarget, usingIPv6: Bool) {
        for line in session.output.lines(from: data) {
            guard !line.isEmpty, !line.hasPrefix("PING ") && !line.hasPrefix("PING6(") else { continue }

            // The IPv4 tool cannot resolve a name that only has an AAAA record.
            if !usingIPv6, line.hasPrefix("ping: cannot resolve ") {
                stop()
                launch(target, usingIPv6: true)
                return
            }

            session.receivedOutput = true
            onUpdate?(line)
            if line.contains("Operation not permitted") || line.contains("Permission denied") {
                stop()
                return
            }
        }

        if data.isEmpty {
            let receivedOutput = session.receivedOutput
            stop()
            if !receivedOutput {
                onUpdate?("O ping para \(target.address) terminou sem retornar um resultado.")
            }
        }
    }

    private final class Session {
        let id = UUID()
        let process = Process()
        let pipe = Pipe()
        var output = PingOutput()
        var receivedOutput = false
    }
}
