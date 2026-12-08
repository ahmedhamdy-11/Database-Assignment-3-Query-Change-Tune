### Task 6 — Reading the Plan

The execution plan shows that SQL Server uses a Clustered Index Scan on the Invoices table, which represents 64% of the estimated query cost.

The scan reads 401,643 actual rows, compared to 205,417 estimated rows.

The Sort operator represents 35% of the estimated cost because SQL Server needs to sort invoices by the calculated Remaining amount.

SQL Server uses Nested Loops to join Invoices with StudentProfiles and performs a Clustered Index Seek on StudentProfiles using its primary key.

The execution statistics show:

- Invoices Logical Reads: 11,007
- StudentProfiles Logical Reads: 326
- CPU Time: 1,156 ms
- Elapsed Time: 226 ms

SQL Server also suggests creating a nonclustered index on DueAtUtc with included columns to help improve the query performance.


## Task 8 — When the Estimate Is Wrong

### What Happened?

SQL Server performed a Sort operation on 100,000 rows from `dbo.LargeTable`.

The query needed to sort the data by `UnindexedValue` and `Payload`, but SQL Server did not have enough memory to complete the sort.

As a result, it used `tempdb` to store part of the sorted data. This is called a Sort Spill.

The execution plan showed this warning:

- Spill Level: 2
- Spilled Threads: 1
- Pages Written to tempdb: 5,138
- Pages Read from tempdb: 5,138
- Granted Memory: 1,024 KB
- Used Memory: 1,024 KB

### Why Did It Happen?

The problem started when the table statistics were changed using:

`UPDATE STATISTICS dbo.LargeTable WITH ROWCOUNT = 1, PAGECOUNT = 1;`

This made SQL Server believe that the table contained much less data than it actually did.

Because the estimated row count was incorrect, SQL Server requested a very small memory grant for the Sort operation.

However, the query actually processed 100,000 rows, so the available memory was not enough.

### What Does Spill Level 2 Mean?

Spill Level 2 means that the Sort operation needed multiple passes to process the data using `tempdb`.

Instead of completing the sort in memory, SQL Server had to write sorted data to temporary files and read it again.

This is more expensive than a simple memory-only sort.

### Why Is It Slow?

A Sort operation that fits in memory is usually faster.

When a spill happens, SQL Server needs extra disk I/O to write and read data from `tempdb`.

In this execution, it wrote 5,138 pages and read the same number of pages back.

This additional I/O increases execution time and puts extra pressure on `tempdb`.

### How Was It Fixed?

First, I updated the table statistics:

`UPDATE STATISTICS dbo.LargeTable WITH FULLSCAN;`

However, this alone did not remove the spill warning.

The final query used `OPTION (RECOMPILE, MIN_GRANT_PERCENT = 15)` to request a larger minimum memory grant and compile a fresh execution plan.

After this change, the Sort Spill warning disappeared from the execution plan.

### Conclusion

The main problem was insufficient memory for the Sort operation.

Incorrect statistics caused SQL Server to underestimate the data, while the larger memory grant in the final query allowed the Sort operation to complete without spilling to `tempdb`.


## Task 9 — One of Each (DISTINCT Operators)

### 9.1 — DISTINCT on an Unindexed Column

I used `DISTINCT` on the `UnindexedValue` column in `dbo.LargeTable`.

```sql
SELECT DISTINCT UnindexedValue
FROM dbo.LargeTable;
```

SQL Server used a **Hash Match (Aggregate)** operator to remove duplicate values.

This operator works by building a hash table in memory. It uses the column values as hash keys and keeps only one entry for each distinct value.

Since `UnindexedValue` has no index, SQL Server does not have the data already sorted by this column. A Hash Match is one way to find and remove duplicates without sorting all the rows first.

### 9.2 — The Cheaper Operator: Stream Aggregate

The cheaper operator is **Stream Aggregate**.

Stream Aggregate processes rows in order. It compares each value with the previous one and returns a value only when it finds a new group.

For SQL Server to use this operator efficiently, the input data must already be sorted by the column used in `DISTINCT`.

I created an index on `UnindexedValue`:

```sql
CREATE INDEX IX_LargeTable_UnindexedValue
ON dbo.LargeTable (UnindexedValue);
```

The index provides the values in sorted order, allowing SQL Server to use Stream Aggregate to remove duplicates without performing an additional Sort operation.

### 9.3 — DISTINCT on a Unique Column

I ran `DISTINCT` on the `Id` column, which is already a Primary Key.

```sql
SELECT DISTINCT Id
FROM dbo.LargeTable;
```

The `Id` column is unique, so duplicate values cannot exist.

SQL Server recognizes that the column is already unique and does not need an additional duplicate-removal operator.

The execution plan can use a Clustered Index Scan or another suitable access method to read the IDs without using Hash Match or Stream Aggregate.

### Conclusion

- **Hash Match (Aggregate):** Uses a hash table to remove duplicates.
- **Stream Aggregate:** Uses sorted input to remove duplicates more efficiently.
- **DISTINCT on a Primary Key:** Does not need duplicate removal because the values are already unique.



## Task 10 — The CTO's Question

### Numbers vs GUIDs for IDs

**1. Numeric IDs (INT / BIGINT)**

Advantages:
- Use less storage space than GUIDs.
- Indexes are smaller and usually faster.
- Sequential values make inserts more efficient.
- Easy to read and understand.

Disadvantages:
- IDs may conflict when combining data from different databases.
- IDs usually need to be generated by the database.

**2. GUIDs (UNIQUEIDENTIFIER)**

Advantages:
- Globally unique, even across different databases.
- Can be generated before inserting the record.
- Useful in distributed systems where multiple applications create records.

Disadvantages:
- Use more storage space (16 bytes).
- Indexes are larger.
- Random GUIDs can cause index fragmentation and slower inserts.

### Conclusion

Use INT or BIGINT for most IDs in a normal database because they are smaller and more efficient.

Use GUIDs when records need unique IDs across multiple databases or distributed applications.