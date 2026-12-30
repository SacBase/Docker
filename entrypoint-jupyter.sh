#!/bin/sh

set -eu

work_dir=${SAC_WORK_DIR:-/home/${NB_USER}/work}
mount_uid=$NB_UID
mount_gid=$NB_GID
if [ -d "$work_dir" ]; then
    mount_uid=$(stat -c '%u' "$work_dir")
    mount_gid=$(stat -c '%g' "$work_dir")
fi

if [ -z "${SAC_UID:-}" ] && [ -z "${SAC_GID:-}" ] \
    && [ "$NB_UID" = "$SAC_DEFAULT_NB_UID" ] \
    && [ "$NB_GID" = "$SAC_DEFAULT_NB_GID" ]; then
    if [ "$mount_uid" -ne 0 ]; then
        NB_UID=$mount_uid
    fi
    if [ "$mount_gid" -ne 0 ]; then
        NB_GID=$mount_gid
    fi
fi

NB_UID=${SAC_UID:-$NB_UID}
NB_GID=${SAC_GID:-$NB_GID}

case "$NB_UID" in
    ''|*[!0-9]*)
        echo "NB_UID, NB_GID, SAC_UID and SAC_GID must be numeric" >&2
        exit 1
        ;;
esac
case "$NB_GID" in
    ''|*[!0-9]*)
        echo "NB_UID, NB_GID, SAC_UID and SAC_GID must be numeric" >&2
        exit 1
        ;;
esac

export NB_UID NB_GID
exec "${JUPYTER_START:-/usr/local/bin/start.sh}" "$@"
