{ stdenv, fetchurl, python3, glibc, dos2unix }:

let
  icd8 = ./src/SGDklass_ICD8.txt;
  #icd8 = fetchurl {
  #  name = "SGDklass_ICD8.txt";
  #  url  = "https://filer.sundhedsdata.dk/sks/data/skscomplete/SGDklass_ICD8.txt";
  #  hash = "sha256-N08iviTC565J/vrK+Zimi59zrRAW6mEI0lj4Lf33G4k=";
  #};

  til = ./src/SKTtotal.txt;
  #til = fetchurl {
  #  name = "SKTtotal.txt";
  #  url  = "https://filer.sundhedsdata.dk/sks/data/skscomplete/SKTtotal.txt";
  #  hash = "sha256-gZzVxb0y8N6AcyvPzIsg/ek9bcojZwiLOJrW4rnlc10=";
  #};
in stdenv.mkDerivation rec {
  name    = "ibp-sks-codes";
  version = "1.1.1";
  phases  = "installPhase";

  #src = fetchurl {
  #  name = "SKScomplete.txt";
  #  url  = "https://filer.sundhedsdata.dk/sks/data/skscomplete/SKScomplete.txt";
  #  hash = "sha256-ipe8Y/1uzLc4J73JxKh0lqY6va6ypZLYvRyoCH1MI1I=";
  #};

  src = ./src/SKScomplete.txt;

  buildInputs = [ python3 glibc dos2unix ];

  installPhase = ''
    mkdir -p $out

    cp $src ./sks.txt
    dos2unix ./sks.txt
    iconv -f iso-8859-1 -t utf-8 ./sks.txt > ./sks.utf8.txt
    python ${./src/sks-to-csv.py} sks.utf8.txt > ./codes.csv

    cp ${icd8} ./icd8.txt
    dos2unix ./icd8.txt
    iconv -f iso-8859-1 -t utf-8 ./icd8.txt > ./icd8.utf8.txt
    python ${./src/sks-to-csv.py} icd8.utf8.txt \
      | tail -n+2 \
      | awk 'BEGIN{FS=OFS=","} {$1 = "icd8"; print}' \
      >> ./codes.csv

    cp ${til} ./til.txt
    dos2unix ./til.txt
    iconv -f iso-8859-1 -t utf-8 ./til.txt > ./til.utf8.txt
    python ${./src/sks-to-csv.py} til.utf8.txt \
      | tail -n+2 \
      >> ./codes.csv

    mv ./codes.csv $out/codes.csv
  '';
}
