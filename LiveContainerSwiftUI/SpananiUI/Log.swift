import Foundation
import SwiftUI
import UIKit

/// Small persistent log (Caches/spanani.log, last 500 lines) shown in Settings → Logs.
public enum SpLog {
    private static let queue = DispatchQueue(label: "de.spanani.log")
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return f
    }()

    public static var fileURL: URL {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return caches.appendingPathComponent("spanani.log")
    }

    public static func add(_ message: String) {
        let now = Date()
        queue.async {
            let line = "\(formatter.string(from: now))  \(message)\n"
            let url = fileURL
            var content = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
            content.append(line)
            var lines = content.split(separator: "\n", omittingEmptySubsequences: false)
            if lines.last == "" {
                lines.removeLast()
            }
            if lines.count > 500 {
                content = lines.suffix(500).joined(separator: "\n") + "\n"
            }
            try? content.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    public static func read() -> String {
        queue.sync {
            (try? String(contentsOf: fileURL, encoding: .utf8)) ?? ""
        }
    }

    public static func clear() {
        queue.sync {
            try? FileManager.default.removeItem(at: fileURL)
        }
    }
}

public struct LogsView: View {
    @State private var text = ""
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                Text(text.isEmpty ? "Nothing logged yet." : text)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.ink)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
            }
            .defaultScrollAnchor(.bottom)
            .background(Color.paper)
            .navigationTitle("Logs")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    SwiftUI.Button("Done") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack {
                        SwiftUI.Button("Clear") {
                            SpLog.clear()
                            text = ""
                        }
                        SwiftUI.Button("Copy") {
                            UIPasteboard.general.string = text
                            Haptics.selection()
                        }
                        ShareLink(item: SpLog.fileURL)
                    }
                }
            }
        }
        .tint(.accent)
        .onAppear {
            text = SpLog.read()
        }
    }
}
