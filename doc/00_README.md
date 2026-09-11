# Przebieg pracy — kolejność czytania

Dokumenty mają prefiksy `01`–`13`, więc sortowanie według nazwy daje zalecaną kolejność lektury: przygotowanie danych → definicje → wyniki → analizy wrażliwości → ocena wkładu pracy.

Jest to porządek logiczny, a nie chronologia ostatnich zmian ani kolejność uruchamiania skryptów R. Dokumenty były uzupełniane w toku pracy, dlatego wcześniejsze rozdziały zawierają też odsyłacze do późniejszych sprawdzeń. Kolejność wykonywania analiz opisuje [README projektu](../README.md).

| Nr | Dokument | Rola w przebiegu pracy |
| --- | --- | --- |
| 01 | [Przygotowanie danych](01_nyts_harmonization_pipeline.md) | Źródła, harmonizacja, budowa zbioru przekrojowego i walidacja względem FDA. |
| 02 | [Definicje produktów i miar](02_nyts_product_definitions.md) | Zakres pytań, dostępność produktów w kolejnych falach i reguły harmonizacji. |
| 03 | [Taksonomia naukowa](03_scientific_product_taxonomy.md) | Klasyfikacja produktów według zawartości tytoniu oraz sposobu używania; podstawa interpretacji wyników. |
| 04 | [Pierwsze wyniki: używanie codzienne i wielu produktów](04_results_interpretation_daily_and_multiuse.md) | Trendy podstawowych wskaźników oraz współużywanie produktów. |
| 05 | [Rozszerzenie: częstotliwość i intensywność](05_results_interpretation_frequency_intensity.md) | Liczba dni używania w populacji i wśród użytkowników oraz miary częstego używania. |
| 06 | [Typy użytkowników](06_user_type_decomposition.md) | Podział na rozłączne wzorce używania produktów i zmiany ich udziałów. |
| 07 | [Łączny obraz systemu produktów](07_parallel_product_system_indicators.md) | Zestawienie rozpowszechnienia, częstotliwości i współużywania w jednym ujęciu. |
| 08 | [Wrażliwość na definicję liczby produktów](08_product_count_definition_sensitivity.md) | Porównanie liczenia kategorii FDA/CDC z ostrożnym grupowaniem produktów doustnych. |
| 09 | [Wrażliwość na zmieniający się zakres produktów](09_fixed_product_sensitivity.md) | Porównania przy stałym zestawie produktów dostępnych w analizowanych falach. |
| 10 | [Wrażliwość na skalę częstotliwości](10_common_scale_frequency_sensitivity.md) | Sprawdzenie wyników po sprowadzeniu odpowiedzi do wspólnych historycznych przedziałów. |
| 11 | [Sprawdzenie wyników w podgrupach](11_subgroup_robustness.md) | Weryfikacja głównych wniosków według poziomu szkoły i, uzupełniająco, płci. |
| 12 | [Porównanie z IPUMS NYTS](12_ipums_nyts_comparison.md) | Ocena rozszerzenia zakresu danych, produktów i możliwości analitycznych. |
| 13 | [Wkład własny i oryginalność pracy](13_originality_claim_matrix.md) | Podsumowanie wkładu projektu na tle istniejących danych i badań. |

Plik `files.txt` zawiera te same 13 rozdziałów w tej samej kolejności, bez niniejszego spisu treści. Istniejący skrypt `md21docxl.sh` korzysta z tej listy przy łączeniu rozdziałów do Worda; należy uruchamiać go z katalogu `doc` (`sh md21docxl.sh`).
