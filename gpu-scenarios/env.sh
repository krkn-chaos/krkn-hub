#!/bin/bash

export GPU_IMAGE=${GPU_IMAGE:=quay.io/krkn-chaos/krkn-hub-multiarch:workload-krkn-gpu}
export SCENARIO_TYPE=${SCENARIO_TYPE:=gpu_scenarios}
export SCENARIO_FILE=${SCENARIO_FILE:=scenarios/kube/gpu-scenarios.yml}
