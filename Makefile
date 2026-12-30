export PATH := $(HOME)/.local/share/falco-lab/bin:$(PATH)

.PHONY: tools cluster check helm-repo clean

tools:
	bash infra/install-tools.sh

cluster:
	bash infra/create-cluster.sh

check:
	kubectl --context kind-falco-lab get nodes
	kubectl --context kind-falco-lab get pods -A
	helm list --kube-context kind-falco-lab -A

helm-repo:
	helm repo add falcosecurity https://falcosecurity.github.io/charts
	helm repo update falcosecurity
	helm search repo falcosecurity/falco

clean:
	kind delete cluster --name falco-lab
