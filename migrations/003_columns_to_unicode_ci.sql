-- Search terms now sort and match like every other table (utf8mb4_unicode_ci), which treats a few more spellings as
-- equal (ß and ss). Rows that become the same term on the same day, or the same synonym, are merged first, because
-- the tables allow each only once.

UPDATE `{PREFIX}search_logs` AS kept
JOIN (
    SELECT MIN(id) AS id, SUM(search_count) AS search_count
    FROM `{PREFIX}search_logs`
    GROUP BY search_term COLLATE utf8mb4_unicode_ci, search_date
    HAVING COUNT(*) > 1
) AS merged ON merged.id = kept.id
SET kept.search_count = merged.search_count;

DELETE extra
FROM `{PREFIX}search_logs` AS extra
JOIN `{PREFIX}search_logs` AS kept
    ON kept.search_date = extra.search_date
    AND kept.search_term COLLATE utf8mb4_unicode_ci = extra.search_term COLLATE utf8mb4_unicode_ci
    AND kept.id < extra.id;

DELETE extra
FROM `{PREFIX}search_synonyms` AS extra
JOIN `{PREFIX}search_synonyms` AS kept
    ON kept.term COLLATE utf8mb4_unicode_ci = extra.term COLLATE utf8mb4_unicode_ci
    AND kept.target COLLATE utf8mb4_unicode_ci = extra.target COLLATE utf8mb4_unicode_ci
    AND kept.id < extra.id;

ALTER TABLE `{PREFIX}search_logs` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE `{PREFIX}search_synonyms` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
