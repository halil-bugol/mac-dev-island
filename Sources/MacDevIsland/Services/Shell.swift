import Foundation

struct Shell {
    func read(_ command: String, fallback: String) -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-lc", command]

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()

        do {
            try process.run()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else { return fallback }
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            return String(data: data, encoding: .utf8) ?? fallback
        } catch {
            return fallback
        }
    }

    func run(_ command: String) -> Int32 {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-lc", command]
        process.currentDirectoryURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus
        } catch {
            return 1
        }
    }

    func portIsOpen(_ port: Int) -> Bool {
        read("nc -z localhost \(port)", fallback: "closed").isEmpty
    }

    static func openTerminal(command: String? = nil) {
        let cwd = FileManager.default.currentDirectoryPath
        let script: String
        if let command {
            script = """
            tell application "Terminal"
                activate
                do script "cd \(cwd.escapedForAppleScript); \(command.escapedForAppleScript)"
            end tell
            """
        } else {
            script = """
            tell application "Terminal"
                activate
                do script "cd \(cwd.escapedForAppleScript)"
            end tell
            """
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]
        try? process.run()
    }
}
