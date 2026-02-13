add_library(fuzzer_config INTERFACE)

target_compile_options(
  fuzzer_config
  INTERFACE
    $<$<NOT:$<BOOL:${OSS_FUZZ}>>:
    -fsanitize=fuzzer
    >
    $<$<BOOL:${OSS_FUZZ}>:
    ${CXX}
    ${CXXFLAGS}
    >
)

# `-lc++` is required by Centipede.
# Some references are defined in `libc++` and used by Centipede,
# so -lc++ needs to come after centipede's lib.
target_link_libraries(
  fuzzer_config
  INTERFACE
    $<$<NOT:$<BOOL:${OSS_FUZZ}>>:
    -fsanitize=fuzzer
    >
    $<$<BOOL:${OSS_FUZZ}>:
    $ENV{LIB_FUZZING_ENGINE}
    -lc++
    >
)

add_executable(sqlsmith_proto_test
  sqlsmith_proto.cc
  sql_query_proto_to_string.cc
  sql_query_proto_to_string.h
)

add_library(sql-query-proto)

include(ProtobufMutator)

protobuf_generate(LANGUAGE cpp
  TARGET sql-query-proto
  PROTOS sql_query.proto
)

target_link_libraries(sql-query-proto
  ${PROTOBUF_LIBRARIES}
)

target_include_directories(sqlsmith_proto_test PUBLIC
  ${CMAKE_CURRENT_BINARY_DIR}
  ${SQL_INCLUDE_DIR}
)

target_link_libraries(sqlsmith_proto_test PUBLIC
  sql-query-proto
  ${SQL_LIBRARIES}
  ${LPM_LIBRARIES}
  fuzzer_config
)
