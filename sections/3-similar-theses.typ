= Similar articles and theses

== Gorilla

#figure(
  image("/figures/grorila.png", width: 20%),
  caption: [Facebook Gorila logo]
)

_What it is._ The in-memory TSDB developed by Facebook (Meta) for real-time system health and performance monitoring. 
The database acts as a fast write-through cache for recent monitoring metrics before persisting older 
data to long-term storage like HBase @pelkonen2015gorilla.

_How it works._ Gorilla incorporates a new time series compression algorithms, XOR floating-point encoding 
and delta-of-delta encoding, that allows to compress each by series down from 16 bytes to an 
average of 1.37 bytes, a 12x reduction in size, which allows to store data in memory. This reduces 
query latency by 73x and improves query throughput by 14x when compared to a traditional 
database (HBase)-backed time series data.

_What is different._ The difference in systems lays in the fact that while Gorilla's persistent storage is external and network-based, 
our implementation will use purely embedded design - the in-memory layer acting as a write-through cache
and persistent local disk storage.

== Apache IoTDB

#figure(
  image("/figures/apacheiotdb.png", width: 30%),
  caption: [Apache IoTDB logo]
)

_What it is._ Apache IoTDB is an open-source time-series database made of a native file format, TsFile, with specially designed encoding, 
and an engine that handles delayed data arrival and queries @wang2025apacheiotdb. 

_How it works._ IoTDB organizes data in a tree of devices and sensors. TsFile stores each series in a compact, encoded, column-oriented 
layout and indexes it by device. The engine is designed to handle readings that arrive late or out of order, 
and to process queries efficiently @wang2025apacheiotdb.

_What is different._ IoTDB is a full-featured system that also covers distributed deployment, advanced analysis 
and out-of-order data, and the implementation is in Java. Our engine has a much smaller scope: it assumes readings arrive in time order 
and are appended, so it needs no out-of-order handling and no complex compaction, which keeps it small enough for strict RAM
and disk budgets.

== EmbedDB

_What it is._ EmbedDB is an embedded, key-value time-series database used on the smallest devices with extremely limited amount of 
computing power @schoenit2024embeddb.

_How it works._ Records are stored as key-value pairs, where the timestamp acts as the key, and data can be searched both by 
timestamp and by value. The developer pre-allocates all memory the system uses, including its page buffers, so the memory 
footprint is known in advance and can be as low as 4 KB of RAM. Simple SQL queries such as filtering and aggregation are also supported.
EmbedDB runs on resource-constrained devices such as Arduino boards, where SQLite cannot run. Authors also claim that on 
Raspberry Pi EmbedDB is 5 times faster for time series query processing and runs with high performance on Arduino-based 
systems that SQLite and other previous systems cannot @embeddb2024longer.

_What is different._ EmbedDB is designed to work with devices that are too small too run SQLite and usually do not have an operating
system. Our system on the other hand requires Linux and is not expected to work on "bare-metal". EmbedDB avoids WAL and uses page
buffers instead that buffer the current page in memory before writing to storage. Unflushed records sitting in volatile 
SRAM are lost during a sudden power cut. Also, EmbedDB indexes data with a spline-based key index and per-page bitmaps 
for values, whereas we store min, max, sum and count in each block header so that many aggregate queries can be answered 
without reading the data.