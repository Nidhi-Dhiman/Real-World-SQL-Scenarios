 Practical PostgreSQL examples
Let's assume we have two tables:
- source_customer – original customer data.
- target_customer – migrated customer data.
Example 1: Record count validation
Question: How do you check whether all records were migrated?
SELECT COUNT(*) AS source_count
FROM source_customer;

SELECT COUNT(*) AS target_count
FROM target_customer;


Purpose:
- Compare source and target record counts.
- Identify potential missing or extra records.
Example:
Database	Record count
Source	10,000
Target	9,850

There is a difference of 150 records that needs investigation.
Example 2: NULL value validation
Question: How do you identify missing mandatory values?
SELECT *
FROM target_customer
WHERE customer_id IS NULL
   OR first_name IS NULL
   OR last_name IS NULL;


Purpose:
- Identify records with missing mandatory information.
- Check whether required business fields are populated.
Example 3: Duplicate record validation
Question: How do you identify duplicate records?
SELECT customer_id, COUNT(*) AS duplicate_count
FROM target_customer
GROUP BY customer_id
HAVING COUNT(*) > 1;


Purpose:
- Identify duplicate customer IDs.
- Investigate whether duplicate records were introduced during migration.
Example 4: Missing records validation
Question: How do you identify records that exist in the source but are missing in the target?
SELECT s.customer_id
FROM source_customer s
LEFT JOIN target_customer t
    ON s.customer_id = t.customer_id
WHERE t.customer_id IS NULL;


Purpose:
- Identify missing target records.
- Investigate migration failures or filtering conditions.
Example 5: Data transformation validation
Suppose the source system stores customer status as:
- A = Active
- I = Inactive
The target system expects the full descriptions.
SELECT
    s.customer_id,
    s.status AS source_status,
    t.customer_status AS target_status
FROM source_customer s
JOIN target_customer t
    ON s.customer_id = t.customer_id
WHERE
    CASE
        WHEN s.status = 'A' THEN 'Active'
        WHEN s.status = 'I' THEN 'Inactive'
        ELSE 'Unknown'
    END
    IS DISTINCT FROM t.customer_status;


Purpose:
- Verify that transformation rules were correctly applied.
- Identify records where source and target values do not match the expected business logic.
Example 6: Referential integrity validation
Question: How do you identify orphan records?

Suppose you have customer and customer_orders tables.
SELECT o.order_id, o.customer_id
FROM customer_orders o
LEFT JOIN target_customer c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

Purpose:
- Identify orders that reference customers who do not exist in the target customer table.
- Validate relationships between database tables.
Example 7: Date validation
Question: How do you identify invalid business dates?
SELECT *
FROM customer
WHERE date_of_birth > CURRENT_DATE;


Purpose:
- Identify future dates of birth.
- Validate date-related business rules.

3. Important PostgreSQL concepts
SQL concept	How you use it
COUNT()	Record count validation
GROUP BY / HAVING	Duplicate identification
IS NULL	Missing data validation
INNER JOIN	Matching records
LEFT JOIN	Missing and orphan records
CASE WHEN	Business rule validation
COALESCE()	Handle NULL values
EXCEPT	Compare datasets
ROW_NUMBER()	Identify duplicate rows
IS DISTINCT FROM	NULL-safe comparison
