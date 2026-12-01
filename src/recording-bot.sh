# *********************************
# Requirements:
#         - youtube-dl
#         - ffmpeg + mp3 (libmp3lame) + h.265 codec
#         - streamlink
# *********************************

# Stream address to record.
STREAM_ADDRESS="https://www.twitch.tv/-----CHANNEL NAME HERE------"

# Twitch authentication token - Use value 'auth-token' in Twitch cookie.
TWITCH_TOKEN="----PLACE YOUR OAUTH TOKEN HERE-----"

# Directory to store raw and compressed stream videos
ROOT_DIR="----STORE RECORDED VIDEOS HERE-----"

while true
do
    address_split=($(echo $STREAM_ADDRESS | tr "/" "\n"))
    STREAM_NAME="${address_split[${#address_split[@]} - 1]}"

    CURRENT_DATE=`date +"%Y-%m-%d_%H-%M-%S"`
    FILE_NAME="${ROOT_DIR}/stream_${CURRENT_DATE}.mp4"

    # stream recording
    streamlink "--twitch-api-header=Authorization=OAuth ${TWITCH_TOKEN}" \
      $STREAM_ADDRESS '720p60,best' -o $FILE_NAME --ffmpeg-video-transcode "h265"

    # reduce file size - compress with H.265 codec and reduce Constant Rate Factor (higher->worse)
    if [ -f $FILE_NAME ]; then
      FINAL_FILE_NAME="${ROOT_DIR}/${STREAM_NAME}-${CURRENT_DATE}.mp4"

      echo "Compressing stream file '${FILE_NAME}'"
      echo "to '${FINAL_FILE_NAME}'"

      # execute compression
      ffmpeg -i ${FILE_NAME} -vcodec libx265 -crf 36 -acodec libmp3lame -b:a 64K ${FINAL_FILE_NAME}
      COMPRESSION_RESULT=$?

      if [ ${COMPRESSION_RESULT} -eq 0 ]; then
        # remove uncompressed video file
        echo "Removing raw stream file ${FILE_NAME}"
        rm -f "$FILE_NAME"
      fi
    fi

    # wait 60 seconds before next attempt
    sleep 60
done


