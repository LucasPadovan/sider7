#!/bin/bash

# check_hook_conflicts.sh
# Scans Lua modules for memory hooks and identifies potential overlaps.

MODULE_DIR="/Users/lucaspadovan/workspace/sider7/modules/career-companion"
echo "Scanning modules for hook conflicts in: $MODULE_DIR"
echo "--------------------------------------------------------"

# Temporary file to store hook info: "Pattern|Offset|FileName"
TMP_FILE=$(mktemp)

for f in "$MODULE_DIR"/*.lua; do
    filename=$(basename "$f")
    
    # Extract lines containing AOB patterns or original bytes
    while read -r line; do
        # Extract the pattern value inside quotes
        pattern=$(echo "$line" | sed -n "s/.*['\"]\(.*\)['\"].*/\1/p")
        
        # Skip if pattern is too short or just a type like "u64"
        if [ ${#pattern} -lt 10 ]; then continue; fi
        
        # Get the variable name (e.g., PLAYER_AOB_1)
        var_name=$(echo "$line" | awk -F'=' '{print $1}' | xargs)
        
        # Look for the corresponding offset
        offset="0x00"
        if [[ "$var_name" == *"PLAYER_AOB_1"* ]]; then
            offset_line=$(grep "INJECT_OFFSET_1" "$f" | head -n 1)
            [ -n "$offset_line" ] && offset=$(echo "$offset_line" | sed -n "s/.*= \(0x[0-9A-Fa-f]*\|[0-9]*\).*/\1/p")
        elif [[ "$var_name" == *"PLAYER_AOB_2"* ]]; then
            offset_line=$(grep "INJECT_OFFSET_2" "$f" | head -n 1)
            [ -n "$offset_line" ] && offset=$(echo "$offset_line" | sed -n "s/.*= \(0x[0-9A-Fa-f]*\|[0-9]*\).*/\1/p")
        elif [[ "$var_name" == "orig_bytes" ]]; then
            # Check for offset in the code
            search_line=$(grep "memory.search_process" "$f" | grep "$var_name")
            if [[ "$search_line" == *"+"* ]]; then
                offset=$(echo "$search_line" | sed -n "s/.*+ \(0x[0-9A-Fa-f]*\|[0-9]*\).*/\1/p")
            fi
        fi
        
        # Final cleanup of offset
        [ -z "$offset" ] && offset="0x00"
        
        # Store as hex to avoid escaping issues in signature
        pattern_hex=$(echo -n "$pattern" | od -An -tx1 | tr -d ' \n')
        
        echo "$pattern_hex|$offset|$filename|$var_name" >> "$TMP_FILE"
    done < <(grep -E "PLAYER_AOB|orig_bytes" "$f")
done

# Analyze Results
echo "Analysis Results:"
echo "-----------------"

# Extract unique signatures
awk -F'|' '{print $1 "|" $2}' "$TMP_FILE" | sort | uniq | while read sig; do
    pattern_hex=$(echo "$sig" | cut -d'|' -f1)
    offset_val=$(echo "$sig" | cut -d'|' -f2)
    
    # Count how many files use this sig
    files=$(grep "^$pattern_hex|$offset_val|" "$TMP_FILE" | awk -F'|' '{print $3}' | sort -u)
    count=$(echo "$files" | wc -l | xargs)
    
    # Display the hex pattern nicely (limited)
    nice_pattern=$(echo "$pattern_hex" | sed 's/\(..\)/\1 /g' | cut -c1-30)... 
    
    if [ "$count" -gt 1 ]; then
        echo "[!] CONFLICT: Pattern [$nice_pattern] @ $offset_val is used by $count modules:"
        echo "$files" | while read f; do echo "    - $f"; done
    else
        echo "[ ] OK: Pattern [$nice_pattern] @ $offset_val is used by 1 module ($files)"
    fi
done

rm "$TMP_FILE"
echo "--------------------------------------------------------"
echo "Scan complete."
