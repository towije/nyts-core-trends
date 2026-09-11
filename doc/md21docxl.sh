#!/bin/sh

# Łączy pliki .md wymienione w files.txt
# w jeden plik manuscript.docx.
# Kolejność jest zgodna z files.txt.
# Automatyczne identyfikatory nagłówków są wyłączone.

OUTPUT="manuscript.docx"
FILELIST="files.txt"

if ! command -v pandoc >/dev/null 2>&1; then
    echo "Błąd: pandoc nie jest zainstalowany albo nie ma go w PATH."
    exit 1
fi

if [ ! -f "$FILELIST" ]; then
    echo "Błąd: nie znaleziono pliku $FILELIST."
    exit 1
fi

# Wczytanie listy plików
set --

while IFS= read -r file || [ -n "$file" ]; do
    # Pomijaj puste wiersze i komentarze
    case "$file" in
        ""|\#*) continue ;;
    esac

    if [ ! -f "$file" ]; then
        echo "Błąd: nie znaleziono pliku: $file"
        exit 1
    fi

    set -- "$@" "$file"
done < "$FILELIST"

if [ "$#" -eq 0 ]; then
    echo "Błąd: $FILELIST nie zawiera żadnych plików."
    exit 1
fi

echo "Tworzę: $OUTPUT"

pandoc \
    -f markdown-auto_identifiers \
    "$@" \
    -o "$OUTPUT"

if [ $? -eq 0 ]; then
    echo "Gotowe: $OUTPUT"
else
    echo "Błąd podczas konwersji."
    exit 1
fi