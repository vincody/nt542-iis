#!/bin/sh
# Demo run: same as "ansible-playbook -i inventory.ini cis.yml" with less noise on screen.
cd "$(dirname "$0")" || exit 1
export ANSIBLE_DISPLAY_SKIPPED_HOSTS=false
export ANSIBLE_FORCE_COLOR=true
exec ansible-playbook -i inventory.ini cis.yml "$@"
