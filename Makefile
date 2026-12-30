.PHONY: cluster check

cluster:
	bash infra/create-cluster.sh

check:
	kubectl --context kind-falco-lab get nodes
	kubectl --context kind-falco-lab get pods -A
	helm list --kube-context kind-falco-lab -A
