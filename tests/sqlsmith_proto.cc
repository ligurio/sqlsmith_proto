#include <string>
#include <iostream>
#include <stdio.h>
#include <sqlite3.h>

#include <libprotobuf-mutator/port/protobuf.h>
#include <libprotobuf-mutator/src/libfuzzer/libfuzzer_macro.h>
#include "sql_query.pb.h"
#include "sql_query_proto_to_string.h"

DEFINE_PROTO_FUZZER(const sql_query::SQLQuery &query) {
	std::string query_str = sql_fuzzer::SQLQueryToString(query);

	if (::getenv("SQLSMITH_DUMP_PROTO") && query_str.size() != 0) {
		std::cout << "_________________________" << std::endl;
		std::cout << query_str << std::endl;
		std::cout << "-------------------------" << std::endl;
	}

	if (query_str.length() == 0)
		return;

	/* Database connection object. */
	sqlite3 *db;

	/* Open an in-memory database. */
	int rc = sqlite3_open(":memory:", &db);
	assert(rc == SQLITE_OK);

	char *zErrMsg = 0;
	rc = sqlite3_exec(db, query_str.data(), 0, 0, &zErrMsg);
	if (rc != SQLITE_OK) {
		const char *verbose = ::getenv("SQLSMITH_VERBOSE");
		if (!verbose)
			fprintf(stderr, "SQL error: %s\n", zErrMsg);
		sqlite3_free(zErrMsg);
	}

	/* Close the database connection. */
	sqlite3_close(db);
}
