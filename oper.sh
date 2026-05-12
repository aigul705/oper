while true; do
    clear
    
    echo "СЕТЕВЫЕ ПОДКЛЮЧЕНИЯ"
    
    # статистиa
    tcp_count=$(ss -tpn 2>/dev/null | tail -n +2 | wc -l)
    udp_count=$(ss -upn 2>/dev/null | tail -n +2 | wc -l)
    established_count=$(ss -tpn 2>/dev/null | grep ESTAB | wc -l)
    
    echo "TCP connections: $tcp_count"
    echo "UDP connections: $udp_count"
    echo "ESTABLISHED: $established_count"
    echo ""
    
    # Вывод таблицы 
    printf "%-7s %-22s %-25s %-12s %-8s %s\n" "Proto" "Local Address" "Remote Address" "State" "PID" "Process"
    echo ""
    
    # TCP подключения
    ss -tpn 2>/dev/null | tail -n +2 | while read -r line; do
        proto=$(echo "$line" | awk '{print $1}')
        local_addr=$(echo "$line" | awk '{print $5}')
        remote_addr=$(echo "$line" | awk '{print $6}')
        state=$(echo "$line" | awk '{print $2}')
        pid=$(echo "$line" | sed 's/.*pid=//' | sed 's/,.*//' | grep -o '[0-9]*' | head -1)
        proc=$(echo "$line" | sed 's/.*"//' | sed 's/".*//' | head -1)
        [ -z "$pid" ] && pid="-"
        [ -z "$proc" ] && proc="-"
        printf "%-7s %-22s %-25s %-12s %-8s %s\n" "$proto" "$local_addr" "$remote_addr" "$state" "$pid" "$proc"
    done
    
    # UDP подключения
    ss -upn 2>/dev/null | tail -n +2 | while read -r line; do
        proto=$(echo "$line" | awk '{print $1}')
        local_addr=$(echo "$line" | awk '{print $5}')
        remote_addr=$(echo "$line" | awk '{print $6}')
        pid=$(echo "$line" | sed 's/.*pid=//' | sed 's/,.*//' | grep -o '[0-9]*' | head -1)
        proc=$(echo "$line" | sed 's/.*"//' | sed 's/".*//' | head -1)
        [ -z "$pid" ] && pid="-"
        [ -z "$proc" ] && proc="-"
        printf "%-7s %-22s %-25s %-12s %-8s %s\n" "$proto" "$local_addr" "$remote_addr" "UNCONN" "$pid" "$proc"
    done
    
    echo ""
    echo "Топ процессов:"
    
    # Топ-5 процеcc
    ss -tpn 2>/dev/null | sed 's/.*"//' | sed 's/".*//' | grep -v '^$' | sort | uniq -c | sort -rn | head -5 | while read -r count proc; do
        echo "$proc — $count connections"
    done
    
    sleep 5
done

