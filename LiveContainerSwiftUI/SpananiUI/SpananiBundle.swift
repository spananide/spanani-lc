import Foundation

enum SpananiBundle {
    #if SWIFT_PACKAGE
    static let bundle = Bundle.module
    #else
    private final class Token {}
    static let bundle = Bundle(for: Token.self)
    #endif
}
