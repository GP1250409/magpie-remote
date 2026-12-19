import Foundation

/// 一个 magpie 服务器连接的配置（机密 Web Key 存 Keychain，不在此处）。
/// 说明：iOS 16 适配版以普通 Codable 类 + JSON 文件持久化替代 iOS 17+ 的 SwiftData。
final class Connection: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var urlString: String
    var createdAt: Date
    var sortOrder: Int

    init(id: UUID = UUID(), name: String, urlString: String, createdAt: Date = .now, sortOrder: Int = 0) {
        self.id = id
        self.name = name
        self.urlString = urlString
        self.createdAt = createdAt
        self.sortOrder = sortOrder
    }

    var url: URL? { URL(string: urlString) }

    static func == (lhs: Connection, rhs: Connection) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
