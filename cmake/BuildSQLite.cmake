set(SQLITE_TAG "master")
set(SQLITE_SOURCE_DIR "${PROJECT_BINARY_DIR}/bundled-sqlite-prefix/src/bundled-sqlite")
set(SQL_LIBRARY "${PROJECT_BINARY_DIR}/bundled-sqlite-prefix/src/bundled-sqlite/libsqlite3.a")

set(CFLAGS "${CMAKE_C_FLAGS} -fno-omit-frame-pointer")
set(CFLAGS "${CFLAGS} -fsanitize=fuzzer-no-link")
set(LDFLAGS "-fsanitize=fuzzer-no-link")
if (OSS_FUZZ)
  set(LDFLAGS "${CFLAGS} ${LDFLAGS}")
endif (OSS_FUZZ)

if (CMAKE_BUILD_TYPE STREQUAL "Debug")
  set(CFLAGS "${CFLAGS} ${CMAKE_C_FLAGS_DEBUG}")
  set(LDFLAGS "${LDFLAGS} ${CMAKE_C_FLAGS_DEBUG}")
endif (CMAKE_BUILD_TYPE STREQUAL "Debug")

include(ExternalProject)

ExternalProject_Add(bundled-sqlite
  GIT_REPOSITORY https://github.com/sqlite/sqlite
  GIT_TAG ${SQLITE_TAG}
  GIT_PROGRESS TRUE
  GIT_SHALLOW TRUE
  GIT_REMOTE_UPDATE_STRATEGY REBASE
  CONFIGURE_COMMAND cd <SOURCE_DIR> && ./configure
  BUILD_COMMAND cd <SOURCE_DIR> && make -j
    CC=${CMAKE_C_COMPILER}
    CFLAGS=${CFLAGS}
    LDFLAGS=${LDFLAGS}
  INSTALL_COMMAND ""
  BUILD_BYPRODUCTS ${SQL_LIBRARY}
)

add_library(bundled-libsqlite STATIC IMPORTED GLOBAL)
set_target_properties(bundled-libsqlite PROPERTIES
  IMPORTED_LOCATION ${SQL_LIBRARY})
add_dependencies(bundled-libsqlite bundled-sqlite)

set(SQL_LIBRARIES bundled-libsqlite)
set(SQL_INCLUDE_DIR ${SQLITE_SOURCE_DIR})

unset(SQLITE_TAG)
unset(SQLITE_SOURCE_DIR)
unset(SQL_LIBRARY)
