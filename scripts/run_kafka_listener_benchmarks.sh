#!/bin/bash

# ===========================
# Kafka Listener Benchmark Script (3-node cluster)
# ===========================

KAFKA_BIN="/opt/kafka/bin"
TOPIC="perf-test-topic"
RESULTS_FILE="results_3nodes.csv"

# Listeners with 3-node bootstrap servers
declare -A BOOTSTRAPS
BOOTSTRAPS["PLAINTEXT"]="plaintext-kafka-server-1:9092,plaintext-kafka-server-2:9092,plaintext-kafka-server-3:9092"
BOOTSTRAPS["SSL"]="ssl-kafka-server-1:9095,ssl-kafka-server-2:9095,ssl-kafka-server-3:9095"
BOOTSTRAPS["SASL_SSL"]="sasl-ssl-kafka-server-1:9094,sasl-ssl-kafka-server-2:9094,sasl-ssl-kafka-server-3:9094"

# Security property files
SSL_PROPS="/opt/kafka/ssl_client.properties"
SASL_SSL_PROPS="/opt/kafka/sasl_ssl_client.properties"

# Workload matrix
MSG_SIZES=(100 1024 10240)
RECORD_COUNTS=(100000 500000 1000000)

# Initialize results CSV
echo "listener,records,sizeB,throughputMBs,recsPerSec,avg,p95,p99" > $RESULTS_FILE

log() {
    echo -e "\n[INFO] $1\n"
}

run_test() {
    local listener="$1"
    local bootstrap="$2"
    local records="$3"
    local size="$4"

    log "Running test: $listener | $records records | ${size}B"

    local config_arg=""

    case "$listener" in
        "PLAINTEXT")
            config_arg=""
            ;;
        "SSL")
            config_arg="--producer.config $SSL_PROPS"
            ;;
        "SASL_SSL")
            config_arg="--producer.config $SASL_SSL_PROPS"
            ;;
    esac

    # Run producer perf test
    OUTPUT=$(
        $KAFKA_BIN/kafka-producer-perf-test.sh \
            --topic "$TOPIC" \
            --num-records "$records" \
            --record-size "$size" \
            --throughput -1 \
            --producer-props bootstrap.servers="$bootstrap" \
            $config_arg 2>&1
    )

    echo "$OUTPUT"

    # Parse results ---------------------

    recsPerSec=$(echo "$OUTPUT" | grep -oP "[0-9.]+(?=\s+records\/sec)" | head -1)
    throughputMBs=$(echo "$OUTPUT" | grep -oP "\(\K[0-9.]+(?=\s+MB\/sec)" | head -1)
    avg=$(echo "$OUTPUT" | grep -oP "[0-9.]+(?=\s*ms avg latency)" | head -1)
    p95=$(echo "$OUTPUT" | grep -oP "[0-9.]+(?=\s*ms 95th)" | head -1)
    p99=$(echo "$OUTPUT" | grep -oP "[0-9.]+(?=\s*ms 99th)" | head -1)

    # Replace empty fields with zero to keep CSV clean
    recsPerSec=${recsPerSec:-0}
    throughputMBs=${throughputMBs:-0}
    avg=${avg:-0}
    p95=${p95:-0}
    p99=${p99:-0}

    echo "$listener,$records,$size,$throughputMBs,$recsPerSec,$avg,$p95,$p99" >> $RESULTS_FILE
}

# Run full matrix
for listener in "${!BOOTSTRAPS[@]}"; do
    for size in "${MSG_SIZES[@]}"; do
        for recs in "${RECORD_COUNTS[@]}"; do
            run_test "$listener" "${BOOTSTRAPS[$listener]}" "$recs" "$size"
        done
    done
done

log "All tests completed. Results saved to: $RESULTS_FILE"

