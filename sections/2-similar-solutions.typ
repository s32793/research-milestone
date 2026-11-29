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
  image("/figures/duck.svg", width: 25%),
  caption: [DuckDB logo]
)

_DuckDB_ is an embedded analytical database designed to run directly inside the host application without a separate server, storing persistent data in a single local file. While sharing _SQLite_ zero-dependecny deployemnt model. It is internaly achitectured for fast columnar scans and aggregations. @raasveldt2019duckdb

Internally, _DuckDB_ organizes data into horizontal groups stored by columns rather than by rows. That layout reduces I/O on wide or high-cardinality tables when queries read and aggregate only a few columns at a time. This design also makes column-wise compression—such as bit-packing, run-length encoding, and dictionary or ZSTD compression—more effective because values within a single column share the same type and distribution.

For continuous sensor logging on constrained devices, _DuckDB_ excels when edge
software needs fast local aggregations, multi-channel analytics, or compressed
historical queries without leaving the process. However, high-frequency single
writes, columnar memory buffers, and the lack of native time partitioning or
timestamp/float time-series encodings make it less efficient for continuous data collection than a dedicated time-series engine.


== VictoriaMetrics

#figure(
  image("/figures/victoriametrics.webp", width: 15%),
  caption: [VictoriaMetrics logo]
)
_VictoriaMetrics_ is a fast, scalable, open-source solution designed for storing and querying high-volume metrics data. It is available in both single-node and shared-nothing cluster deployments. _VictoriaMetrics_ is widely used in containerized production environments due to its high resource efficiency compared to competitors. @victoriametrics_docs

Its storage engine vmstorage buffers incoming metrics in memory, flushes them to disk as immutable files called parts grouped into time partitions, and merges them in the background. A separate index (IndexDB) maps metric names and labels to internal series IDs so queries can find matching data quickly.

It is fast because it shrinks disk and I/O overhead by converting decimal floats into scaled 64-bit integers and applying delta/delta-of-delta encoding followed by ZSTD compression. Instead of keeping large uncompressed series structures in RAM like other solutions' in-memory head blocks, VictoriaMetrics rapidly flushes data to sequential on-disk parts and relies on the OS page cache, avoiding heavy garbage collection pauses under high cardinality.

== Tsink

#figure(
  image("/figures/tsink.svg", width: 40%),
  caption: [Tsink logo]
)

Unlike other projects, _Tsink_ is not yet a production-ready database engine, but rather an implementation of an embeded time-series database engine, which is the subject of this thesis. 

_Tsink_ is alightweight time-series database written in _Rust_. Database can be embeded in _Rust_ or _Python_ applications, run as standalone server binary, or from a replicated cluster.
Database engine uses segmented WAL with crash-safe sync, LSM-style leveled compaction, adaptive delta/XOR/zstd encoding, mmap zero-copy reads, and configurable memory backpressure.
Also _Tsink_ provide a PromQL native parser and evaluator.
@aidlx_tsink

Although Tsink cannot serve as a reference baseline in this thesis due to its current immaturity, we will continue to monitor its updates and architectural decisions taken in theese project.
