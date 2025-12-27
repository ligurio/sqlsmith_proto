# sqlsmith_proto

SQLsmith is a grammar-based SQL test and SQL query generator.
Its paragon is SQLsmith, which proved valuable for quality
assurance in SQL databases.

It currently supports generating queries for SQLite 3 and
Tarantool. To add support for another RDBMS, you need to implement
CMake module that builds an SQL library.

### Building

```sh
git clone https://github.com/ligurio/sqlsmith_proto
cd sqlsmith_proto
CC=clang CXX=clang++ cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build --parallel
```

CMake options:

- `OSS_FUZZ` enables support of OSS Fuzz.
- `ENABLE_BUILD_PROTOBUF` enables building Protobuf library,
  otherwise system library is used.

### Running

```sh
cmake --build build --target test
cd build && RUNS=100000 ctest -R sqlsmith_proto --verbose
<snipped>
1: Done 100000 runs in 5 second(s)
```

### License

Copyright (C) 2025-2026 [Sergey Bronnikov](https://bronevichok.ru/),
released under the MIT license. See a full Copyright Notice in the
LICENSE file.
