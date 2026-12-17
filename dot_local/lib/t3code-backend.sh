# Shared by t3-pair-client and t3code-pairing-check. Never evaluate the
# service environment as shell code or echo it into a diagnostic.
t3_binary() {
    local runtime=${T3CODE_HOME:-$HOME/.t3}/runtime version binary
    version=$(jq -er '.activeVersion | strings' "$runtime/service-state.json" 2>/dev/null) || return 1
    [[ $version =~ ^[[:alnum:]][[:alnum:].+_-]*$ ]] || return 1
    binary=$runtime/versions/$version/t3
    [[ -x $binary ]] || return 1
    printf '%s\n' "$binary"
}

t3_origin() {
    local environment item host='' port=3773 public=''
    local -a settings
    environment=$(systemctl --user show -p Environment --value t3code.service 2>/dev/null) || return 1
    read -ra settings <<< "$environment"
    for item in "${settings[@]}"; do
        case $item in
            T3CODE_PUBLIC_URL=*) public=${item#*=} ;;
            T3CODE_HOST=*) host=${item#*=} ;;
            T3CODE_PORT=*) port=${item#*=} ;;
        esac
    done
    if [[ -z $public ]]; then
        [[ -n $host ]] || return 1
        public=http://$host:${port:-3773}
    fi
    [[ $public =~ ^https?://[[:alnum:]._-]+(:[0-9]+)?/?$ ]] || return 1
    printf '%s\n' "${public%/}"
}
