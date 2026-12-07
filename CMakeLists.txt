cmake_minimum_required(VERSION 3.14)
project(hello LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Бібліотека з логікою, яку тестуємо
add_library(mathlib src/mathlib.cpp)
target_include_directories(mathlib PUBLIC include)

# Виконуваний файл hello
add_executable(hello src/main.cpp)
target_link_libraries(hello PRIVATE mathlib)

# Юніт-тести (GoogleTest + CTest)
enable_testing()

include(FetchContent)
FetchContent_Declare(
  googletest
  URL https://github.com/google/googletest/archive/refs/tags/v1.14.0.zip
)
# Windows: використовувати той самий CRT, що й проєкт
set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
set(INSTALL_GTEST OFF CACHE BOOL "" FORCE)
FetchContent_MakeAvailable(googletest)

add_executable(unit_tests tests/test_basic.cpp)
target_link_libraries(unit_tests PRIVATE mathlib GTest::gtest_main)

include(GoogleTest)
gtest_discover_tests(unit_tests)
