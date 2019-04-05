#! /bin/bash -e


if [ -z "$1" ]; then
    echo "usage: $0 directory"
    exit 1
fi

echo "## Building directory($1)" >&2
if [ ! -d $1 ]; then
    echo "$1 is not a directory"
    exit 1
fi

export_file () {
    # - put section deeper
    # - replace github wiki md images to md images
    sed -e 's/^#/##/' -e 's/\[\[\(.*\)\]\]/\!\[\]\(\1\)/' $1 >> build.md
    echo "" >> build.md
}

export_dir () {
    for file in $(ls "$1" | grep -v _Sidebar.md); do
        if [ -f "$1/$file" ]; then
            export_file "$1/$file"
        fi
    done   
}

rm -f build.md
cat head.md >> build.md
PARENT=""
grep '^[#*]' _Sidebar.md | while read line; do
    TITLE=`echo $line | sed 's/.*\[\[\(.*\)|.*\]\].*/\1/'`
    FILE=`echo $line | sed 's/.*\[\[.*|\(.*\)\]\].*/\1/'`
    if [[ ${line:0:1} == "#" ]]; then
        echo "> Section $TITLE" >&2
        echo "# $TITLE" >> build.md
    elif [[ ${line:0:1} == "*" ]]; then
        echo "-> Subsection $TITLE" >&2
        echo "## $TITLE" >> build.md
    fi
    echo "CHECK FILE "$PARENT/$FILE >&2
    if [ -f $FILE.md ]; then
        export_file $FILE.md
    elif [ -d "$FILE" ]; then
        export_dir "$FILE"
    elif [ -d "$PARENT/$FILE" ]; then
        export_dir "$PARENT/$FILE"
    else
        echo "error: $FILE is not a file or a directory" >&2
        exit 1
    fi

    if [[ ${line:0:1} == "#" ]]; then
        PARENT=$FILE
    fi
    echo
done

pandoc --filter pandoc-citeproc --template ./templates/eisvogel.latex --listings -N --toc -o build.pdf build.md