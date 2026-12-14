import Foundation
import SwiftUI
import UIKit

public struct StoreItem: Identifiable, Hashable {
    public let id: String
    public var name: String
    public var subtitle: String
    public var developer: String
    public var description: String
    public var category: String
    public var versionString: String
    public var sizeBytes: Int64
    public var sourceName: String
    public var tint: Color
    public var symbol: String
    public var iconURL: URL?
    public var screenshotURLs: [URL]
    public var whatsNew: String
    public var permissions: [String]
    public var isFeatured: Bool
    public var heroTagline: String
    public var isCommunity: Bool
    public var date: Date?
    public var featuredRank: Int?

    public init(
        id: String,
        name: String,
        subtitle: String,
        developer: String,
        description: String,
        category: String,
        versionString: String,
        sizeBytes: Int64,
        sourceName: String,
        tint: Color,
        symbol: String,
        iconURL: URL? = nil,
        screenshotURLs: [URL] = [],
        whatsNew: String = "",
        permissions: [String] = [],
        isFeatured: Bool = false,
        heroTagline: String = "",
        isCommunity: Bool = false,
        date: Date? = nil,
        featuredRank: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.developer = developer
        self.description = description
        self.category = category
        self.versionString = versionString
        self.sizeBytes = sizeBytes
        self.sourceName = sourceName
        self.tint = tint
        self.symbol = symbol
        self.iconURL = iconURL
        self.screenshotURLs = screenshotURLs
        self.whatsNew = whatsNew
        self.permissions = permissions
        self.isFeatured = isFeatured
        self.heroTagline = heroTagline
        self.isCommunity = isCommunity
        self.date = date
        self.featuredRank = featuredRank
    }

    public static func == (lhs: StoreItem, rhs: StoreItem) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

public struct InstalledItem: Identifiable, Hashable {
    public let id: String
    public var name: String
    public var versionString: String
    public var tint: Color
    public var symbol: String
    public var iconURL: URL?
    public var expiresAt: Date
    public var isActive: Bool
    public var hasUpdate: Bool
    public var latestVersion: String?
    public var iconImage: UIImage?

    public init(
        id: String,
        name: String,
        versionString: String,
        tint: Color,
        symbol: String,
        iconURL: URL? = nil,
        expiresAt: Date,
        isActive: Bool = true,
        hasUpdate: Bool = false,
        latestVersion: String? = nil,
        iconImage: UIImage? = nil
    ) {
        self.id = id
        self.name = name
        self.versionString = versionString
        self.tint = tint
        self.symbol = symbol
        self.iconURL = iconURL
        self.expiresAt = expiresAt
        self.isActive = isActive
        self.hasUpdate = hasUpdate
        self.latestVersion = latestVersion
        self.iconImage = iconImage
    }

    public static func == (lhs: InstalledItem, rhs: InstalledItem) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

public enum InstallState: Equatable {
    case idle
    case installing(progress: Double)
    case installed
    case updateAvailable
    case failed(String)
}

public struct ChangeItem: Identifiable, Hashable {
    public let id: String            // "<bundleID>@<version>"
    public var appID: String
    public var appName: String
    public var tint: Color
    public var symbol: String
    public var iconURL: URL?
    public var version: String
    public var date: Date
    public var notes: String

    public init(
        id: String,
        appID: String,
        appName: String,
        tint: Color,
        symbol: String = "app.fill",
        iconURL: URL? = nil,
        version: String,
        date: Date,
        notes: String
    ) {
        self.id = id
        self.appID = appID
        self.appName = appName
        self.tint = tint
        self.symbol = symbol
        self.iconURL = iconURL
        self.version = version
        self.date = date
        self.notes = notes
    }

    public static func == (lhs: ChangeItem, rhs: ChangeItem) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

public struct SpSourceItem: Identifiable, Hashable {
    public let id: String
    public var name: String
    public var url: String
    public var appCount: Int
    public var tint: Color

    public init(
        id: String = UUID().uuidString,
        name: String,
        url: String,
        appCount: Int,
        tint: Color = .accentColor
    ) {
        self.id = id
        self.name = name
        self.url = url
        self.appCount = appCount
        self.tint = tint
    }

    public static func == (lhs: SpSourceItem, rhs: SpSourceItem) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

public struct AccountInfo: Equatable {
    public var appleID: String?
    public var isPaired: Bool
    public var vpnOn: Bool
    public var widgetsReady: Bool

    public init(
        appleID: String? = nil,
        isPaired: Bool = false,
        vpnOn: Bool = false,
        widgetsReady: Bool = true
    ) {
        self.appleID = appleID
        self.isPaired = isPaired
        self.vpnOn = vpnOn
        self.widgetsReady = widgetsReady
    }
}
