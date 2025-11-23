import Foundation
import SQLite3

// Helper constant for SQLite text/blob bindings. Mirrors C macro SQLITE_TRANSIENT.
let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)


