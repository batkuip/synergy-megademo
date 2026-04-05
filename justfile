set shell := ["bash", "-eu", "-o", "pipefail", "-c"]
demos := "credits mainmenu pajaro rain crapman hartbeat himom logs polygon"

default:
    just build credits

deps:
    ./scripts/install_rmac.sh

clean:
    rm -rf build
    find . -type f -name '*.converted.S' -delete

convert source:
    #!/usr/bin/env bash
    set -euo pipefail
    source='{{source}}'
    normalized_source="$(printf '%s' "$source" | tr '[:upper:]' '[:lower:]')"
    normalized_source="${normalized_source%.ssd}"
    if [[ "$normalized_source" == "all" ]]; then
        for demo in {{demos}}; do
            just convert "$demo"
        done
        exit 0
    fi
    if [[ ! -f "$source" ]]; then
        eval "$("./scripts/resolve_demo.sh" "$source")"
        source="$ORIGINAL_SOURCE_PATH"
    fi
    python3 ./tools/convert_turboasm.py "$source"

convert-all:
    just convert all

build demo system='1':
    #!/usr/bin/env bash
    set -euo pipefail
    demo='{{demo}}'
    normalized_demo="$(printf '%s' "$demo" | tr '[:upper:]' '[:lower:]')"
    normalized_demo="${normalized_demo%.ssd}"
    if [[ "$normalized_demo" == "all" ]]; then
        for demo_name in {{demos}}; do
            just build "$demo_name" "{{system}}"
        done
        exit 0
    fi
    ./scripts/build_named_demo.sh "$demo" "{{system}}"

build-all system='1':
    just build all "{{system}}"

run demo:
    ./scripts/run_named_demo.sh "{{demo}}"

smoke demo:
    ./scripts/run_named_demo.sh "{{demo}}" --benchmark --run-vbls 600 --sound off --disable-video on
