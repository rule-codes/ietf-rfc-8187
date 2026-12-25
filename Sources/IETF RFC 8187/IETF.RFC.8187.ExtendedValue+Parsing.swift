public import Byte
import IETF_RFC_2045
import IETF_RFC_3986
import IETF_RFC_5646

extension IETF.RFC.`8187`.ExtendedValue {

    public init(_ encoded: some StringProtocol) throws(Error) {
        try self.init(ascii: encoded.utf8.map(Byte.init(bitPattern:)))
    }

    public init(ascii bytes: some Swift::Collection<Byte>) throws(Error) {
        let parts = bytes.map(\.bitPattern)
            .split(separator: UInt8(ascii: "'"), maxSplits: 2, omittingEmptySubsequences: false)
        guard parts.count == 3 else { throw .missingDelimiter }
        try Self.validate(charset: String(decoding: parts[0], as: UTF8.self))
        let language = try Self.language(String(decoding: parts[1], as: UTF8.self))
        try self.init(text: Self.text(parts[2]), language: language)
    }

    private static func validate(charset name: String) throws(Error) {
        let charset: IETF.RFC.`2045`.Charset
        do throws(IETF.RFC.`2045`.Charset.Error) {
            charset = try IETF.RFC.`2045`.Charset(name)
        } catch {
            throw .invalidCharset(name)
        }
        guard charset == .utf8 else { throw .unsupportedCharset(charset) }
    }

    private static func language(_ tag: String) throws(Error) -> IETF.RFC.`5646`.Tag? {
        guard !tag.isEmpty else { return nil }
        do throws(IETF.RFC.`5646`.Error) {
            return try IETF.RFC.`5646`.Tag(tag)
        } catch {
            throw .invalidLanguage(error)
        }
    }

    private static func text(_ units: ArraySlice<UInt8>) throws(Error) -> String {
        var position = units.startIndex
        while position < units.endIndex {
            let unit = units[position]
            if unit == UInt8(ascii: "%") {
                let digits = units[units.index(after: position)...].prefix(2)
                guard digits.count == 2, digits.allSatisfy(Self.hexadecimalDigits.contains) else {
                    throw .invalidPercentEncoding
                }
                position = digits.endIndex
            } else {
                guard Self.attributeCharacters.contains(unit) else {
                    throw .invalidCharacter(Byte(bitPattern: unit))
                }
                position = units.index(after: position)
            }
        }
        guard let text = String(validating: IETF.RFC.`3986`.percentDecode(units), as: UTF8.self) else {
            throw .invalidUTF8
        }
        return text
    }

    private static var hexadecimalDigits: IETF.RFC.`3986`.ByteSet {
        IETF.RFC.`3986`.ByteSet(ascii: "0123456789ABCDEFabcdef")
    }

    static var attributeCharacters: IETF.RFC.`3986`.ByteSet {
        IETF.RFC.`3986`.ByteSet.unreserved.union(IETF.RFC.`3986`.ByteSet(ascii: "!#$&+^`|"))
    }
}
