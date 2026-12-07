import CommonCrypto
import Foundation

/// AES in CBC mode with PKCS#7 padding, the cipher of every complex handle, including those already
/// stored in Recents, so it must not change. The key's UTF-8 bytes pick AES-128, -192 or -256 by
/// their length; the IV has to be 16 bytes. Nil when the key or IV does not fit, or the input does
/// not decrypt.
private func aesCBC(_ operation: CCOperation, _ input: [UInt8], key: String, iv: String) -> [UInt8]? {
    let keyBytes = [UInt8](key.utf8)
    let ivBytes = [UInt8](iv.utf8)
    guard [kCCKeySizeAES128, kCCKeySizeAES192, kCCKeySizeAES256].contains(keyBytes.count),
        ivBytes.count == kCCBlockSizeAES128
    else {
        return nil
    }

    var output = [UInt8](repeating: 0, count: input.count + kCCBlockSizeAES128)
    var written = 0
    let status = CCCrypt(
        operation, CCAlgorithm(kCCAlgorithmAES), CCOptions(kCCOptionPKCS7Padding),
        keyBytes, keyBytes.count, ivBytes, input, input.count,
        &output, output.count, &written)
    guard status == CCCryptorStatus(kCCSuccess) else { return nil }
    return Array(output.prefix(written))
}

/// The bytes of a hex string, or nil when it is not one.
private func bytes(fromHex hex: String) -> [UInt8]? {
    func nibble(_ digit: UInt8) -> UInt8? {
        switch digit {
        case UInt8(ascii: "0")...UInt8(ascii: "9"): return digit - UInt8(ascii: "0")
        case UInt8(ascii: "a")...UInt8(ascii: "f"): return digit - UInt8(ascii: "a") + 10
        case UInt8(ascii: "A")...UInt8(ascii: "F"): return digit - UInt8(ascii: "A") + 10
        default: return nil
        }
    }

    let digits = [UInt8](hex.utf8)
    guard digits.count % 2 == 0 else { return nil }
    var result: [UInt8] = []
    result.reserveCapacity(digits.count / 2)
    var index = 0
    while index < digits.count {
        guard let high = nibble(digits[index]), let low = nibble(digits[index + 1]) else {
            return nil
        }
        result.append(high << 4 | low)
        index += 2
    }
    return result
}

extension String {

    func encrypt(
        encryptionKey: String = "xrBixqjjMhHifSDgSJ8O4QJYMZ1UHs45", iv: String = "lmYSgP3vixDAiBzW"
    ) -> String {
        guard let encrypted = aesCBC(CCOperation(kCCEncrypt), [UInt8](self.utf8), key: encryptionKey, iv: iv)
        else {
            return ""
        }
        return encrypted.map { String(format: "%02x", $0) }.joined()
    }

    func decrypt(
        encryptionKey: String = "xrBixqjjMhHifSDgSJ8O4QJYMZ1UHs45", iv: String = "lmYSgP3vixDAiBzW"
    ) -> String {
        guard let input = bytes(fromHex: self),
            let decrypted = aesCBC(CCOperation(kCCDecrypt), input, key: encryptionKey, iv: iv)
        else {
            return ""
        }
        return String(data: Foundation.Data(decrypted), encoding: .utf8) ?? ""
    }

    func fromBase64() -> String {
        guard let data = Foundation.Data(base64Encoded: self) else {
            return ""
        }
        return String(data: data, encoding: .utf8) ?? ""
    }

    func toBase64() -> String {
        return Foundation.Data(self.utf8).base64EncodedString()
    }

    public func encryptHandle(
        encryptionKey: String = "xrBixqjjMhHifSDgSJ8O4QJYMZ1UHs45", iv: String = "lmYSgP3vixDAiBzW"
    ) -> String {
        return self.encrypt(encryptionKey: encryptionKey, iv: iv).toBase64()
    }

    public func decryptHandle(
        encryptionKey: String = "xrBixqjjMhHifSDgSJ8O4QJYMZ1UHs45", iv: String = "lmYSgP3vixDAiBzW"
    ) -> String {
        return self.fromBase64().decrypt(encryptionKey: encryptionKey, iv: iv)
    }

    public func getDecryptHandle() -> [String: Any] {
        if !self.isBase64Encoded() {
            var map: [String: Any] = [:]
            map["handle"] = self
            return map
        }
        if let data = self.decryptHandle().data(using: .utf8) {
            do {
                return try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
                    ?? [:]
            } catch {
                print(error.localizedDescription)
            }
        }
        return [:]
    }

    public func getHandleType() -> String {
        if !self.isBase64Encoded() {
            if !self.isPhoneNumber() {
                return "email"
            } else {
                return "number"
            }
        }
        return "generic"
    }

    public func isBase64Encoded() -> Bool {
        let value = self.fromBase64()
        return !value.isEmpty
    }

    func isPhoneNumber() -> Bool {
        let cleanedValue =
            self
            .replacingOccurrences(of: "[+-]", with: "", options: .regularExpression)
            .replacingOccurrences(of: "[ ]", with: "", options: .regularExpression)

        let decimalCharacters = CharacterSet.decimalDigits
        let characterSet = CharacterSet(charactersIn: cleanedValue)
        return decimalCharacters.isSuperset(of: characterSet)
    }

}
