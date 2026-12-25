import Byte
import IETF_RFC_2045
import IETF_RFC_5646
import IETF_RFC_8187
import Testing

typealias ExtendedValue = IETF.RFC.`8187`.ExtendedValue

@Suite
struct `IETF.RFC.8187.ExtendedValue Tests` {

    @Test
    func `the example of section 3.2.3 with a language`() throws {
        let value = try ExtendedValue("utf-8'en'%C2%A3%20rates")
        #expect(value.text == "£ rates")
        #expect(value.language == (try IETF.RFC.`5646`.Tag("en")))
        #expect(value.charset == .utf8)
        #expect(value.octets.map(\.bitPattern) == [0xC2, 0xA3, 0x20, 0x72, 0x61, 0x74, 0x65, 0x73])
    }

    @Test
    func `the example of section 3.2.3 without a language, with lowercase digits`() throws {
        let value = try ExtendedValue("UTF-8''%c2%a3%20and%20%e2%82%ac%20rates")
        #expect(value.text == "£ and € rates")
        #expect(value.language == nil)
    }

    @Test
    func `writes UTF-8 as one value`() throws {
        let value = ExtendedValue(text: "£ and € rates", language: try IETF.RFC.`5646`.Tag("en"))
        #expect(value.description == "UTF-8'en'%C2%A3%20and%20%E2%82%AC%20rates")
        let long = ExtendedValue(text: String(repeating: "é", count: 200))
        #expect(long.description == "UTF-8''" + String(repeating: "%C3%A9", count: 200))
        #expect(try ExtendedValue(long.description) == long)
    }

    @Test
    func `writes everything outside attr-char as percent escapes`() throws {
        let value = ExtendedValue(text: "a*'% {}\"/!#$&+-.^_`|~9")
        #expect(value.description == "UTF-8''a%2A%27%25%20%7B%7D%22%2F!#$&+-.^_`|~9")
        #expect(try ExtendedValue(value.description) == value)
    }

    @Test(arguments: [
        ("UTF-8'rates", ExtendedValue.Error.missingDelimiter),
        ("rates", .missingDelimiter),
        ("''rates", .invalidCharset("")),
        ("iso-8859-1'en'%A3%20rates", .unsupportedCharset(.iso88591)),
        ("UTF-8''a b", .invalidCharacter(Byte(bitPattern: 0x20))),
        ("UTF-8''a'b", .invalidCharacter(Byte(bitPattern: 0x27))),
        ("UTF-8''{}", .invalidCharacter(Byte(bitPattern: 0x7B))),
        ("UTF-8''\"a\"", .invalidCharacter(Byte(bitPattern: 0x22))),
        ("UTF-8''%", .invalidPercentEncoding),
        ("UTF-8''%A", .invalidPercentEncoding),
        ("UTF-8''%G0", .invalidPercentEncoding),
        ("UTF-8''%A3", .invalidUTF8),
    ])
    func `refuses a malformed value`(encoded: String, error: ExtendedValue.Error) {
        #expect(failure(of: encoded) == error)
    }

    private func failure(of encoded: String) -> ExtendedValue.Error? {
        do throws(ExtendedValue.Error) {
            _ = try ExtendedValue(encoded)
            return nil
        } catch {
            return error
        }
    }

    @Test
    func `refuses a language that is no tag`() {
        let error = failure(of: "UTF-8'e n'a")
        guard case .invalidLanguage = error else {
            Issue.record("\(String(describing: error))")
            return
        }
    }

    @Test
    func `text needs the extended form only outside quoted-string characters`() {
        #expect(!ExtendedValue.isNeeded(for: "Economy"))
        #expect(!ExtendedValue.isNeeded(for: "US-$ \"rates\"\t\\"))
        #expect(ExtendedValue.isNeeded(for: "£ rates"))
        #expect(ExtendedValue.isNeeded(for: "a\r\nb"))
    }
}
