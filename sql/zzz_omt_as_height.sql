/******************************************************************************
### omt_as_height ###

Parse an [OSM height](https://wiki.openstreetmap.org/wiki/Key:height) in metres.
Bare numbers and values ending in `m` use metres. Feet (`ft` or `'`), inches
(`in` or `"`) and combined feet and inches (`7'4"`) are converted to metres.
In a combined measurement the inch component must be less than 12.

__Parameters:__

- `text` i - Height from a tag.

__Returns:__ `numeric` or NULL for malformed values or unsupported units.
******************************************************************************/
CREATE OR REPLACE FUNCTION omt_as_height(i text)
RETURNS numeric AS
$$
DECLARE
    h text := btrim(i, E' \t\n\r');
    parts text[];
BEGIN
    IF h LIKE '%''%"' THEN
        -- The sign applies to the entire measurement, including -0'6".
        parts := regexp_match(h, '^([+-]?)(\d+)\s*''\s*(\d+(?:\.\d+)?)"$');
        IF parts[3]::numeric < 12 THEN
            RETURN (parts[2]::numeric * 12 + parts[3]::numeric)
                 * CASE parts[1] WHEN '-' THEN -0.0254 ELSE 0.0254 END;
        END IF;
        RETURN NULL;
    END IF;

    RETURN CASE
        WHEN h LIKE '%m' THEN CleanNumeric(left(h, -1))
        WHEN h LIKE '%ft' THEN CleanNumeric(left(h, -2)) * 0.3048
        WHEN h LIKE '%''' THEN CleanNumeric(left(h, -1)) * 0.3048
        WHEN h LIKE '%in' THEN CleanNumeric(left(h, -2)) * 0.0254
        WHEN h LIKE '%"' THEN CleanNumeric(left(h, -1)) * 0.0254
        ELSE CleanNumeric(h)
    END;
END;
$$
LANGUAGE plpgsql STRICT IMMUTABLE PARALLEL SAFE;
