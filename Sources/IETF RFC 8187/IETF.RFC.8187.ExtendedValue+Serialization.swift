import IETF_RFC_3986
import IETF_RFC_5646

extension IETF.RFC.`8187`.ExtendedValue: CustomStringConvertible {

    public var description: String {
        let encoded = IETF.RFC.`3986`.percentEncode(text.utf8, allowing: Self.attributeCharacters)
        return "\(charset)'\(language?.value ?? "")'\(String(decoding: encoded, as: UTF8.self))"
    }
}
