-- The filter for the barcode pack: Open Food Facts products of Ukraine and Czechia, one text row each.
-- Open Food Facts is under the Open Database License 1.0, and so is the result.
-- Run with DuckDB: duckdb -cmd "set variable dump = 'food.parquet'; set variable result = 'off-ua-cz.tsv'" -f off-extract.sql
create macro clean(text) as nullif(trim(regexp_replace(text, '\s+', ' ', 'g')), '');
create macro name_in(names, language) as clean(list_filter(names, lambda entry: entry.lang = language)[1].text);
create macro per_100(nutriments, nutrient) as cast(list_filter(nutriments, lambda entry: entry.name = nutrient)[1]."100g" as varchar);

create temp table result as
select
    code,
    name_in(product_name, 'uk') as name_uk,
    name_in(product_name, 'ru') as name_ru,
    name_in(product_name, 'cs') as name_cs,
    name_in(product_name, 'en') as name_en,
    name_in(product_name, 'main') as name_main,
    lang as main_language,
    clean(split_part(brands, ',', 1)) as brand,
    clean(quantity) as quantity,
    product_quantity_unit as quantity_unit,
    nutrition_data_per as printed_per,
    per_100(nutriments, 'energy-kcal') as energy_kcal,
    coalesce(per_100(nutriments, 'energy-kj'), per_100(nutriments, 'energy')) as energy_kj,
    per_100(nutriments, 'proteins') as protein,
    per_100(nutriments, 'fat') as fat,
    per_100(nutriments, 'saturated-fat') as saturated_fat,
    per_100(nutriments, 'carbohydrates') as carbohydrate,
    per_100(nutriments, 'sugars') as sugars,
    per_100(nutriments, 'fiber') as fibre,
    per_100(nutriments, 'salt') as salt,
    per_100(nutriments, 'alcohol') as alcohol_vol,
    coalesce(unique_scans_n, 0) as scans,
    strftime(make_timestamp(last_modified_t * 1000000), '%Y-%m-%d') as modified_on,
    categories_tags[-1] as category
from read_parquet(getvariable('dump'))
where list_has_any(countries_tags, ['en:ukraine', 'en:czech-republic', 'en:czechia'])
    or (length(code) = 13 and (starts_with(code, '482') or starts_with(code, '859')))
order by code;

copy result to (getvariable('result')) (format csv, delimiter '\t', header, quote '', escape '', nullstr '');
