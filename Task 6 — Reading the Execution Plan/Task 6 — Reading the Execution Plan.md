### MY EXPECTATION :
 STEP 1 => SQL SERVER will read invoices table  :
            1- table scan  if there is no indexes
            2- index seek or index scan if there is an index

 STEP 2 =>It will filter invoices based on PaidAmount < TotalAmount and DueAtUtc < SYSUTCDATETIME()

 STEP 3 => here it WILL relate each invoice with it's owner student 
        so i expect :-
            1- nested loop if the resulted number of invoices is small
            2- hash table if data is large

 STEP 4 => Calculate the remaining amount 
 STEP 5 => SORTING by  Remaining DESC
 STEP 6 => RETURNING FIRST 15 ROWS



### Measurements
After enabling SET STATISTICS I/O AND TIME ON. The query reported the following execution measurements:

| Metric           | Observed   |
| ---------------- | ---------- |
| **CPU time**     | **875 ms** |
| **Elapsed time** | 357 ms     |

### Actual Execution Plan

1- **Clustered Index Scan**
This is the initial operation, and SQL Server reads the invoice table via the clustered index.

| Number              | Value     |
| ------------------- | --------- |
| Estimated Cost      | 48%       |
| Actual Elapsed Time | 0.157 sec |
| Actual Rows Read    | 401,643   |
| Estimated Rows Read | 205,233   |



2- **Compute Scalar**
 Calculate expressions like ( i.TotalAmount - i.PaidAmount ) 

3- **Sort**

| Number              | Value     |
| ------------------- | --------- |
| Estimated Cost      | 51%       |
| Actual Elapsed Time | 0.310 sec |
| Actual Rows Read    | 59        |
| Estimated Rows Read | 15        |


4- **Nested Loops (Inner Join)**
This is the join operation that SQL Server has chosen.
What does it do?
1. It takes the set of invoices.
2. It iterates through each row.
3. It searches for the corresponding student in `StudentProfiles`.
4. It returns the matching rows.

| [Property]                     | Value  |
| ------------------------------ | ------ |
| Actual Number of Rows          | 58     |
| Estimated Number of Rows       | 15     |
| Actual Number of Executions    | 4      |
| Estimated Number of Executions | 1      |
| Estimated Subtree Cost         | 16.816 |
Estimated Subtree Cost => This is not the execution time; it is an estimated cost for the operation and all the operations contained within it.

5- **Clustered Index Seek**

This appears on the second path of the Nested Loops.
SQL Server uses it to access student records via the Clustered Index on the StudentProfiles table.

- Actual Rows: 58
- Estimated Rows: 16
- Actual Time: 0.001 sec
This is a very logical choice when using Nested Loops, as the "Seek" operation allows the system to locate the matching student record directly, rather than performing a full scan of the entire StudentProfiles table each time.


6- **Parallelism (Gather Streams)**

This means that SQL Server executed part of the query using parallelism.
 It distributed the workload across multiple worker threads.
This will explain, shortly, why the CPU time is greater than the elapsed time.

7- **Top**

The final result has 15 rows, which aligns with the requirements.

8-  **Final Compute Scalar and SELECT**



### Say where your guess was wrong?

My prediction was partly correct: I expected an index/table access on Invoices, a join, sorting, and a Top operator. The actual plan used a Clustered Index Scan, Nested Loops, Clustered Index Seek, Sort, Gather Streams, Compute Scalar, and Top.

The join strategy was Nested Loops with a Clustered Index Seek on StudentProfiles, rather than Hash Match or Merge Join. This is reasonable because SQL Server can use the clustered index to find the matching student for each invoice. I also did not explicitly predict parallel execution; Gather Streams shows that SQL Server used parallelism.
