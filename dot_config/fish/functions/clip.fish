function clip --description 'Cut a video without re-encoding: clip FILE START END'
    if test (count $argv) -ne 3
        echo 'usage: clip FILE START END  (e.g. clip eigong.mp4 2:10 5:30)' >&2
        return 2
    end

    set -l input $argv[1]
    set -l start $argv[2]
    set -l stop $argv[3]
    set -l suffix (string replace -a : . -- "$start-$stop")
    set -l output (string replace -r -- '(\.[^./]+)?$' "-$suffix\$1" $input)

    if test -e $output
        echo "clip: $output already exists" >&2
        return 1
    end

    ffmpeg -hide_banner -loglevel error -ss $start -to $stop -i $input -c copy -avoid_negative_ts make_zero $output
    and echo $output
end
