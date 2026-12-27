CREATE TABLE b(k BLOB PRIMARY KEY, v);
INSERT INTO b VALUES(x'', 0), (x'00', 1), (x'0000', 2), (x'01', 3), (x'00ff', 4), ('t', 5), (6, 6), (NULL, 7);
SELECT quote(k), v FROM b ORDER BY k;
SELECT v FROM b WHERE k = x'0000';
SELECT v FROM b WHERE k > x'00' ORDER BY k DESC;
INSERT INTO b VALUES(x'0000', 9);
SELECT typeof(k), count(*), min(k) = max(k) FROM b GROUP BY typeof(k) ORDER BY 1;
SELECT DISTINCT length(k) FROM b ORDER BY 1;
