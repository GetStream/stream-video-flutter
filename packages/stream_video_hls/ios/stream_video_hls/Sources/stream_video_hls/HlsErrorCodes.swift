import Foundation

/// Names AVFoundation's errors with the codes the Android player uses, and
/// tells whether loading the stream again can fix them.
enum HlsErrorCodes {
    static let loadTimeout = "LOAD_TIMEOUT"
    static let malformedPlaylist = "PARSING_MANIFEST_MALFORMED"

    private static let known: [String: [Int: (name: String, isTerminal: Bool)]] = [
        NSURLErrorDomain: [
            -1000: ("IO_UNSPECIFIED", true), // Malformed URL.
            -1001: ("IO_NETWORK_CONNECTION_TIMEOUT", false), // Timed out.
            -1002: ("PARSING_MANIFEST_MALFORMED", true), // Not a playlist.
            -1003: ("IO_NETWORK_CONNECTION_FAILED", false), // Host not found.
            -1004: ("IO_NETWORK_CONNECTION_FAILED", false), // Cannot connect.
            -1005: ("IO_NETWORK_CONNECTION_FAILED", false), // Connection lost.
            -1006: ("IO_NETWORK_CONNECTION_FAILED", false), // DNS failed.
            -1008: ("IO_BAD_HTTP_STATUS", false), // Resource unavailable (5xx).
            -1009: ("IO_NETWORK_CONNECTION_FAILED", false), // Offline.
            -1013: ("IO_BAD_HTTP_STATUS", true), // HTTP 401.
            -1100: ("IO_BAD_HTTP_STATUS", true), // HTTP 404.
            -1102: ("IO_BAD_HTTP_STATUS", true), // HTTP 403.
            -1200: ("IO_NETWORK_CONNECTION_FAILED", false), // TLS failed.
            -1202: ("IO_NETWORK_CONNECTION_FAILED", true), // Untrusted certificate.
        ],
        "CoreMediaErrorDomain": [
            -16190: ("PARSING_MANIFEST_MALFORMED", true), // No required tags.
            -12887: ("PARSING_MANIFEST_MALFORMED", true), // Empty body.
            -12646: ("PARSING_MANIFEST_MALFORMED", true), // Parse error.
            -12641: ("PARSING_MANIFEST_MALFORMED", true), // Invalid URL.
            -12888: ("IO_UNSPECIFIED", false), // No segments yet, or stuck.
            -12642: ("IO_UNSPECIFIED", false), // Unchanged for two reads.
            -16840: ("IO_BAD_HTTP_STATUS", true), // HTTP 401.
            -16845: ("IO_BAD_HTTP_STATUS", false), // HTTP 4xx.
            -16846: ("IO_BAD_HTTP_STATUS", false), // HTTP 5xx.
            -16847: ("IO_BAD_HTTP_STATUS", false), // HTTP 500.
            -16848: ("IO_BAD_HTTP_STATUS", false), // HTTP 502.
            -16849: ("IO_BAD_HTTP_STATUS", false), // HTTP 503.
            -16850: ("IO_BAD_HTTP_STATUS", false), // HTTP 504.
            -12661: ("IO_BAD_HTTP_STATUS", false), // HTTP 503.
            -12660: ("IO_BAD_HTTP_STATUS", true), // HTTP 403.
            -12937: ("IO_BAD_HTTP_STATUS", true), // Authentication error.
            -12938: ("IO_BAD_HTTP_STATUS", true), // HTTP 404.
            -16839: ("IO_NETWORK_CONNECTION_TIMEOUT", false), // Playlist.
            -12645: ("IO_NETWORK_CONNECTION_TIMEOUT", false), // Media.
            -12889: ("IO_NETWORK_CONNECTION_TIMEOUT", false), // Segment.
            -12875: ("IO_NETWORK_CONNECTION_TIMEOUT", false), // Request.
            -12971: ("PARSING_CONTAINER_MALFORMED", true), // Not MPEG-2 TS.
            -12848: ("PARSING_CONTAINER_MALFORMED", true), // No moov atom.
            -12847: ("DECODING_FORMAT_UNSUPPORTED", true), // Unsupported media.
        ],
        AVFoundationErrorDomainName: [
            -11864: ("DECODING_FORMAT_UNSUPPORTED", true), // Asset format.
            -11855: ("DECODING_FAILED", true), // Cannot decode.
            -11848: ("DECODING_FORMAT_EXCEEDS_CAPABILITIES", true), // Device.
            -11833: ("DECODING_FORMAT_UNSUPPORTED", true), // No decoder.
            -11829: ("PARSING_CONTAINER_MALFORMED", true), // Corrupt file.
            -11828: ("DECODING_FORMAT_UNSUPPORTED", true), // Not recognized.
            -11821: ("DECODING_FAILED", true), // Fails to decode.
            -11866: ("IO_UNSPECIFIED", false), // The stream stopped.
        ],
    ]

    /// The code and whether it is terminal for an error in [domain].
    static func entry(domain: String, code: Int) -> (name: String, isTerminal: Bool)? {
        let domain = domain == NSOSStatusErrorDomain ? "CoreMediaErrorDomain" : domain
        return known[domain]?[code]
    }

    /// The known error behind [error], following its underlying errors.
    static func entry(for error: Error) -> (name: String, isTerminal: Bool)? {
        var current: NSError? = error as NSError
        while let error = current {
            if let entry = entry(domain: error.domain, code: error.code) { return entry }
            current = error.userInfo[NSUnderlyingErrorKey] as? NSError
        }
        return nil
    }

    /// The `HlsPlaybackErrorReason` of [code].
    static func reason(for code: String) -> String {
        switch code {
        case "IO_UNSPECIFIED", "IO_NETWORK_CONNECTION_FAILED",
             "IO_NETWORK_CONNECTION_TIMEOUT", loadTimeout:
            return "network"
        case "IO_BAD_HTTP_STATUS", "IO_FILE_NOT_FOUND",
             "PARSING_CONTAINER_MALFORMED", "PARSING_MANIFEST_MALFORMED":
            return "source"
        case "DECODING_FAILED", "DECODING_FORMAT_EXCEEDS_CAPABILITIES",
             "DECODING_FORMAT_UNSUPPORTED":
            return "decoder"
        default:
            return "other"
        }
    }
}

private let AVFoundationErrorDomainName = "AVFoundationErrorDomain"
