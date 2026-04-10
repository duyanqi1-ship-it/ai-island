import Foundation
import Darwin

public enum SocketPath {
    public static var path: String {
        if let env = ProcessInfo.processInfo.environment["AI_ISLAND_SOCKET_PATH"] {
            return env
        }
        return "/tmp/ai-island-\(getuid()).sock"
    }
}
