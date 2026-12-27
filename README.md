# Food packs with Ukrainian names

Two SQLite files with food values, made for an offline calorie diary. Names are in Ukrainian.

| File | Holds | Licence |
|---|---|---|
| `generic` | 8,685 plain foods and home dishes, per 100 g, with 15 vitamins and minerals | [CC BY 4.0](licences/CC-BY-4.0.txt) |
| `off_pack` | 26,569 products with a barcode, sold in Ukraine and Czechia, per 100 g or 100 ml | [ODbL 1.0](licences/ODbL-1.0.txt) |

[manifest.json](manifest.json) lists the current version, the size and the SHA-256 of each file.

## Sources and credit

**`generic`**

- Max Rubner-Institut (2025): Bundeslebensmittelschlüssel (BLS), Version 4.0. Karlsruhe. DOI [10.25826/Data20251217-134202-0](https://doi.org/10.25826/Data20251217-134202-0), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes: names translated, values converted to whole units, some rows replaced or completed from USDA.
- U.S. Department of Agriculture, Agricultural Research Service: [FoodData Central](https://fdc.nal.usda.gov/), SR Legacy and FNDDS, and the Table of Nutrient Retention Factors, Release 6. Public domain (CC0). Changes: carbohydrate converted to exclude fibre.
- Anses (2020): Ciqual French food composition table. DOI [10.5281/zenodo.4770202](https://doi.org/10.5281/zenodo.4770202), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes: a few foods only, names translated, values converted to whole units, vitamin A recalculated.
- Ministry of Education, Culture, Sports, Science and Technology, Japan: [Standard Tables of Food Composition in Japan](https://www.mext.go.jp/a_menu/syokuhinseibun/mext_00001.html), Eighth Revised Edition, supplemented 2023, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes: a few foods only, names translated, values converted to whole units, carbohydrate converted to exclude fibre, vitamin A and salt recalculated.
- Norwegian Food Safety Authority (2026): [Matvaretabellen, the Norwegian Food Composition Table](https://www.matvaretabellen.no/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes: only iodine of foods that the other tables leave open, converted to whole units.
- Home dishes: own recipes, calculated from the foods above.
- Dishes named after a restaurant chain: values of USDA for the restaurants in the USA, or own recipes. The line under the name says which. None of the values come from the chains, and they do not endorse these files.

**`off_pack`** contains information from [Open Food Facts](https://world.openfoodfacts.org/), which is made available here under the [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Changes: products of Ukraine and Czechia only, implausible records left out, values that Open Food Facts estimated from the ingredients left out, some names translated or corrected. For 309 products of Ukraine that had a photo of the label and no values, AI agents read the values from the photo: [filter/off-photo-labels.tsv](filter/off-photo-labels.tsv). For a few labels that were typed in wrong, such as a tenth of every value, we corrected the values: [filter/off-corrected-labels.tsv](filter/off-corrected-labels.tsv). [filter/](filter/) has the query that picks the records and its result. It ran on `food.parquet` of the [Open Food Facts dump](https://huggingface.co/datasets/openfoodfacts/product-database), revision `e826c20` of 27 December 2026, and on the full export `openfoodfacts-products.jsonl.gz` of the same night, which tells label values from estimates.

The two files stay separate, because their licences differ. The table `source` in each file repeats the credit.

## Good to know

- Carbohydrate is without fibre, as on EU labels.
- An unknown value is empty, never zero.
- Values are whole numbers: kcal in thousandths, nutrients in milligrams, vitamins and minerals in nanograms.
- Names were written and checked by AI agents, not by a dietitian. The values of home dishes are calculated from usual recipes, not measured.
- Tablets, capsules and fish oil by the spoon are hidden from the search: values for 100 g do not help there. Their barcodes stay.
- Barcode values are what people typed from labels, or what was read from their photos of labels. `label_problem` marks the ones that do not add up.
- This is no medical advice. The institutes and projects named above do not endorse these files.
