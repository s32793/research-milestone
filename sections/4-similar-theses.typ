= Similar articles and theses

== Gorilla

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

_What it is._ Apache IoTDB is an open-source time-series database made of a native file format, TsFile, with specially designed encoding, 
and an engine that handles delayed data arrival and queries @wang2025apacheiotdb. 

_How it works._ IoTDB organizes data in a tree of devices and sensors. TsFile stores each series in a compact, encoded, column-oriented 
layout and indexes it by device @wang2025apacheiotdb. The engine is designed to handle readings that arrive late or out of order, 
and to process queries efficiently @wang2025apacheiotdb.
