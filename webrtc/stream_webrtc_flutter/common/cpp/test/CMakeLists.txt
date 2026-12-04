# Unit tests for the parts of the shared C++ code that do not need Flutter or
# libwebrtc. Run with:
#
#   cmake -S common/cpp/test -B build/cpp_test
#   cmake --build build/cpp_test
#   ctest --test-dir build/cpp_test --output-on-failure
cmake_minimum_required(VERSION 3.14)
project(stream_webrtc_flutter_cpp_test LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

enable_testing()

add_executable(flutter_utf8_test flutter_utf8_test.cc)
target_include_directories(flutter_utf8_test PRIVATE ../include)
add_test(NAME flutter_utf8_test COMMAND flutter_utf8_test)
