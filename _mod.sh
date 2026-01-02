#!/bin/bash

# Root folder proyek Rust (src)
SRC_DIR="$(dirname "$0")"

# =========================
# Fungsi untuk generate mod.rs
# =========================
generate_mod_rs() {
    local folder="$1"
    
    # Jangan generate mod.rs di folder root script
    if [ "$folder" = "$SRC_DIR" ]; then
        # loop subfolder saja
        for d in "$folder"/*/; do
            [ -d "$d" ] || continue
            generate_mod_rs "$d"
        done
        return
    fi

    local mod_file="$folder/mod.rs"

    echo -e "// Auto generated modul\n" > "$mod_file"

    # Loop file .rs di folder (kecuali mod.rs dan file _internal)
    for f in "$folder"/*.rs; do
        filename=$(basename "$f")
        modul="${filename%.rs}"
        if [ "$modul" != "mod" ] && [[ "$modul" != _* ]]; then
            echo "pub mod $modul;" >> "$mod_file"
            echo -e "pub use $modul::*;\n" >> "$mod_file"
        fi
    done

    # Loop folder submodul (rekursif)
    for d in "$folder"/*/; do
        [ -d "$d" ] || continue
        submod=$(basename "$d")
        # Abaikan folder _internal atau folder root
        if [[ "$submod" != _* ]]; then
            echo "pub mod $submod;" >> "$mod_file"
            echo -e "pub use $submod::*;\n" >> "$mod_file"
            generate_mod_rs "$d"   # rekursif
        fi
    done
}

# =========================
# Fungsi untuk generate prelude.rs
# =========================
generate_prelude() {
    local prelude_file="$SRC_DIR/prelude.rs"
    echo -e "// Auto generated prelude\n" > "$prelude_file"

    # Loop folder modul di src
    for d in "$SRC_DIR"/*/; do
        [ -d "$d" ] || continue
        mod_name=$(basename "$d")
        echo  "pub use crate::$mod_name::*;" >> "$prelude_file"
    done
}


# =========================
# Fungsi untuk generate prelude.rs
# =========================
generate_lib() {
    local lib_file="$SRC_DIR/lib.rs"
    echo -e "// Auto generated library\n" > "$lib_file"

    # Loop folder modul di src
    for d in "$SRC_DIR"/*/; do
        [ -d "$d" ] || continue
        mod_name=$(basename "$d")
        echo -e "pub mod $mod_name;" >> "$lib_file"
    done

	 echo -e "\npub mod prelude;" >> "$lib_file"
	 echo "pub use prelude::*;" >> "$lib_file"

}

# =========================
# Jalankan generate
# =========================
generate_mod_rs "$SRC_DIR"
generate_prelude
generate_lib

echo "mod.rs dan prelude.rs berhasil digenerate!"
