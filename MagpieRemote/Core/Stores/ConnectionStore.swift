import Foundation
import Combine

/// 本地连接记录持久化：以 JSON 文件保存在 Application Support 下。
/// 替代 iOS 17+ 的 SwiftData（@Model / @Query / ModelContainer），兼容 iOS 16。
@MainActor
final class ConnectionStore: ObservableObject {
    static let shared = ConnectionStore()

    @Published private(set) var connections: [Connection] = []

    private let fileURL: URL

    /// 与 SwiftData `@Query(sort: \Connection.sortOrder)` 等价的排序结果。
    var sortedConnections: [Connection] {
        connections.sorted { $0.sortOrder < $1.sortOrder }
    }

    init(fileURL: URL? = nil) {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let dir = base.appendingPathComponent("MagpieRemote", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = fileURL ?? dir.appendingPathComponent("connections.json")
        load()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([Connection].self, from: data) {
            connections = decoded
        }
    }

    func insert(_ connection: Connection) {
        connections.append(connection)
        save()
    }

    func delete(_ connection: Connection) {
        connections.removeAll { $0.id == connection.id }
        save()
    }

    /// 落盘并通知观察者（用于直接修改 Connection 属性后的刷新）。
    func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(connections) {
            try? data.write(to: fileURL, options: .atomic)
        }
        objectWillChange.send()
    }
}
