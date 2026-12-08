# Manifest repozytorium publicznego NYTS

> Implementation update (2026-09-14): the local public candidate is now in
> `public-repository/nyts-product-use/`. All public documentation is in English.
> Only the final 1999–2025 respondent-level RDS is distributed; annual source
> and intermediate datasets are rebuilt from producer inputs. Public copies
> use relative source paths, and `080` no longer depends on `tonames.R`.
> The executable selection is `doc/public_export_manifest.json`; export logic
> is in `doc/export_public_repository.py`, with English templates in
> `doc/public_repository_templates/`. The original proposal below is retained
> as a planning record; these implementation decisions supersede its pending
> data-distribution and path decisions. The current candidate records package
> versions without a `renv` bootstrap. Citation authorship and the GitHub
> destination remain to be supplied before remote release metadata are created.

Stan: propozycja zakresu wydania, 2026-09-14. Dokument roboczy; nie należy do pakietu publicznego. Nie wykonuje eksportu ani nie zmienia kodu analitycznego.

Podstawa: bieżące pliki robocze, w szczególności `manuscript/02_methods.md`, `manuscript/08_tables_and_figures.md`, `manuscript/09_results_selection.md`, skrypt rycin oraz wejścia i wyjścia skryptów R. HEAD przy sporządzaniu manifestu: `c8b6e9113fbde39467dbf61da98f2f91dbfc1bdf`. Część materiałów, w tym `manuscript/` i metadane, nie jest obecnie śledzona w Git; sam ten commit nie identyfikuje całej zawartości roboczej.

## 1. Zasada wydzielenia

Repozytorium robocze pozostaje źródłem zmian. Publiczne repozytorium otrzyma własną historię Git i wyłącznie jawnie wybrane pliki. Eksport nie kopiuje `.git`, całych katalogów przez wildcard ani wszystkich plików śledzonych w repozytorium roboczym. Plik nieujęty w pozytywnej liście nie jest publikowany automatycznie. Wyłączenie oznacza pominięcie w eksporcie, a nie usunięcie z warsztatu.

Na pierwsze wydanie proponujemy zachować istniejące nazwy i ścieżki kodu, `data/`, `metadata/`, `figures/` oraz wybranych plików `manuscript/`. Skrypty zakładają uruchamianie z katalogu głównego. Porządek zapewnią selekcja zawartości i README; przenoszenie skryptów do nowych katalogów wymagałoby dodatkowych zmian ścieżek.

Statusy:

- **Włączyć** — element pozytywnej listy; przed wydaniem podlega wspólnej kontroli przenośności i zgodności wyników.
- **Dostosować** — element potrzebny, ale nie należy kopiować jego bieżącej wersji bez wskazanej poprawki lub redakcji.
- **Decyzja** — proponowana zawartość lub sposób dystrybucji wymagają rozstrzygnięcia; eksport ma ją pominąć do czasu aktualizacji manifestu.
- **Utworzyć** — brak gotowego artefaktu publicznego; pozycja nie jest istniejącym plikiem do skopiowania.
- **Wyłączyć** — pozostawić wyłącznie w warsztacie.

## 2. Trzy ścieżki odtwarzania

1. **Tabele i ryciny z opublikowanych estymat:** trzy pełne tabele CSV → `manuscript/build_results_assets.R` → Table 1 i Figures 1–3. Ta ścieżka nie przelicza estymat ankietowych.
2. **Estymaty z danych analitycznych:** końcowy RDS oraz wymagane metadane → analizy główne, wrażliwości i testy. Dla `180` dodatkowo potrzebne są roczne RDS do odzyskiwania demografii; obecny końcowy RDS nie wystarcza do całej ścieżki.
3. **Pełne odtworzenie od danych NYTS:** oficjalne roczne pliki SAS, katalogi formatów i wymagane codebooki → `010`–`060` → analizy i ryciny. Pliki wejściowe mają być jednoznacznie opisane w instrukcji pozyskania i rejestrze źródeł.

Publiczny pakiet powinien umożliwiać ścieżkę 1 bez mikrodanych, a ścieżkę 3 po pozyskaniu udokumentowanych źródeł. Sposób dostarczenia gotowych danych dla ścieżki 2 pozostaje do decyzji. Nie deklarujemy jeszcze pomyślnego odtworzenia żadnej ścieżki w czystym środowisku.

## 3. Kod — źródło i ścieżka docelowa

W tabeli „bez zmian” oznacza identyczną ścieżkę względną w nowym repozytorium, nie gwarancję braku potrzebnych poprawek kodu.

| Źródło robocze | Cel publiczny | Status | Rola / warunek |
| --- | --- | --- | --- |
| `010-structure.r` | bez zmian | Dostosować | Inwentaryzacja SAS i dokumentacji; zapisywać przenośne ścieżki. |
| `020-extract-data.r` | bez zmian | Dostosować | Import SAS i katalogów formatów, roczne RDS, etykiety; przenośne ścieżki w danych i logach. |
| `025-fill-value-labels-from-codebooks.r` | bez zmian | Włączyć | Uzupełnianie etykiet 2021–2025; wymaga `pdftotext` i pięciu konkretnych PDF wymienionych w kodzie. |
| `030-candidate-concepts.r` | bez zmian | Włączyć | Kandydaci do harmonizacji; potrzebny do odtworzenia crosswalku. |
| `040-build-harmonization-crosswalk.r` | bez zmian | Włączyć | Reguły, wybór zmiennych i wartości, crosswalk `v0.1.0`. |
| `050-harmonize-yearly.r` | bez zmian | Włączyć | Harmonizacja roczna i audyt wyboru zmiennych. |
| `060-build-final-crosssection.r` | bez zmian | Włączyć | Zbiór końcowy, słownik, dostępność i taksonomia produktów. |
| `080-multiuse-trends.r` | bez zmian | Dostosować | Pełne pary produktów i wynik bazowy dla testu stałych zestawów; usunąć lub zastąpić zależność `source("~/Dropbox/RFn/tonames.R")` po sprawdzeniu jej użycia. |
| `090-frequency-intensity-trends.r` | bez zmian | Włączyć | Wyniki częstotliwości; baza porównawcza testów `170` i `180`. |
| `095-fda-2025-benchmark.r` | bez zmian | Włączyć | Benchmark FDA/CDC przywołany w Methods i Results. |
| `120-user-type-decomposition.r` | bez zmian | Włączyć | Rozłączne typy użytkowników, Figure 1B. |
| `130-parallel-product-system-report.r` | bez zmian | Włączyć | Table 1, Figures 1A i 2, współużywanie rodzin. |
| `140-product-count-definition-sensitivity.r` | bez zmian | Włączyć | Wrażliwość na definicję liczenia, baza testów. |
| `150-scientific-product-taxonomy.r` | bez zmian | Włączyć | Dokumentacja taksonomii i wskaźniki; korzysta z taksonomii zapisanej przez `060`. |
| `160-fixed-product-sensitivity.r` | bez zmian | Włączyć | Figure 3, stałe zestawy, kontrasty i audyty. |
| `170-common-scale-frequency-sensitivity.r` | bez zmian | Włączyć | Wspólna skala i kontrasty częstotliwości. |
| `180-subgroup-robustness.r` | bez zmian | Włączyć | Analizy szkoły i płci; zależności od danych rocznych muszą być jawne. |
| `survey-design-utils.r` | bez zmian | Włączyć | Estymacja ankietowa, niepewność i reguły raportowania. |
| `fixed-product-utils.r` | bez zmian | Włączyć | Definicje stałych zestawów i estymacja. |
| `common-frequency-utils.r` | bez zmian | Włączyć | Mapowanie skali częstotliwości. |
| `subgroup-robustness-utils.r` | bez zmian | Włączyć | Dekodowanie i odzyskiwanie demografii z kontrolą identyfikatorów. |
| `test-fixed-product-sensitivity.r` | bez zmian | Włączyć | Testy konstrukcji zestawów i zgodności bazowych estymat; wymaga wyników `080`, `140`, `160`. |
| `test-common-scale-frequency.r` | bez zmian | Włączyć | Granice kategorii, klasyfikacje i zgodność bazowa; wymaga wyników `090`, `170`. |
| `test-subgroup-robustness.r` | bez zmian | Włączyć | Demografia, mianowniki, estymaty i supresja; wymaga wyników `090`, `140`, `160`, `180` oraz RDS. |
| `manuscript/build_results_assets.R` | bez zmian | Włączyć | Odtworzenie tabeli, podpisów i trzech rycin z CSV. |

Docelowa kolejność pełnego uruchomienia: `010 → 020 → 025 → 030 → 040 → 050 → 060`, następnie `080 → 090 → 095 → 120 → 130 → 140 → 150 → 160 → 170 → 180`, trzy testy i generator materiałów artykułu. Każdy skrypt uruchamiać jako osobny proces `Rscript`, ponieważ część skryptów czyści środowisko. Kolejność jest propozycją wynikającą z inspekcji kodu, do sprawdzenia pełnym przebiegiem.

## 4. Dane i metadane

Poniższe listy są jawne. Dla pozycji wieloplikowych należy przed eksportem rozwinąć listę na pojedyncze ścieżki i zapisać sumy kontrolne. Nie należy rozszerzać jej o pliki o podobnych nazwach.

| Źródło robocze | Cel publiczny | Status | Rola / warunek |
| --- | --- | --- | --- |
| `data/final/nyts_1999_2025_crosssection.rds` | ta sama ścieżka albo osobny depozyt danych | Decyzja | Preferowany gotowy punkt startowy; ustalić zasady redystrybucji, licencję i miejsce dystrybucji; sprawdzić zapisane ścieżki źródłowe. Nie zastępuje wejść do odzyskiwania demografii. |
| Roczne foldery `1999`, `2000`, `2002`, `2004`, `2006`, `2009`, `2011`–`2025` | lokalne foldery o tych samych nazwach, po pobraniu przez użytkownika | Wyłączyć z eksportu | Nie kopiować całych folderów. W rejestrze źródeł wyszczególnić wymagane SAS, katalogi formatów i PDF, wersje, adresy pobrania oraz sumy kontrolne. |
| `data/raw/nyts_<rok>_raw.rds` dla 21 fal | ta sama ścieżka, generowana przez `020` | Wyłączyć z eksportu | Odtwarzane lokalnie; zachować możliwość odtworzenia demografii dla `180`. Opcjonalny gotowy pakiet tych danych wymaga osobnej decyzji. |
| `data/intermediate/nyts_<rok>_harmonized.rds` dla 21 fal | ta sama ścieżka, generowana przez `050` | Wyłączyć z eksportu | Pliki pośrednie odtwarzane w pełnym przebiegu. |
| `metadata/nyts_file_manifest.csv`, `metadata/nyts_extraction_log.csv`, `metadata/nyts_variable_metadata.csv` | bez zmian | Dostosować | Rejestr wejść, log importu i słownik źródłowy; zawierają lokalne ścieżki `/Users/...`. |
| `metadata/nyts_value_labels.csv`, `metadata/nyts_value_labels_2021_2025_codebook.csv`, `metadata/nyts_value_label_coverage.csv` | bez zmian | Włączyć | Etykiety, uzupełnienia i pokrycie; potrzebne także do audytu demografii. |
| `metadata/nyts_candidate_variables.csv`, `metadata/nyts_candidate_concept_availability.csv`, `metadata/nyts_product_measure_availability.csv` | bez zmian | Włączyć | Audyt kandydatów, wyboru i zakresu pomiaru. |
| `metadata/harmonization/versions.csv` | bez zmian | Włączyć | Rejestr wersji harmonizacji. |
| `metadata/harmonization/v0.1.0/concepts.csv`, `metadata/harmonization/v0.1.0/variable_crosswalk.csv`, `metadata/harmonization/v0.1.0/value_crosswalk.csv`, `metadata/harmonization/v0.1.0/concept_year_availability.csv`, `metadata/harmonization/v0.1.0/quality_checks.csv`, `metadata/harmonization/v0.1.0/README.md` | bez zmian | Włączyć | Pełna specyfikacja przyjętej harmonizacji; opublikować także kod jej budowy. |
| `metadata/nyts_harmonized_yearly_log.csv`, `metadata/nyts_harmonized_availability.csv`, `metadata/nyts_harmonized_concept_year_counts.csv`, `metadata/nyts_harmonized_downgrade_log.csv` | bez zmian | Włączyć | Zastosowane mapowania, zakres i degradacja miar. |
| `metadata/nyts_final_year_summary.csv`, `metadata/nyts_final_column_dictionary.csv`, `metadata/nyts_final_column_year_availability.csv` | bez zmian | Włączyć | Liczebności, słownik końcowy i dostępność zmiennych. |
| `data/intermediate/nyts_<rok>_harmonized_variable_log.csv` dla 21 fal | bez zmian | Włączyć | Audyt per fala. Lata: 1999, 2000, 2002, 2004, 2006, 2009, 2011, 2012, 2013, 2014, 2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025. |

Wspólna kontrola przed eksportem: sprawdzić ścieżki także we wszystkich innych metadanych i w RDS. Zamiana ścieżki na względną musi zachować identyfikację źródła, a nie usuwać informację o pochodzeniu obserwacji. Zmiany techniczne nie mogą zmieniać zmiennych analitycznych ani wyników.

## 5. Wyniki publiczne — dokładna lista

Wszystkie niżej wymienione pliki mają status **Włączyć**, zachowują ścieżki i istnieją w warsztacie. Pełne tabele wieloletnie są podstawowymi wynikami; nie publikujemy automatycznie wszystkich ich skrótów rocznych i wariantów graficznych.

### 5.1. Materiały główne i ich źródła

| Źródło = cel | Producent | Zastosowanie |
| --- | --- | --- |
| `figures/nyts_parallel_product_metrics_trends.csv` | `130` | Table 1, Figures 1A i 2, pełne wyniki produktów. |
| `figures/nyts_user_type_decomposition_trends.csv` | `120` | Figure 1B, typy użytkowników i liczebności fal. |
| `figures/nyts_fixed_product_trends.csv` | `160` | Figure 3 i pełne wyniki stałych zestawów. |
| `manuscript/08_tables_and_figures.md` | generator materiałów | Table 1 oraz podpisy i odnośniki rycin. |
| `manuscript/figures/figure_1_composition.png` | generator materiałów | Figure 1, raster. |
| `manuscript/figures/figure_1_composition.svg` | generator materiałów | Figure 1, wektor. |
| `manuscript/figures/figure_2_frequency.png` | generator materiałów | Figure 2, raster. |
| `manuscript/figures/figure_2_frequency.svg` | generator materiałów | Figure 2, wektor. |
| `manuscript/figures/figure_3_multiple_use.png` | generator materiałów | Figure 3, raster. |
| `manuscript/figures/figure_3_multiple_use.svg` | generator materiałów | Figure 3, wektor. |

### 5.2. Suplement, audyt i wyniki wymagane przez testy

W każdej komórce poniżej wymieniono pojedyncze nazwy plików. Wspólny katalog źródłowy i docelowy to `figures/`.

| Blok / producent | Pliki |
| --- | --- |
| Benchmark / `095` | `nyts_2025_fda_benchmark.csv` |
| Pary produktów i baza testów / `080` | `nyts_pairwise_co_use_trends.csv`, `nyts_multiuse_count_trends.csv` |
| Baza testów częstotliwości / `090` | `nyts_frequency_intensity_trends.csv` |
| Rodziny produktów / `130` | `nyts_product_family_count_trends.csv`, `nyts_product_family_co_use_trends.csv`, `nyts_product_family_co_use_2025.csv` |
| Definicje liczby / `140` | `nyts_product_count_definition_sensitivity_trends.csv`, `nyts_product_count_definition_category_shares.csv`, `nyts_product_count_definition_reclassification_trends.csv`, `nyts_product_count_definition_crosstab_2025.csv` |
| Taksonomia / `060`, `150` | `nyts_scientific_product_taxonomy.csv`, `nyts_scientific_taxonomy_indicator_trends.csv` |
| Stałe zestawy / `160` | `nyts_fixed_product_baskets.csv`, `nyts_fixed_product_availability.csv`, `nyts_fixed_product_sample_audit.csv`, `nyts_fixed_product_endpoint_changes.csv`, `nyts_fixed_product_pairwise.csv`, `nyts_fixed_product_pairwise_changes.csv` |
| Wspólna skala / `170` | `nyts_common_scale_frequency_mapping.csv`, `nyts_common_scale_frequency_audit.csv`, `nyts_common_scale_frequency_trends.csv`, `nyts_common_scale_frequency_endpoint_changes.csv` |
| Podgrupy / `180` | `nyts_subgroup_trends.csv`, `nyts_subgroup_demographic_audit.csv`, `nyts_subgroup_recovered_value_mapping.csv`, `nyts_subgroup_endpoint_checks.csv`, `nyts_subgroup_fixed_basket.csv`, `nyts_subgroup_latest_leading_product.csv`, `nyts_subgroup_school_level.png`, `nyts_subgroup_sex.png` |

Sparowane różnice są rekordami pełnych tabel trendów (`full_minus_fixed` dla stałych zestawów), a nie osobnymi plikami.

`nyts_fixed_product_trends.csv` jest wymieniony w sekcji 5.1 i nie powinien być eksportowany dwukrotnie. Wycinek rodzin z 2025 r. zachowujemy, ponieważ jest wskazany bezpośrednio jako źródło liczb w Results. Pozostałe zestawienia najnowszego roku mogą powstać przy uruchomieniu kodu, ale nie muszą być częścią wydania.

## 6. Dokumentacja do redakcji i utworzenia

| Źródło | Cel publiczny | Status | Zakres |
| --- | --- | --- | --- |
| `README.md` | `README.md` | Dostosować | Cel badania, trzy ścieżki odtwarzania, kolejność, wymagania, mapa wyników i cytowanie. Obecny opis zakresu śledzenia nie odpowiada już zawartości repozytorium. |
| `.gitignore` | `.gitignore` | Dostosować | Osobne reguły publiczne: śledzić wybrane metadane, kod `.R` i `.r`, materiały artykułu; pomijać pobrane dane i odtwarzane pliki pośrednie. Nie kopiować bieżących reguł bez zmian. |
| `doc/01_nyts_harmonization_pipeline.md`, `doc/02_nyts_product_definitions.md` | te same ścieżki | Dostosować | Publiczna dokumentacja danych i definicji; sprawdzić zgodność z Methods, odnośniki i zakres wydania. |
| `doc/03_scientific_product_taxonomy.md`, `doc/06_user_type_decomposition.md`, `doc/07_parallel_product_system_indicators.md`, `doc/08_product_count_definition_sensitivity.md`, `doc/09_fixed_product_sensitivity.md`, `doc/10_common_scale_frequency_sensitivity.md`, `doc/11_subgroup_robustness.md` | `doc/supplement.md` | Dostosować | Zredagować jeden suplement z ustaloną numeracją i linkami do pełnych CSV. Sprawdzić także odnośniki do rycin niewłączonych do wydania. Nie kopiować siedmiu rozdziałów jako równoległych wersji tekstu artykułu. |
| brak | `doc/reproduction.md` | Utworzyć | Komendy, wejścia, czas i wymagania sprzętowe po pomiarze, oczekiwane wyniki i testy. |
| brak | `data/README.md` | Utworzyć | Pozyskanie źródeł, warunki użycia, lokalne rozmieszczenie, decyzja o gotowym RDS i ograniczenie ścieżki podgrup. |
| brak | `metadata/source_files.tsv` | Utworzyć | Jawny wykaz wymaganych źródeł: rok, rola, nazwa, wersja/data, URL, docelowa ścieżka, SHA-256. Nie kopiować wszystkich PDF z folderów rocznych. |
| brak | `renv.lock`, `renv/activate.R`, `.Rprofile` | Utworzyć | Przypięte środowisko R dla faktycznie zweryfikowanego przebiegu, bez biblioteki pakietów i cache. |
| brak | `run_all.R` | Utworzyć | Uruchomienie etapów w osobnych procesach, jawny wybór ścieżki odtwarzania i kontrola brakujących wejść. |
| brak | `LICENSE`, `data/LICENSE` | Decyzja | Ustalić osobno zasady kodu oraz danych; doprecyzować intencję formalnej domeny publicznej. Nie przypisywać własnej licencji cudzym źródłom. |
| brak | `CITATION.cff`, `.zenodo.json` | Utworzyć | Uzgodnione autorstwo, ORCID, tytuł, wersja, licencja i powiązanie z artykułem; sprawdzić spójność obu plików. |
| brak | `CHANGELOG.md`, `metadata/release_checksums.sha256` | Utworzyć | Zakres wersji i sumy kontrolne opublikowanych artefaktów, bez samoodwołania pliku sum. |

Zależności widoczne w kodzie: `data.table`, `haven`, `ggplot2`, `scales`, `survey` i bazowy `grid`; ponadto `pdftotext` oraz obsługa urządzeń PNG/Cairo i SVG. Ostateczne wersje i zależności pośrednie ustalić przy budowie środowiska, nie na podstawie samej listy `library()`.

Skrypty `120`–`180` generują również robocze rozdziały w `doc/`. W publicznym przebiegu trzeba oddzielić te raporty pomocnicze od zredagowanego suplementu: mogą być lokalnymi wynikami odtworzenia, ale nie powinny nadpisywać finalnej dokumentacji ani być automatycznie dodawane do wydania.

## 7. Wyłączenia

| Element | Powód |
| --- | --- |
| `.git/`, konfiguracja lokalnych narzędzi, ten manifest i przyszły skrypt eksportu roboczego | Osobna historia publiczna; organizacja warsztatu nie jest wynikiem badania. |
| `070-daily-use-trends.r` i jego samodzielne ryciny | Miary codziennego używania są w pełnych wynikach `130`; nie stwierdzono zależności włączonych testów od wyjść `070`. |
| `100-ipums-nyts-comparison.r`, `110-originality-claim-matrix.r`, `doc/12_ipums_nyts_comparison.md`, `doc/13_originality_claim_matrix.md` oraz ich wyniki | Materiały porównawcze i argumentacja oryginalności, poza wybranym pakietem reprodukcyjnym. Cytowanie IPUMS pozostaje w dokumentacji naukowej. |
| `doc/04_results_interpretation_daily_and_multiuse.md`, `doc/05_results_interpretation_frequency_intensity.md`, `doc/00_README.md` | Robocze interpretacje i przewodnik po szerszym warsztacie; zastąpi je publiczny README i suplement. |
| `manuscript/09_results_selection.md` i pozostałe pliki `manuscript/` poza jawną listą | Notatki redakcyjne i roboczy tekst. Ewentualny finalny artykuł/preprint stanowi osobną decyzję. |
| `articles/`, `doc/manuscript.docx`, `doc/md21docxl.sh`, `doc/files.txt`, `markdown_table.R` | Literatura, robocze składanie dokumentów i pomocniczy kod poza sprawdzonym łańcuchem materiałów głównych. |
| `data/final/nyts_1999_2023_crosssection.rds`, `data/final/nyts_1999_2023_crosssection.csv`, `data/final/nyts_1999_2025_crosssection.csv` | Starszy zakres lub redundantny format; ewentualny format wymiany danych wymaga jawnego dodania. |
| `metadata/nyts_value_labels_2021_2023_codebook.csv`, `metadata/codebook_text/` | Starsze uzupełnienie i odtwarzany tekst PDF. |
| Pozostałe pliki `figures/`, niewymienione w sekcji 5 | Duplikaty, skróty, warianty i inne wyniki warsztatu. Kod może je odtworzyć lokalnie, lecz nie eksportujemy ich automatycznie. |

## 8. Warunki gotowości do eksportu i wydania

- [ ] Ustalić dystrybucję gotowego RDS i sposób zapewnienia wejść podgrup; zachować pełną ścieżkę od źródeł.
- [ ] Uzupełnić rejestr źródeł, prawa/licencje i metadane autorstwa.
- [ ] Usunąć zależność `080` od prywatnego pliku; sprawdzić cały włączony kod pod kątem innych zależności spoza pakietu.
- [ ] Zastąpić bezwzględne ścieżki przenośnymi w kodzie, metadanych i danych; porównać zmienne analityczne przed i po zmianie.
- [ ] Ustalić publiczną wersję suplementu, README i instrukcji; sprawdzić wszystkie odnośniki.
- [ ] Rozwinąć manifest do jednoznacznej listy pojedynczych plików z docelowymi ścieżkami, statusem i sumami kontrolnymi. Brak pozycji, kolizja celu lub status nierozstrzygnięty mają zatrzymać eksport wymaganej części, a nie być pomijane po cichu.
- [ ] Zweryfikować kompletność 21 fal i jawny wybór zbioru 1999–2025; nie polegać na przypadkowej obecności najnowszego RDS w folderze.
- [ ] Uruchomić publiczny pakiet w czystym katalogu bez dostępu do warsztatu: generator materiałów, pełny pipeline oraz trzy istniejące testy.
- [ ] Porównać estymaty, CI, mianowniki, flagi supresji i kontrasty z zatwierdzonymi wynikami; tolerancje numeryczne opisać. Sprawdzić wizualnie Table 1 i Figures 1–3.
- [ ] Zapisać wersje środowiska, sumy kontrolne i wynik weryfikacji. Dopiero tak przygotowany stan oznaczyć jako release przeznaczony do zamrożenia.

Na etapie tego manifestu wykonano inspekcję plików i zależności. Nie wykonano eksportu, przeliczenia analiz, zmiany licencji, utworzenia zdalnego repozytorium ani publikacji na GitHub/Zenodo.
