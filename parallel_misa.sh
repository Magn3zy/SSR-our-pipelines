#!/bin/bash

BASE_DIR="/home/user_name/your_directory"
INPUT_DIR="$BASE_DIR/database"
MISA_SRC="$BASE_DIR/misa_sourcecode_25082020"
RESULTS_DIR="$BASE_DIR/results"
LIST_DIR="$BASE_DIR/genomes_sorted"

mkdir -p "$RESULTS_DIR"

for list in "$LIST_DIR"/genomes*.txt; do
    echo "Processing batch: $(basename "$list")"

    while read -r fasta_path; do
    (
        base=$(basename "$fasta_path" .fasta)
        workdir="$RESULTS_DIR/$base"

        mkdir -p "$workdir"

        cp "$MISA_SRC/misa.pl" "$workdir/"
        cp "$MISA_SRC/misa.ini" "$workdir/"
        cp "$fasta_path" "$workdir/"

        fasta_local="$workdir/$base.fasta"

        cd "$workdir" || exit 1

        echo "Running MISA on $base"
        perl misa.pl "$base.fasta"

        # merge GFF
        gff_files=( *.gff )
        if [[ ${#gff_files[@]} -gt 0 ]]; then
            cat "${gff_files[@]}" > "${base}.merged.gff3"
            rm -f "${gff_files[@]}"
        else
            echo "Warning: no GFF files for $base"
        fi

        stats_src="$INPUT_DIR/${base}.fasta.statistics"
        if [[ -f "$stats_src" ]]; then
            mv "$stats_src" "$workdir/"
        else
            echo "Warning: statistics not found for $base"
        fi

        rm -f misa.pl misa.ini
        rm -f "$fasta_local"
        rm -f "$fasta_path"

        echo "Finished $base"

    ) &
    done < "$list"

    wait
done
echo "All genomes completed!"
