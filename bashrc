tpod-logs() {
  local word="$1"
  # Find the deployment name using grep (pick the first match)
  local deploy
  deploy=$(kubectl get deploy | grep -m1 "$word" | awk '{print $1}')

  if [[ -z "$deploy" ]]; then
    echo "❌ No deployment found for: $word"
    return 1
  fi

  # Get the first pod from that deployment
  local pod
  pod=$(kubectl get pods | grep "$deploy" | head -n1 | awk '{print $1}')

  if [[ -z "$pod" ]]; then
    echo "❌ No pod found for deployment: $deploy"
    return 1
  fi

  echo "📦 Deployment: $deploy"
  echo "🐳 Pod: $pod"
  echo "📝 Saving logs to ${deploy}_$(date +%Y-%m-%d_%H_%M).log"

  # Tail logs from now and save to file
  kubectl logs -f --since=2s "$pod" | tee -a "${deploy}_$(date +%Y-%m-%d_%H_%M).log"
}

gpods() {
  if [[ "$1" == "-a" ]]; then
    shift
    if [[ -n "$1" ]]; then
      kubectl get pods -A | grep --color=always "$1"
    else
      kubectl get pods -A
    fi
  else
    if [[ -n "$1" ]]; then
      kubectl get pods | grep --color=always "$1"
    else
      kubectl get pods
    fi
  fi
}
 # Exec into the first matching pod using partial name
ocb() {
  if [ -z "$1" ]; then
    echo "Usage: ocb <partial-pod-name> [namespace]"
    return 1
  fi

  PARTIAL="$1"
  NAMESPACE="$2"

  if [ -z "$NAMESPACE" ]; then
    POD=$(oc get pods | grep "$PARTIAL" | awk 'NR==1{print $1}')
  else
    POD=$(oc get pods -n "$NAMESPACE" | grep "$PARTIAL" | awk 'NR==1{print $1}')
  fi

  if [ -z "$POD" ]; then
    echo "❌ No pod found matching '$PARTIAL'"
    return 1
  fi

  echo "➡️  Connecting to pod: $POD"
  if [ -z "$NAMESPACE" ]; then
    oc exec -it "$POD" -- bash || oc exec -it "$POD" -- sh
  else
    oc exec -it "$POD" -n "$NAMESPACE" -- bash || oc exec -it "$POD" -n "$NAMESPACE" -- sh
  fi
}

oclogin() {
    pushd ~/
    oc login --server=$(cat ocpinst/auth/kubeconfig | grep server |awk '{print $2}') --username=kubeadmin --password=$(cat ocpinst/auth/kubeadmin-password) --insecure-skip-tls-verify=true
    popd
}







