#!/bin/bash
# *********************************
# Script for batch video files compression.
#
# Converts all video files into h265 video format with 64K MP3 audio. Almost no noticeable quality loss,
# but significant file size reduction. Approx. 5GB FullHD -> 150 MB
#
# Script input arguments:
#         - list of files for conversion
#
# Usage examples:
# Assume I have stored script in file named 'conversion_script' with execution permissions.
#         - ./conversion_script stream_2023-01-13_00-00-41.mp4 stream_2023-01-14_0*
#         - ./conversion_script /all/my/favourite/uncompressed/videos/*
#
# Requirements:
#         - Linux + Bash :)
#         - ffmpeg + mp3 (libmp3lame) + h.265 codec
# *********************************

files=$@
for file_name in ${files}
do
    output_file_name=$(echo "$file_name" | cut -f 1 -d '.')
    output_file_name="${output_file_name}-compressed.mp4"

    echo "Compressing stream file '${file_name} to '${output_file_name}'"
    ffmpeg -i ${file_name} -vcodec libx265 -crf 36 -acodec libmp3lame -b:a 64K ${output_file_name}
done






