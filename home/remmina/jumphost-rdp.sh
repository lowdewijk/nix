host=prod-jumphost
socket_dir=$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/jumphost-rdp.XXXXXXXX")
socket=$socket_dir/ssh

trap '
  if [[ -e $socket ]]; then
    ssh -S "$socket" -O exit "$host" >/dev/null 2>&1 || true
    rm -f -- "$socket"
  fi
  rmdir -- "$socket_dir"
' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

ssh -fNT -M -S "$socket" -o ControlPersist=no \
  -o ExitOnForwardFailure=yes -o GatewayPorts=no \
  -L 33890:127.0.0.1:3389 "$host"

echo 'The SSH tunnel is open. Press Ctrl+C here when you are done with Remmina.'
remmina -c rdp://oddity@localhost:33890

# Remmina can hand the connection to an existing process and return immediately.
while ssh -S "$socket" -O check "$host" >/dev/null 2>&1; do
  sleep 2
done
echo 'The SSH tunnel closed.' >&2
exit 1
