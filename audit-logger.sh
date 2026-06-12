#!/bin/bash
# Audit Logger - Komut Kayit Sistemi
LOG_FILE="/var/log/audit-logger/komut_kayit.log"

log_command() {
    local CMD=$(history 1 | sed 's/^[ ]*[0-9]*[ ]*//')
    [ -z "$CMD" ] && return
    local USER=$(whoami)
    local IP=$(who am i | awk '{print $5}' | tr -d '()')
    [ -z "$IP" ] && IP="local"
    local DATE=$(date "+%Y-%m-%d %H:%M:%S")
    echo "$DATE | Kullanici: $USER | IP: $IP | Komut: $CMD" >> "$LOG_FILE"
}

export -f log_command
export PROMPT_COMMAND='log_command'
