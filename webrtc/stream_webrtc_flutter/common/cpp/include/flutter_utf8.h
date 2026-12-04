#ifndef FLUTTER_WEBRTC_UTF8_HXX
#define FLUTTER_WEBRTC_UTF8_HXX

#include <cstddef>
#include <string>

namespace stream_webrtc_flutter_plugin {

// Returns [input] as valid UTF-8, replacing every invalid byte with '?'.
// Strings sent over the method channel are UTF-8 decoded on the Dart side.
inline std::string SanitizeUtf8(const std::string& input) {
  std::string out;
  out.reserve(input.size());
  const size_t n = input.size();
  size_t i = 0;
  while (i < n) {
    const unsigned char c = static_cast<unsigned char>(input[i]);
    size_t len;
    if (c < 0x80) {
      len = 1;
    } else if ((c >> 5) == 0x6) {
      len = 2;
    } else if ((c >> 4) == 0xE) {
      len = 3;
    } else if ((c >> 3) == 0x1E) {
      len = 4;
    } else {
      len = 0;
    }
    bool valid = len > 0 && i + len <= n;
    for (size_t k = 1; valid && k < len; ++k) {
      valid = (static_cast<unsigned char>(input[i + k]) & 0xC0) == 0x80;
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
