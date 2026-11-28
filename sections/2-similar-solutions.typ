= Similar Solutions

This section compares systems that are close either in _deployment model_
(embeddable, in-process) or in _domain_ (time-series / IoT storage). For each
system we summarise how data are laid out on disk, how writes and reads work,
and what that implies for continuous sensor logging on constrained devices.

== SQLite

#figure(
  image("/figures/sqlite.jfif", width: 30%),
  caption: [SQLite logo]
)

_SQLite_ is the classic embedded relational database: it runs inside the
application process, needs no separate server, and stores everything in a
single local file (or in memory). That deployment style is what we
want for edge software. Internally, however, SQLite is a general-purpose store. 
There is no built-in notion of a time series, of time partitions, or of
specialised encoding for nearly regular timestamps. But still lot of application 
uses it to store timer series data.

_SQLite_ engine tokenize SQL statements, the parser assemble tokens into a _Abstract Syntax Tree_, and the _code generator_ parse that tree to generate bytecode that perform the work of the SQL statement. Underneath that, B-Tree layer organizes tables and indexs into a fixed-size pages. The _pager_ is responsible for a page cache, transactions (rollback and atomic commit) and takes care of locking of the database file. The page cache implementation uses _Write-Ahead Logging(WAL)_ to ensure data integrity and crash recovery. Finally, _Virtual File System(VFL)_ isolates the database core from operating-system spefics so entire engine can work independently from OS file system. @sqlite_arch

The usage of B-Trees become bottlenech for high-volume time-series data because every new sample inserts into a B-Tree and update indexes across storage pages, slowing down continuous appends comparing to time-series-native engines.

== DuckDB

#figure(
  image("/figures/DuckDB-logo-2025.svg", width: 30%),
  caption: [DuckDB logo]
)


== InfluxDB

#figure(
  image("/figures/influxdb-logo-png_seeklogo-521173.png", width: 40%),
  caption: [InfluxDB logo]
)

== Tsink

#figure(
  image("/figures/logo.svg", width: 30%),
  caption: [Tsink logo]
)

Unlike other projects, _Tsink_ is not yet a production-ready database engine, but rather an implementation of an embeded time-series database engine, which is the subject of this thesis. 

_Tsink_ is alightweight time-series database written in _Rust_. Database can be embeded in _Rust_ or _Python_ applications, run as standalone server binary, or from a replicated cluster.
Database engine uses segmented WAL with crash-safe sync, LSM-style leveled compaction, adaptive delta/XOR/zstd encoding, mmap zero-copy reads, and configurable memory backpressure.
Also _Tsink_ provide a PromQL native parser and evaluator.
@aidlx_tsink

Although Tsink cannot serve as a reference baseline in this thesis due to its current immaturity, we will continue to monitor its updates and architectural decisions taken in theese project.
