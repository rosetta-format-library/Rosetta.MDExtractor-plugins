#!/bin/env bash
echo "Updating schema files as per jhove.conf"
echo "======================================="

echo "Extracting existing schema_files.zip ..."
echo "----------------------------------------"

#   rm -fr ./schema_files
mkdir -p ./schema_files
unzip -n -d schema_files schema_files.zip

echo "Downloading missing schema files ..."
echo "------------------------------------"

for param in $(grep "<param>schema=" jhove.conf | awk -F '=' '{print $2}' | awk -F '</' '{print $1}')
do
  url=$(echo $param | awk -F ';' '{print $1}')
  if [[ $url == http* ]]
  then
    file=$(echo $param | awk -F ';' '{print $2}')
    file="schema_files/${file//\/exlibris\/dps\/d4_1\/system.dir\/conf\/jhove\//}"
    if [ ! -f $file ]
    then
      mkdir -p $(dirname $file)
      echo "- Downloading $url to $file ..."
      sleep 1 # avoid hammering the server
      output=$(wget -nv -O "$file" "$url" 2>&1)
      if [ $? -ne 0 ]
      then
        echo "  ERROR downloading $url"
        echo "  $output"
        rm -f "$file"
        read -p "Press ENTER to continue..."
      fi
    else
      echo "- Skipping $url, file $file already exists."
    fi
  fi
done

echo "Building schema_files.zip ..."
echo "-----------------------------"

cd schema_files
zip -r ../schema_files.zip .
cd ..
rm -fr schema_files

echo "DONE."