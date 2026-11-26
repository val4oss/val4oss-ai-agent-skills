#!/bin/sh
# Release the val4oss-ai-agent-skills repo
# Copyright (C) 2026  val4oss <val4oss@pm.me>
# 
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
# 
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANYWARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
# 
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

# ================
# Global variables
# ----------------

# Return codes
SUCCESS=0
FAILURE=1

# Path variables
ROOT_D="$(cd "$(dirname "$0")" && pwd)"

SKILLS_HANDLED="
rust-guide
"
TMPDIR=""
DEBUG=0

# Internal needed variables
TOOLS_NEEDED="sed grep"

# ========
# Includes
# --------

. "${ROOT_D}/printer.sh"

# ==================
# Internal functions
# ------------------

###
# check if needed tools are available on the system
# GLOBALS:
#   TOOLS_NEEDED
# OUTPUTS:  
#   fd 3: Error message
# RETURNS:
#   SUCCESS, FAILURE if a tool is missing
###
_check_tools_needed() {
    _ctn_rc="$SUCCESS"
    for dep in $TOOLS_NEEDED; do
        if ! command -v "$dep" > /dev/null 2>&1; then
            if [ ${missing_deps+x} ]; then
                missing_deps="$missing_deps $dep"
            else
                missing_deps="$dep"
            fi
        fi
    done
    if [ ${missing_deps+x} ]; then
        print_error "Some tools are missing on your system: $missing_deps"
        _ctn_rc="$FAILURE"
    fi
    return "$_ctn_rc"
}

###
# Check if the skilld exists from the handled list
# GLOBALS:
#   SKILLS_HANDLED
# ARGUMENTS:
#   1 - skill name
# OUTPUTS:
#   fd 3: Log messages
# RETURNS:
#   SUCCESS, FAILURE if doesn't exists
###
_is_exists_skill() {
    _ies_rc="${FAILURE}"
    for _skill in ${SKILLS_HANDLED}; do
        if [ "$1" = "${_skill}" ]; then
            SKILLS_HANDLED="$1"
            _ies_rc="${SUCCESS}"
            break
        fi
    done
    [ "${_ies_rc}" = "${FAILURE}" ] &&\
        print_error "No sill '$1' found"
    return "${_ies_rc}"
}

###
# Callback to clear created tmp dir
###
# shellcheck disable=SC2317
_clean() {
    if [ -n "${TMPDIR}" ] || [ -e "${TMPDIR}" ]; then
        print_debug "Cleaning ${TMPDIR}"
        rm -rf "${TMPDIR}"
    fi
}

###
# Release the skill "rust-guide"
# OUTPUTS:
#   fd 3: Log messages
# RETURNS:
#   SUCCESS, FAILURE
###
_release_rust_guide() {
    _rrg_rc="${FAILURE}"
    _rrg_tmp="${TMPDIR}/rust-guide"
    _rrg_src="${ROOT_D}/rust-guide"
    _rrg_url="https://github.com/leonardomso/rust-skills.git"
    while true; do
        mkdir -p "${_rrg_tmp}" || {
            print_error "Failed to create ${_rrg_tmp}"
            break
        }
        [ ! -e "${_rrg_src}" ] && {
            mkdir "${_rrg_src}" || {
                print_error "Failed to initiate ${_rrg_src}"
            }
            break
        }
        git clone -q --depth 1 "${_rrg_url}" "${_rrg_tmp}" || {
            print_error "Failed to clone ${_rrg_url}"
            break
        }
        cp -r "${_rrg_tmp}/SKILL.md" "${_rrg_tmp}/LICENSE" "${_rrg_tmp}/rules" \
            "${_rrg_src}/" || {
                print_error "Failed to copy rust-guide sources"
                break
            }
        _rrg_rc="${SUCCESS}"
        break
    done
    return "${_rrg_rc}"
}

# ================
# Action functions
# ----------------

###
# Print usage information
# GLOBALS:
#   PRJ_ID
# OUTPUTS:
#   The usage
###
usage() {
    _str="Usage: ${PRJ_ID} [-q|-v|-h] [options]
  -q, --quiet   Suppress all output except errors
  -v, --verbose Enable verbose output
  -vv           Enable verbose and debug logs for internal commands
  -h, --help    Show this help message and exit

Options:
  -n, --name    Skill name to release

Notes:
  - Get the last versions of skill from their github repository."
    printf "%s\n" "$_str"
}

###
# Release process
###
release() {
    _r_rc="${SUCCESS}"
    for _skill in ${SKILLS_HANDLED}; do
        print_info "Releasing ${_skill}..."
        case "${_skill}" in
            "rust-guide") 
                _release_rust_guide ;;
            *)
                print_error "release: Internal error"
                _r_rc="${FAILURE}"
                ;;
        esac
    done
}

# ===========
# Entry point
# -----------

# shellcheck disable=SC2034
while [ $# -gt 0 ]; do
    case "$1" in
        help|--help|-h)          usage;                     exit "${SUCCESS}" ;;
        quiet|--quiet|-q)        QUIET=1;                   shift 1           ;;
        verbose|--verbose|-v)    VERBOSE=1;                 shift 1           ;;
        -vv)                     VERBOSE=1; DEBUG=1;        shift 1           ;;
        name|--name|-n)
            if [ -z "$2" ]; then
                print_error "$1 requires an argument"
                exit "${FAILURE}"
            elif ! _is_exists_skill "$2"; then
                exit "${FAILURE}"
            else
                shift 2
            fi
            ;;
        -*)
            print_error "Unknown argument: $1"
            usage
            exit "${FAILURE}"
            ;;
        *)
            if ! _is_exists_skill "$1"; then
                exit "${FAILURE}"
            else
                shift 1
            fi
            ;;
    esac
done

_check_tools_needed || {
    print_error "Please install the missing tools and try again. Aborting."
    exit "${FAILURE}"
}

TMPDIR="$(mktemp -d)"
if [ -z "${TMPDIR}" ] || [ ! -e "${TMPDIR}" ]; then
    print_error "Failed to create the tmp dir"
    exit "${FAILURE}"
fi
print_debug "Temp dir created at ${TMPDIR}"
trap "_clean" EXIT INT TERM HUP

release || {
    print_error "Release Failed"
    exit "${FAILURE}"
}

exit "${SUCCESS}"
