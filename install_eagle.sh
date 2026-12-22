export MAIN_HOST_NAME=home.base
export SUBNET="192.168.86.0/24"

if [ -f .env ]; then
  set -a
  source ./.env
  set +a
fi

PLAYBOOK="playbook.yml"
ARGS=()
for arg in "$@"; do
  if [ "$arg" = "--bootstrap" ]; then
    PLAYBOOK="bootstrap.yml"
  else
    ARGS+=("$arg")
  fi
done

ANSIBLE_DISPLAY_SKIPPED_HOSTS=false ansible-playbook -i hosts.yml "$PLAYBOOK" ${ARGS[@]+"${ARGS[@]}"}
