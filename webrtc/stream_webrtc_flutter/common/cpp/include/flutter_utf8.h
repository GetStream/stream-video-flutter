#ifndef FLUTTER_WEBRTC_UTF8_HXX
#define FLUTTER_WEBRTC_UTF8_HXX

#include <cstddef>
#include <string>

namespace stream_webrtc_flutter_plugin {

// Returns [input] as valid UTF-8 (RFC 3629), replacing every byte that does
// not start a well-formed sequence with '?'. Overlong encodings, surrogates
// and code points above U+10FFFF are invalid. Strings sent over the method
// channel are UTF-8 decoded on the Dart side.
inline std::string SanitizeUtf8(const std::string& input) {
  std::string out;
  out.reserve(input.size());
  const size_t n = input.size();
  size_t i = 0;
  while (i < n) {
    const unsigned char c = static_cast<unsigned char>(input[i]);
    // Sequence length and the allowed range of the second byte.
    size_t len = 0;
    unsigned char lo = 0x80;
    unsigned char hi = 0xBF;
    if (c < 0x80) {
      len = 1;
    } else if (c >= 0xC2 && c <= 0xDF) {
      len = 2;
    } else if (c == 0xE0) {
      len = 3;
      lo = 0xA0;
    } else if (c == 0xED) {
      len = 3;
      hi = 0x9F;
    } else if (c >= 0xE1 && c <= 0xEF) {
      len = 3;
    } else if (c == 0xF0) {
      len = 4;
      lo = 0x90;
    } else if (c == 0xF4) {
      len = 4;
      hi = 0x8F;
    } else if (c >= 0xF1 && c <= 0xF3) {
      len = 4;
    }
    bool valid = len > 0 && i + len <= n;
    for (size_t k = 1; valid && k < len; ++k) {
      const unsigned char b = static_cast<unsigned char>(input[i + k]);
      valid = k == 1 ? (b >= lo && b <= hi) : (b >= 0x80 && b <= 0xBF);
    }
    if (!valid) {
      out.push_back('?');
      ++i;
      continue;
    }
    out.append(input, i, len);
    i += len;
  }
  return out;
}

}  // namespace stream_webrtc_flutter_plugin

#endif  // FLUTTER_WEBRTC_UTF8_HXX
