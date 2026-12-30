#!/bin/sh

set -eu

if [ "$(id -u)" -ne 0 ]; then
    exec "$@"
fi

mount_uid=$(stat -c '%u' /workspace)
mount_gid=$(stat -c '%g' /workspace)

target_uid=${SAC_UID:-$mount_uid}
target_gid=${SAC_GID:-$mount_gid}

# A directory that is part of the image itself is owned by root. In that case,
# retain sac's image UID rather than turning the interactive user into root.
if [ -z "${SAC_UID+x}" ] && [ "$target_uid" -eq 0 ]; then
    target_uid=$(id -u sac)
fi
if [ -z "${SAC_GID+x}" ] && [ "$target_gid" -eq 0 ]; then
    target_gid=$(id -g sac)
fi

case "$target_uid" in
    ''|*[!0-9]*)
        echo "SAC_UID and SAC_GID must be numeric" >&2
        exit 1
        ;;
esac
case "$target_gid" in
    ''|*[!0-9]*)
        echo "SAC_UID and SAC_GID must be numeric" >&2
        exit 1
        ;;
esac

current_uid=$(id -u sac)
current_gid=$(id -g sac)

if [ "$target_gid" -ne "$current_gid" ]; then
    if getent group "$target_gid" >/dev/null; then
        usermod --gid "$target_gid" sac
    else
        groupmod --gid "$target_gid" sac
    fi
fi

if [ "$target_uid" -ne "$current_uid" ]; then
    usermod --uid "$target_uid" --non-unique sac
fi

export HOME=/home/sac
export USER=sac
export LOGNAME=sac

exec gosu sac "$@"
