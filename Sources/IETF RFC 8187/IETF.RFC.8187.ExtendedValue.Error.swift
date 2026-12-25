public import Byte
public import IETF_RFC_2045
public import IETF_RFC_5646

extension IETF.RFC.`8187`.ExtendedValue {

    public enum Error: Swift::Error, Hashable {

        case missingDelimiter

        case invalidCharset(String)

        case unsupportedCharset(IETF.RFC.`2045`.Charset)

        case invalidLanguage(IETF.RFC.`5646`.Error)

        case invalidCharacter(Byte)

        case invalidPercentEncoding

        case invalidUTF8
    }
}
