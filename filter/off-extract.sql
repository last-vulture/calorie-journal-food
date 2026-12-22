-- The filter for the barcode pack: Open Food Facts products of Ukraine and Czechia, one text row each.
-- Open Food Facts is under the Open Database License 1.0, and so is the result.
-- It needs two exports of the same night. food.parquet fills the gaps of labels with estimates and does not mark them.
-- openfoodfacts-products.jsonl.gz keeps the two apart, in an old and a new format, so a value counts only if it is no
-- estimate there.
-- Run with DuckDB: duckdb -cmd "set variable dump = 'food.parquet'; set variable labels = 'openfoodfacts-products.jsonl.gz'; set variable result = 'off-ua-cz.tsv'" -f off-extract.sql
create macro clean(text) as nullif(trim(regexp_replace(text, '\s+', ' ', 'g')), '');
create macro name_in(names, language) as clean(list_filter(names, lambda entry: entry.lang = language)[1].text);
create macro per_100(nutriments, printed, nutrient) as
    case when list_contains(printed, nutrient)
    then cast(list_filter(nutriments, lambda entry: entry.name = nutrient)[1]."100g" as varchar) end;

create macro printed_in_old_format(nutriments) as
    list_transform(
        list_filter(json_keys(nutriments), lambda field: ends_with(field, '_100g')),
        lambda field: replace(field, '_100g', '')
    );
create macro printed_in_new_format(nutrients) as
    list_filter(
        json_keys(nutrients),
        lambda nutrient: json_extract_string(nutrients, '/' || nutrient || '/source') <> 'estimate'
    );
create temp table product as
select
    code,
    product_name,
    lang,
    brands,
    quantity,
    product_quantity_unit,
    nutrition_data_per,
    nutriments,
    unique_scans_n,
    last_modified_t,
    categories_tags
from read_parquet(getvariable('dump'))
where list_has_any(countries_tags, ['en:ukraine', 'en:czech-republic', 'en:czechia'])
    or (length(code) = 13 and (starts_with(code, '482') or starts_with(code, '859')));

create temp table label as
select
    code,
    any_value(
        coalesce(
            printed_in_new_format(json_extract(nutrition, '$.aggregated_set.nutrients')),
            printed_in_old_format(nutriments)
        )
    ) as printed
from read_ndjson(
    getvariable('labels'),
    columns = {code: 'VARCHAR', nutriments: 'JSON', nutrition: 'JSON'}
)
where code in (select code from product)
group by code;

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
    per_100(nutriments, printed, 'energy-kcal') as energy_kcal,
    coalesce(per_100(nutriments, printed, 'energy-kj'), per_100(nutriments, printed, 'energy')) as energy_kj,
    per_100(nutriments, printed, 'proteins') as protein,
    per_100(nutriments, printed, 'fat') as fat,
    per_100(nutriments, printed, 'saturated-fat') as saturated_fat,
    per_100(nutriments, printed, 'carbohydrates') as carbohydrate,
    per_100(nutriments, printed, 'sugars') as sugars,
    per_100(nutriments, printed, 'fiber') as fibre,
    per_100(nutriments, printed, 'salt') as salt,
    per_100(nutriments, printed, 'alcohol') as alcohol_vol,
    coalesce(unique_scans_n, 0) as scans,
    strftime(make_timestamp(last_modified_t * 1000000), '%Y-%m-%d') as modified_on,
    categories_tags[-1] as category
from product
left join label using (code)
order by code;

copy result to (getvariable('result')) (format csv, delimiter '\t', header, quote '', escape '', nullstr '');
