public import Byte
public import IETF_RFC_2045
public import IETF_RFC_5646

extension IETF.RFC.`8187` {

    public struct ExtendedValue: Sendable, Hashable {

        public let language: IETF.RFC.`5646`.Tag?

        public let text: String

        public init(text: String, language: IETF.RFC.`5646`.Tag? = nil) {
            self.text = text
            self.language = language
        }
    }
}

extension IETF.RFC.`8187`.ExtendedValue {

    public var charset: IETF.RFC.`2045`.Charset { .utf8 }

    public var octets: [Byte] {
        text.utf8.map(Byte.init(bitPattern:))
    }

    public static func isNeeded(for text: some StringProtocol) -> Bool {
        !text.utf8.allSatisfy { $0 == 0x09 || (0x20...0x7E).contains($0) }
    }
}
