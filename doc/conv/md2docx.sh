#!/bin/sh

# Konwersja wszystkich plików .md w bieżącym katalogu do .docx
# Wymaga zainstalowanego pandoc

if ! command -v pandoc >/dev/null 2>&1; then
    echo "Błąd: pandoc nie jest zainstalowany albo nie ma go w PATH."
    exit 1
fi

found=0

for file in ./*.md; do
    # Jeśli nie ma żadnych plików .md, wzorzec zostaje literalny
    [ -e "$file" ] || continue

    found=1

    output="${file%.md}.docx"

    echo "Konwertuję: $file -> $output"

    pandoc "$file" -o "$output"

    if [ $? -ne 0 ]; then
        echo "Błąd podczas konwersji: $file"
    fi
done

if [ "$found" -eq 0 ]; then
    echo "Nie znaleziono plików .md w bieżącym katalogu."
fi
