#!/bin/bash
set -e

ROOT_FOLDER="${ROOT_FOLDER:-/home/krkn}"
KRAKEN_FOLDER="${KRAKEN_FOLDER:-$ROOT_FOLDER/kraken}"

source "$ROOT_FOLDER/main_env.sh"
source "$ROOT_FOLDER/env.sh"
source "$ROOT_FOLDER/common_run.sh"

cd "$KRAKEN_FOLDER"
checks
# Render the resolved path as a YAML string, including paths with spaces.
SCENARIO_PATH="$(resolve_scenario_path "$SCENARIO_FILE" "$KRAKEN_FOLDER")"
SCENARIO_FILE="$(printf '%s' "$SCENARIO_PATH" | jq -Rs .)" \
  envsubst < "config/$CONFIG_FILE_TEMPLATE" > config/gpu_config.yaml

args=(--config=config/gpu_config.yaml)
if [[ "$KRKN_DEBUG" == "True" ]]; then
  args+=(--debug True)
fi
exec "${PYTHON_CMD:-python3.11}" run_kraken.py "${args[@]}"
