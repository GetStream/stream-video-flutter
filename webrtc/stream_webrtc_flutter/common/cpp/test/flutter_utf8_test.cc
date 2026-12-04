#include "flutter_utf8.h"

#include <cstdio>
#include <string>

using stream_webrtc_flutter_plugin::SanitizeUtf8;

namespace {

int failures = 0;

void Expect(const char* name, const std::string& input,
            const std::string& expected) {
  const std::string actual = SanitizeUtf8(input);
  if (actual != expected) {
    std::fprintf(stderr, "FAIL %s: expected \"%s\", got \"%s\"\n", name,
                 expected.c_str(), actual.c_str());
    ++failures;
  }
}

}  // namespace

int main() {
  Expect("empty", "", "");
  Expect("ascii", "{0.0.1.00000000}.{a1b2}", "{0.0.1.00000000}.{a1b2}");
  Expect("two-byte", "h\xC3\xA9llo", "h\xC3\xA9llo");
  Expect("three-byte", "ok\xE2\x82\xAC", "ok\xE2\x82\xAC");
  Expect("four-byte", "\xF0\x9F\x98\x80x", "\xF0\x9F\x98\x80x");
  Expect("lone continuation", "\x80" "a", "?a");
  Expect("invalid lead", "\xFF\xFE", "??");
  Expect("truncated at end", "a\xE2\x82", "a??");
  Expect("missing continuation", "\xC3" "a", "?a");
  Expect("garbage then text", "\xC3\x28\x9F" "abc", "?(?abc");
  Expect("embedded null", std::string("a\0b", 3), std::string("a\0b", 3));
  Expect("boundaries", "\xC2\x80\xEF\xBF\xBF\xF4\x8F\xBF\xBF",
         "\xC2\x80\xEF\xBF\xBF\xF4\x8F\xBF\xBF");
  Expect("overlong two-byte", "\xC0\xAF\xC1\xBF", "????");
  Expect("overlong three-byte", "\xE0\x80\xAF", "???");
  Expect("overlong four-byte", "\xF0\x80\x80\xAF", "????");
  Expect("surrogate", "\xED\xA0\x80", "???");
  Expect("above U+10FFFF", "\xF4\x90\x80\x80", "????");
  Expect("lead above F4", "\xF5\x80\x80\x80", "????");

  if (failures > 0) {
    std::fprintf(stderr, "%d test(s) failed\n", failures);
    return 1;
  }
  std::printf("All SanitizeUtf8 tests passed\n");
  return 0;
}
