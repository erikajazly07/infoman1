# Task 2: Relational Schema Notation — ToolShare (`toolshare_prelim`)

Below is the complete relational schema translated from the Task 2 Logical ERD, with primary keys underlined (`<u>pk</u>`) and foreign keys annotated (`[FK]`):

1. **storage_location**(<u>location_code</u>, description)
2. **member**(<u>member_id</u>, member_name, phone, join_date)
3. **tool**(<u>tool_id</u>, tool_name, category, purchase_date, location_code [FK -> storage_location.location_code])
4. **certification**(<u>cert_id</u>, cert_name)
5. **tool_requirement**(<u>tool_id</u> [FK -> tool.tool_id], <u>cert_id</u> [FK -> certification.cert_id])
6. **member_certification**(<u>member_id</u> [FK -> member.member_id], <u>cert_id</u> [FK -> certification.cert_id], completion_date)
7. **borrowing**(<u>borrow_id</u>, member_id [FK -> member.member_id], tool_id [FK -> tool.tool_id], borrow_date, return_date)

### Resolution Summary
* **M:N `member` — `tool` (borrows):** Resolved via the **`borrowing`** junction table with surrogate primary key `borrow_id`, foreign keys `member_id` and `tool_id`, and relationship attributes `borrow_date` and nullable `return_date` (allowing the same member to borrow the same tool multiple times across different dates).
* **M:N `member` — `certification` (completes):** Resolved via the **`member_certification`** junction table with composite primary key `(member_id, cert_id)` and relationship attribute `completion_date`.
* **M:N `tool` — `certification` (requires):** Resolved via the **`tool_requirement`** junction table with composite primary key `(tool_id, cert_id)`.
* **N:1 `tool` — `storage_location` (stored in):** Resolved by placing `location_code [FK]` inside `tool` with a `NOT NULL` constraint to enforce total participation of every tool in a storage location.
