#!/usr/bin/env bats

load _helpers

#--------------------------------------------------------------------
# ConfigMap

@test "configmap: no configmap created by default" {
    cd $(chart_dir)
    run helm template \
        --show-only templates/configmap.yaml .
    [ "$status" -eq 1 ]
}

@test "configmap: created with data" {
    cd $(chart_dir)
    local object=$(helm template \
        --show-only templates/configmap.yaml \
        --set 'configMap.create=true' \
        --set 'configMap.data.foo=bar' \
        . | tee /dev/stderr |
        yq -r '.' | tee /dev/stderr)

    local actual=$(echo "$object" | yq '.data["config.yaml"]' | tee /dev/stderr)
    [ "${actual}" = "foo: bar" ]
}

@test "configmap: a v2 config is refused" {
    cd $(chart_dir)
    for setting in integrations api matrix.access_token; do
        run helm template \
            --set 'configMap.create=true' \
            --set "configMap.data.${setting}=bar" \
            .
        [ "$status" -eq 1 ]
        [[ "$output" == *"configMap.data.${setting} is from Incident Bot v2"* ]]
    done
}

@test "configmap: a v3 config for Matrix is accepted" {
    cd $(chart_dir)
    run helm template \
        --set 'configMap.create=true' \
        --set 'configMap.data.matrix.homeserver=https://matrix.example.com' \
        .
    [ "$status" -eq 0 ]
}

@test "configmap: changing it restarts the pod" {
    cd $(chart_dir)
    checksum() {
        helm template \
            --show-only templates/deployment.yaml \
            --set 'configMap.create=true' \
            --set "configMap.data.digest_channel=$1" \
            --set 'podAnnotations.someVar=someValue' \
            . | yq -r '.spec.template.metadata.annotations["checksum/config"]'
    }
    [ "$(checksum one)" = "$(checksum one)" ]
    [ "$(checksum one)" != "$(checksum two)" ]
}
