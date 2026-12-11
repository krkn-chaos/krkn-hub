SCENARIOS=( application-outages container-scenarios network-chaos node-cpu-hog node-io-hog \
node-memory-hog node-scenarios node-scenarios-bm pod-network-chaos pod-scenarios power-outages pvc-scenario \
service-disruption-scenarios service-hijacking syn-flood time-scenarios zone-outages node-network-filter pod-network-filter kubevirt-outage vmi-outage node-interface-down http-load workload-rollback vmi-network-filter vmi-network \
 dummy-scenario storage-throttle node-network-chaos vmi-pvc-fill workload-trigger gpu-scenarios)
for i in "${SCENARIOS[@]}"; do
    # Utility workloads (e.g. workload-trigger) have no scenario-specific
    # inputs: their fields come from the global input schema inherited from
    # the Krkn base image. Fall back to an empty list so the generated
    # Dockerfile still carries a valid, parseable krknctl.input_fields label.
    if test -f "$i/krknctl-input.json"; then
    export KRKNCTL_INPUT=$(cat $i/krknctl-input.json|tr -d "\n")
    else
        export KRKNCTL_INPUT="[]"
    fi
    # Restricted substitution: only $KRKNCTL_INPUT is expanded here. ${ROOT_FOLDER}
    # must survive into the generated Dockerfile so Docker's own ENV replacement
    # in COPY destinations applies at build time.
    envsubst '$KRKNCTL_INPUT' < $i/Dockerfile.template > $i/Dockerfile
done;
