We should use **INT/BIGINT** when we need simple, sequential IDs with better storage efficiency and indexing performance.

We should use **GUIDs** when we need globally unique IDs, especially in distributed systems where multiple services generate IDs independently.

**In general:** Numbers are better for performance and storage, while GUIDs are better for uniqueness across multiple systems.