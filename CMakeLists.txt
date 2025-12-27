cmake_minimum_required(VERSION 3.18)

project(sqlsmith_proto
  LANGUAGES C CXX
  VERSION "1.0.0"
)

find_program(SHELL sh)
find_program(ECHO echo)

set(CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake" ${CMAKE_MODULE_PATH})
set(CMAKE_INCLUDE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake" ${CMAKE_INCLUDE_PATH})

include(SetBuildParallelLevel)

option(OSS_FUZZ "Enable support of OSS Fuzz" OFF)
option(ENABLE_BUILD_PROTOBUF "Enable building Protobuf library" ON)

if(NOT CMAKE_CXX_COMPILER_ID STREQUAL "Clang" OR
   NOT CMAKE_C_COMPILER_ID STREQUAL "Clang")
  message(FATAL_ERROR
      "\n"
      "Building is supported with Clang compiler only.\n"
      " $ rm -rf build\n"
      " $ cmake -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -S . -B build\n"
      " $ cmake --build build --parallel\n"
      "\n")
endif()

find_package(Protobuf)
if (NOT Protobuf_FOUND)
  set(ENABLE_BUILD_PROTOBUF ON)
endif()

include(BuildSQLite)

SetBuildParallelLevel(CMAKE_BUILD_PARALLEL_LEVEL)

enable_testing()
add_subdirectory(tests)
