#!/usr/bin/env bash

# Query once; fail early if fail2ban isn't running
if ! output=$(sudo fail2ban-client status 2>&1); then
  echo "Error: could not query Fail2ban. Is it running?" >&2
  echo "$output" >&2
  exit 1
fi

# Pull the comma-separated jail list out of the status output
jails=$(sed -n 's/.*Jail list:[[:space:]]*//p' <<<"$output" | tr -d ',')

if [[ -z $jails ]]; then
  echo "No jails are enabled."
  exit 0
fi

# Unquoted on purpose: split on whitespace (jail names contain none)
for jail in $jails; do
  echo "-------------------------------------------------------------------------"
  if sudo fail2ban-client status "$jail"; then
    echo "Success"
  else
    echo "Error: could not get status for jail: $jail."
  fi
done

echo "-------------------------------------------------------------------------"
echo "Finished checking Fail2ban jail statuses."