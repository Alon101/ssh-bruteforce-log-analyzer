#!/bin/bash
#   1. read a log file
alert_thresh=5 # this variable decides what IP to flag for exceeding the threshold.

while getopts "ht:" flag; do
  case $flag in
  h)
            printf "Brute Force Analyzer\n"
            printf "This Tool is designed to help find and alert against Brute Forced attacks against your system. \n"
            printf "Run It on log files to find instances where there were a lot of failed log-in attempts.\n"
            printf "-t [number] set the desired value for the alert threshold.\n"
            exit 0
            ;;
  t) 
            if [[ $OPTARG =~ ^[0-9]+$ ]]; then
            alert_thresh="$OPTARG"
            printf "Alert threshold set to $OPTARG"
            else
                printf "Error: Value has to be a positive number."
                exit 1
            fi
            ;;
    esac
done
shift $((OPTIND - 1))


case "$#" in
    0)
        Log_file="/var/log/auth.log"
        read -r -p "Apply default log file ($Log_file)? [y/N]: " answer
        answer=${answer,,}

        case "$answer" in
            y|yes)
            #check if file exists, run the script and return an answer.
                    if [[ ! -f "$Log_file" ]]; then
                        echo "Error: file does not exist."
                        exit 1
                    fi

                    if [[ ! -r "$Log_file" ]]; then
                        echo "Error: file is not readable."
                        exit 1
                    fi
                ;;
            *)
                echo "Exiting."
                exit 1
                ;;
        esac
    ;;
    1)
        Log_file="$1"
        #checking if this is a redable\log file.
        if [[ ! -f "$Log_file" ]]; then
            echo "Error: file does not exist."
            exit 1
        fi

        if [[ ! -r "$Log_file" ]]; then
            echo "Error: file is not redable."
            exit 1
        fi
    ;;
    *) 
        echo "Error: use only one file."
        exit 1
    ;;
esac

#   2. extract failed ssh login attempts
#   4. count attempts per Username

printf "\n=== Failed Login Attempts by User ===\n"
grep 'Failed password' "$Log_file" | awk '
{
    if ($9 == "invalid" && $10 == "user") {
    user = $11

    }
    else {
    user = $9
    }
    print user
}' | sort | uniq -c | sort -nr

printf "\n=== Invalid Usernames Attempted ===\n"
grep 'Failed password' "$Log_file" | awk '
{
    if ($9 == "invalid" && $10 == "user") {
    user = $11
    print user
    }
}' | sort | uniq -c | sort -nr

#   3. count attempts per IP

printf "\n=== Failed Login Attempts by IP ===\n"
grep 'Failed password' "$Log_file" | awk '
{
    if ($9 == "invalid" && $10 == "user") {
    ip = $13
    }
    else {
    ip = $11
    }
    print ip 
}
' | sort | uniq -c | sort -nr 


printf "\n☠☠☠ These IPs Exceeded the threshold for Failed Passwords ☠☠☠\n"
grep 'Failed password' "$Log_file" | awk '
{
    if ($9 == "invalid" && $10 == "user") {
    ip = $13
    }
    else {
    ip = $11
    }
    print ip 
}
' | sort | uniq -c | sort -nr | awk -v Thresh="$alert_thresh" '
{
    if ( $1 >= Thresh ) {
        printf "ALERT: " $2 " exceeded threshold with " $1 " attempts\n"
        Alerted=1
    }
}
END {
    if (Alerted == 0){
        print "No IPs exceeded the selected threshold"
    }
}'

