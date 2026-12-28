-- Explicit NULLs distinguish rejected inputs from zero metres.
\pset format unaligned
\pset null 'NULL'
SELECT height, omt_as_height(height) AS metres
FROM (VALUES
    ('2'), ('2 m'), ('3m'), (' -1.5 m '), ('0'), ('1.2e2'),
    ('10 ft'), ('2.5ft'), ('6'''), ('12"'), ('6 in'),
    ('7''4"'), ('7'' 4"'), ('0''6.5"'), ('-0''6"'),
    (NULL), (''), ('m'), ('1 mile'), ('2 cm'), ('1,2 m'),
    ('3-4 m'), ('1m2'), ('3''12"'), ('3''4'), ('3''4" extra')
) AS heights(height);
