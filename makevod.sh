#!/bin/bash

echo "Enter a video file to encode:"
read -e SOURCE
SOURCE=`eval "echo $SOURCE"`
if [ ! -f $VIDEO ]; then
   echo "File '$SOURCE' does not exist."
   exit 1
fi

STR=`ffprobe $SOURCE 2>&1`

if [ "$?" -ne 0 ]; then
  echo "Not a valid video file"
  exit 1
fi

STR=$(echo $STR | sed 's/.*\:\ Video\:\ //' | sed 's/\ fps\,.*//')
echo "Video: $STR fps"

echo "Choose a video bitrate: [1M]"
read -r BITRATE
if [ -z "${BITRATE// }" ]; then
  BITRATE="1M"
fi

echo "Choose a max video bitrate: [1M]"
read -r MAXRATE
if [ -z "${MAXRATE// }" ]; then
  MAXRATE="1M"
fi

echo "Choose a buffer size: [2M]"
read -r BUFSIZE
if [ -z "${BUFSIZE// }" ]; then
  BUFSIZE="2M"
fi

echo "Choose a title: [untitled]"
read -r TITLE
if [ -z "${TITLE// }" ]; then
  TITLE="untitled"
fi

echo "Enter the video file destination name: [output.mp4]"
read -e DEST
if [ -z "${DEST// }" ]; then
  DEST="output.mp4"
fi
DEST=`eval "echo $DEST"`
rm $DEST

# -hwaccel cuvid -c:v h264_cuvid 

ffmpeg -i $SOURCE -y -s 1280x720 -r 60 -c:v h264_nvenc -preset slow -profile:v high -level 4.1 -pixel_format yuv444p -b:v $BITRATE -maxrate $MAXRATE -bufsize $BUFSIZE -pass 1 -threads 4 -f mp4 /dev/null
ffmpeg -i $SOURCE -y -s 1280x720 -r 60 -c:v h264_nvenc -preset slow -profile:v high -level 4.1 -pixel_format yuv444p -b:v $BITRATE -maxrate $MAXRATE -bufsize $BUFSIZE -c:a aac -b:a 128k -pass 2 -metadata title="$TITLE" -movflags +faststart -threads 4 -f mp4 $DEST

echo "Would you like to view the video? [y/n]"
read -r VIEW
case $VIEW in
    [yY][eE][sS]|[yY]) 
    vlc $DEST
		echo
		;;
    *)
		echo 
		;;
esac
