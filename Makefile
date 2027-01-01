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
# ==========================================
# M2 - Falco Deployment and Configuration
# ==========================================

.PHONY: falco falco-check falco-ui falco-remove

FALCO_CHART_VERSION ?= 9.2.2
LAB_KUBECTL := kubectl --context kind-falco-lab -n falco

# Install Falco and Falcosidekick
falco: helm-repo
	kubectl --context kind-falco-lab wait node --all --for=condition=Ready --timeout=120s
	helm upgrade --install falco falcosecurity/falco --version $(FALCO_CHART_VERSION) \
		--kube-context kind-falco-lab \
		--namespace falco \
		--create-namespace \
		-f helm/falco-values.yaml \
		--set-file 'customRules.custom-rules\.yaml=rules/custom-rules.yaml' \
		--wait --timeout 10m
	$(MAKE) falco-check

# Verify Falco deployment
falco-check:
	$(LAB_KUBECTL) rollout status daemonset/falco --timeout=180s
	$(LAB_KUBECTL) get pods -o wide
	$(LAB_KUBECTL) get svc falco-falcosidekick falco-falcosidekick-ui
	@nodes=$$($(LAB_KUBECTL) get nodes -o name) && \
	ready=$$($(LAB_KUBECTL) get ds falco -o jsonpath='{.status.numberReady}') && \
	count=$$(printf '%s\n' "$$nodes" | wc -l) && \
	echo "Falco ready on $$ready of $$count nodes" && \
	test "$$ready" -eq "$$count"

# Access Falcosidekick dashboard
falco-ui:
	$(LAB_KUBECTL) port-forward --address 127.0.0.1 svc/falco-falcosidekick-ui 2802:2802

# Remove Falco deployment
falco-remove:
	helm uninstall falco --kube-context kind-falco-lab -n falco
