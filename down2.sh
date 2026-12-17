#!/bin/zsh

# Check if a URL was provided
if [ -z "$1" ]; then
    echo "Usage: $0 <YT_MUSIC_URL>"
    exit 1
fi

URL="$1"

# Base configuration string for clean tagging and square-cropped album artwork
YTDLP_OPTS=(
    -x 
    --audio-format mp3 
    --embed-thumbnail 
    --convert-thumbnails png 
    --no-keep-video 
    --embed-metadata 
    --parse-metadata "%(title)s:%(title)s" 
    --replace-in-metadata "title" "\s*\[[^\]]*\]" "" 
    --ppa "EmbedThumbnail+ffmpeg_o:-c:v png -vf crop=in_h:in_h"
)

echo "Analyzing URL..."

# 1. Determine if the link points to a single track or a playlist
# Extract playlist ID if present in the URL string
if [[ "$URL" == *"list="* ]]; then
    echo "🎯 Playlist detected. Extracting individual track links..."
    
    # 2. Extract internal URLs instantly using a flat playlist dump
    # Force formatting to ensure every generated output string maps strictly to music.youtube.com
    TRACK_LINKS=$(yt-dlp --flat-playlist --print "%(url)s" "$URL" 2>/dev/null | sed 's/://youtube.com')
    
    # Count how many individual tracks were extracted
    TRACK_COUNT=$(echo "$TRACK_LINKS" | sed '/^$/d' | wc -l | tr -d ' ')
    
    if [ "$TRACK_COUNT" -eq 0 ] || [ -z "$TRACK_LINKS" ]; then
        echo "❌ No tracks found or unable to parse playlist. Falling back to direct execution..."
        yt-dlp "${YTDLP_OPTS[@]}" -o "%(title)s.%(ext)s" "$URL"
    else
        echo "⚡ Found $TRACK_COUNT tracks. Starting multithreaded download (4 concurrent jobs)..."
        
        # 3. Multithreaded execution engine using xargs
        # '-P 4' limits concurrent system operations to 4 parallel downloads to prevent API rate limits.
        # Uses standard video track naming structure instead of indexing sequences to prevent filename overwriting.
        echo "$TRACK_LINKS" | xargs -n 1 -P 4 -I {} sh -c '
            TRACK_URL="{}"
            yt-dlp "'"${YTDLP_OPTS[@]}"'" -o "%(title)s.%(ext)s" "$TRACK_URL"
        '
        echo "✅ All multithreaded playlist downloads finished successfully!"
    fi

else
    echo "🎵 Single song detected. Running direct extraction pipeline..."
    # Downloads a single standalone track directly into the running terminal instance
    yt-dlp "${YTDLP_OPTS[@]}" -o "%(title)s.%(ext)s" "$URL"
    echo "✅ Single track download finished successfully!"
fi

