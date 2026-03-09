Brute-Force-Analyzer.sh README
==============================

Overview
--------
`Brute-Force-Analyzer.sh` analyzes SSH failed login attempts from a Linux auth log
and summarizes suspicious activity by username and source IP.

What it does
------------
1. Reads a log file (default: `/var/log/auth.log` if no argument is provided).
2. Finds lines containing `Failed password`.
3. Prints:
   - Failed login attempts by user
   - Invalid usernames attempted
   - Failed login attempts by IP
   - Alert lines for IPs that exceed the threshold

Threshold
---------
The alert threshold is currently hardcoded in the script:

`alert_thresh=5`

Any IP with `>= 5` failed attempts is flagged in the alert section.

to change this, use the flag -t [number]

Usage
-----
* you can try the script on the generated log file provided "auth_test.log"
```bash
./Brute-Force-Analyzer.sh [log_file]
```
\\
```bash
./Brute-Force-Analyzer.sh -t 10 [log_file]
```

Options
-------
- `-h`  
  Show a short help message and exit.

- `-t [number]`
  set a different alert threshold.

Input behavior
--------------
- No argument:
  - Prompts to use `/var/log/auth.log`.
  - Runs only if you answer `y` or `yes`.
- One argument:
  - Uses that path as the log file.
- More than one argument:
  - Exits with `Error: use only one file.`

Validation
----------
The script checks that the selected log file:
- Exists
- Is readable

Requirements
------------
- Bash
- `grep`
- `awk`
- `sort`
- `uniq`

Example Output
-------
```bash
# Analyze the default auth log (interactive prompt)
./Brute-Force-Analyzer.sh

# Analyze a specific log file
./Brute-Force-Analyzer.sh /var/log/auth.log

# Show help
./Brute-Force-Analyzer.sh -help

# Output on synthetic file
./Brute-Force-Analyzer.sh -t 10 auth_test.log 
Alert threshold set to 10
=== Failed Login Attempts by User ===
     13 root
      5 oracle
      5 admin
      4 ftp
      2 test
      2 postgres
      2 git
      2 backup
      1 mysql
      1 mongodb

=== Invalid Usernames Attempted ===
      5 oracle
      4 ftp
      2 postgres
      2 git
      2 backup
      1 mysql
      1 mongodb
      1 admin

=== Failed Login Attempts by IP ===
     11 45.83.64.12
     10 185.220.101.5
      9 203.0.113.77
      7 198.51.100.22

☠☠☠ These IPs Exceeded the threshold for Failed Passwords ☠☠☠
ALERT: 45.83.64.12 exceeded threshold with 11 attempts
ALERT: 185.220.101.5 exceeded threshold with 10 attempts
```