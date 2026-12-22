# Food packs with Ukrainian names

Two SQLite files with food values, made for an offline calorie diary. Names are in Ukrainian.

| File | Holds | Licence |
|---|---|---|
| `generic` | 7,653 plain foods and home dishes, per 100 g, with 15 vitamins and minerals | [CC BY 4.0](licences/CC-BY-4.0.txt) |
| `off_pack` | 26,173 products with a barcode, sold in Ukraine and Czechia, per 100 g or 100 ml | [ODbL 1.0](licences/ODbL-1.0.txt) |

[manifest.json](manifest.json) lists the current version, the size and the SHA-256 of each file.

## Sources and credit

**`generic`**

- Max Rubner-Institut (2025): Bundeslebensmittelschlüssel (BLS), Version 4.0. Karlsruhe. DOI [10.25826/Data20251217-134202-0](https://doi.org/10.25826/Data20251217-134202-0), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Changes: names translated, values converted to whole units, some rows replaced or completed from USDA.
- U.S. Department of Agriculture, Agricultural Research Service: [FoodData Central](https://fdc.nal.usda.gov/), SR Legacy and FNDDS, and the Table of Nutrient Retention Factors, Release 6. Public domain (CC0). Changes: carbohydrate converted to exclude fibre.
- Home dishes: own recipes, calculated from the foods above.

**`off_pack`** contains information from [Open Food Facts](https://world.openfoodfacts.org/), which is made available here under the [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Changes: products of Ukraine and Czechia only, implausible records left out, some names translated or corrected. [filter/](filter/) has the query that picks the records and its result. It ran on `food.parquet` of the [Open Food Facts dump](https://huggingface.co/datasets/openfoodfacts/product-database), revision `ba0c905` of 22 December 2026.

The two files stay separate, because their licences differ. The table `source` in each file repeats the credit.

## Good to know

- Carbohydrate is without fibre, as on EU labels.
- An unknown value is empty, never zero.
- Values are whole numbers: kcal in thousandths, nutrients in milligrams, vitamins and minerals in nanograms.
- Names were written and checked by AI agents, not by a dietitian. The values of home dishes are calculated from usual recipes, not measured.
- Barcode values are what people typed from labels. `label_problem` marks the ones that do not add up.
- This is no medical advice. The institutes and projects named above do not endorse these files.
