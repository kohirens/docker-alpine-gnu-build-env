#!/bin/sh

set -e

# For details see:
# https://stackoverflow.com/questions/192249/how-do-i-parse-command-line-arguments-in-bash
getopt --test > /dev/null && true
if [ $? -ne 4 ]; then
    echo 'sorry, getopts --test` failed in this environment'
    exit 1
fi

LONG_OPTS=check-sig:,skip-verify,jobs:,tar-type:,sig-type,url-base:
OPTIONS=c:,s,j:,t:,u:

PARSED=$(getopt --options=${OPTIONS} --longoptions=${LONG_OPTS} --name "$0" -- "${@}") || exit 1
eval set -- "${PARSED}"

check_sig="gnu"
sig_type="sig"
skip_sig_verify="0"
tar_type="gz"
threads=""
url_base="https://ftp.gnu.org/gnu"

while true; do
    case "${1}" in
        -c|--check-sig)
            check_sig="${2}"
            shift 2
            ;;
        -j|--jobs)
            threads="${2}"
            shift 2
            ;;
        -s|--skip-verify)
            skip_sig_verify="1"
            shift
            ;;
        --sig-type)
            sig_type="${2}"
            shift 2
            ;;
        -t|--tar-type)
            tar_type="${2}"
            shift 2
            ;;
        -u|--url-base)
            url_base="${2}"
            shift 2
            ;;
        --) shift; break;;
        *) echo "unknown option '${1}'"; exit 1;;
    esac
done

if [ "$#" -lt 1 ]; then
    echo "the app name is a required first argument"
    exit 1
fi

if [ "$#" -lt 2 ]; then
    echo "missing required second argument <app semantic version>, ex: 1.0.0 or 1.0"
    exit 1
fi

app_name="${1}"
soft_ver="${2}"

# download the source code
wget ${url_base}/${app_name}/${app_name}-${soft_ver}.tar.${tar_type}

# download signature
wget ${url_base}/${app_name}/${app_name}-${soft_ver}.tar.${tar_type}.${sig_type}

# check file against signature

# check file against signature
if [ "${check_sig}" = "gnu" ]; then
    gpgv --keyring ./gnu-keyring.gpg ${app_name}-${soft_ver}.tar.${tar_type}.${sig_type} ${app_name}-${soft_ver}.tar.${tar_type}
elif [ "${check_sig}" = "gnupg" ]; then
    gpg --verify ${app_name}-${soft_ver}.tar.${tar_type}.${sig_type} ${app_name}-${soft_ver}.tar.${tar_type}
elif [ "${skip_sig_verify}" != "1" ]; then
    gpgv --keyring ./gnu-keyring.gpg ${app_name}-${soft_ver}.tar.${tar_type}.${sig_type} ${app_name}-${soft_ver}.tar.${tar_type}
    gpg --verify ${app_name}-${soft_ver}.tar.${tar_type}.${sig_type} ${app_name}-${soft_ver}.tar.${tar_type}
fi

# extract the source
tar -xaf ${app_name}-${soft_ver}.tar.${tar_type}

build_dir="/tmp/build/${app_name}-${soft_ver}"

# make a place to build
mkdir -p "${build_dir}"

cd "${build_dir}"

# configure the build
/tmp/src/${app_name}-${soft_ver}/configure || (cat config.log && exit 1)

# build the code
if [ -n "${threads}" ]; then
    make -j"${threads}" || cat "${build_dir}"/config.log
else
    make --jobs
fi

make install > /tmp/make-${app_name}-"${soft_ver}".log
