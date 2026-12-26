# Kubernetes deployment platform

Ship a small CloudOps dashboard with Helm. Test a broken release on an ephemeral kind cluster and restore the previous version. Use the included Argo CD application for a separate, manually approved GitOps deployment.

[Rollback workflow](https://github.com/amol-saraf-2076/kubernetes-deployment-platform/actions) · [Helm packages](https://gitlab.com/amol-saraf-2076/kubernetes-deployment-platform/-/pipelines) · [Dashboard image](https://hub.docker.com/r/amolsaraf2076/cloudops-toolkit)

## Try a release locally

Use a disposable cluster with Docker, kind, kubectl, Helm 3, curl and Python 3. The drill checks the current context before making changes.

```sh
sh render.sh
kind create cluster --name cloudops-ci
bash rollout.sh
kubectl --context kind-cloudops-ci port-forward service/cloudops 8080:80
```

Open http://127.0.0.1:8080. End the port forward and remove the disposable cluster with `kind delete cluster --name cloudops-ci`.

## What the drill proves

| Phase | Evidence |
| --- | --- |
| Install | Two replicas become ready. The service returns the expected incident response. |
| Inject a failure | The new pod probes a missing path. The rollout stalls while two old replicas remain available. |
| Recover | Helm restores revision 1. The deployment becomes ready and the probe path returns to /ready. |

A successful drill checks availability at specific points. It does not establish an uptime guarantee.

## Configuration

The [chart](chart/values.yaml) pins the image by digest. The default service stays inside the cluster. The application displays synthetic data without login.

- Enable autoscaling.enabled only when the resource metrics API is working. The HPA controls 2–6 replicas at 70% average CPU utilization. Helm omits the replica count in this mode.
- Enable ingress.enabled only after configuring an ingress controller, host, TLS secret and any access controls needed for the environment.
- With Argo CD installed, review [the Application](gitops/application.yaml), set a reviewed commit as targetRevision, then apply and sync manually. Keep this deployment separate from the destructive test cluster. Revert the desired state in Git for a GitOps rollback.

The chart disables service account token mounting, uses a read-only filesystem and drops all Linux capabilities. A disruption budget keeps at least one replica available during voluntary evictions.

[MIT license](LICENSE)
