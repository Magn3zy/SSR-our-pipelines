##### .txt based on genome size  #####
ls -l /your_path/*.fasta | sort -k5,5n | awk '{print $9}' > /your_path/genomes_sorted.txt

##### .txt for parallel misa run #####
split -l 40 /your_path/genomes_sorted.txt /your_path/genomes_sorted/genomes && \
i=1; for f in /your_path/genomes_sorted/genomes*; do mv "$f" "/your_path/genomes_sorted/genomes${i}.txt"; ((i++)); done
