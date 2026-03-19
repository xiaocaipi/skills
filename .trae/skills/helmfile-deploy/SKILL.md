---
name: "helmfile-deploy"
description: "Deploys Kubernetes components using Helm/Helmfile. Invoke when user wants to deploy a new component, troubleshoot deployment issues, or configure storage/Secrets for components like ClickHouse, Hadoop, Redis, etc."
---

# Helmfile Component Deployment Guide

This skill provides comprehensive guidance for deploying Kubernetes components using Helm/Helmfile in the sensestudio-cdf (local) and sensefoundry (109 remote) projects.

## 0. Deployment Workflow (3 Steps)

When deploying any component, follow these 3 steps in order:

### Step 1: Storage Preparation (Pre-deployment)
- Check if component requires local storage (PV/PVC)
- Create directories and mount points if needed
- **If no storage needed, explicitly confirm: "此组件无需创建目录和挂载"**

### Step 2: Configuration Update (Helmfile)
- Update `release.yaml` with component version
- Update `base.yaml` with component configuration
- Create `values/<component>/values-<instance>.yaml`
- **After updating, confirm with user before proceeding**

### Step 3: Deployment Execution
- Verify dependencies are ready
- Run `helmfile -f release.yaml sync <component>`
- Verify pods are running

## 1. Deployment Commands Reference

### 1.1 Using Helmfile (Recommended)

```bash
# Enter helmfile directory
cd /data/awesome/sensestudio-cdf

# Deploy specific component
helmfile -f release.yaml sync <component>

# Deploy with specific values
helmfile -f release.yaml -e <environment> sync <component>

# Dry run
helmfile -f release.yaml sync --dry-run <component>

# Destroy/undeploy component
helmfile -l name=<component>-<instance> destroy

# Example: Deploy clickhouse
helmfile -l name=clickhouse-olap sync

# Example: Deploy batch-manager-service
helmfile -l name=batch-manager-service-default sync
```

### 1.2 Using Helm (for testing)

```bash
# Install/upgrade
helm upgrade --install <release-name> <chart> \
  --version <version> \
  -n <namespace> \
  -f values/<component>/values-<instance>.yaml

# Template to verify
helm template <release-name> <chart> \
  --version <version> \
  -n <namespace> \
  -f values/<component>/values-<instance>.yaml
```

### 1.3 Post-Deployment Verification

```bash
# Check pod status
kubectl get pods -n <namespace> | grep <component>

# Check logs
kubectl logs -n <namespace> -l app.kubernetes.io/name=<component> --tail=100 -f

# Check events
kubectl get events -n <namespace> --sort-by='.lastTimestamp' | grep <component>

# Check services
kubectl get svc -n <namespace> | grep <component>
```

## 3. Pre-Deployment Checklist

Before deploying any component, verify:

### 3.1 Environment Comparison
- Compare with reference environments:
  - **172.20.26.109** (sensefoundry - test environment)
    - SSH: `ssh root@172.20.26.109`
    - Helmfile path: `/data/awesome/sensefoundry/`
  - **studio-26-204** (production/staging environment)
    - SSH: `ssh root@studio-26-204`
    - Storage path: `/mnt/locals/`
    - Local path: `/locals/`
- Check directory structure: `/mnt/locals/`
- Check mount points: `mount | grep <component>`
- Check existing StorageClasses: `kubectl get sc`

### 3.2 Required Files
Ensure these files exist and are properly configured:
- `release.yaml` - Component version and repository info
- `base.yaml` - Component base configuration (enabled, namespace, needs, nodeSelector)
- `values/<component>/values-<instance>.yaml` - Instance-specific values
- `values/<component>/values.yaml.gotmpl` - Template values (if needed)

### 3.3 Dependencies
Verify all dependencies are deployed:
```bash
# Check dependency pods
kubectl get pods -n component | grep <dependency-name>

# Example for ClickHouse
check: zookeeper-default, kafka-default, redis-default
```

## 4. Storage Configuration (Local Volume Provisioner)

### 4.1 Directory Structure

Components requiring local storage need directories under `/mnt/locals/`:

```
/mnt/locals/
├── <component>-data/
│   ├── volume0
│   ├── volume1
│   └── ...
├── <component>-metadata/
│   └── volume0
└── <component>-keeper/
    └── volume0
```

### 4.2 StorageClass Configuration

Add to `values/local-volume-provisioner/values.yaml.gotmpl`:

```yaml
- name: storageclass-local-<component>
  hostDir: "/mnt/locals/<component>"
  mountDir: "/local-<component>-disks"
  storageClass: true
```

### 4.3 Directory Creation Commands

#### 4.3.1 Generic Commands (for any node)

```bash
# Create directories on each node
ssh root@<node> "mkdir -p /mnt/locals/<component>/volume0"

# If bind mount is needed
ssh root@<node> "mount --bind /locals/<component>/volume0 /mnt/locals/<component>/volume0"
```

#### 4.3.2 Studio-26-204 Node (Production/Staging Environment)

```bash
# Step 1: Create directories on studio-26-204
ssh root@studio-26-204 "mkdir -p /mnt/locals/<component>/volume0"
ssh root@studio-26-204 "mkdir -p /mnt/locals/<component>/volume1"
ssh root@studio-26-204 "mkdir -p /mnt/locals/<component>-data/volume0"
ssh root@studio-26-204 "mkdir -p /mnt/locals/<component>-metadata/volume0"

# Step 2: Create source directories (if using bind mount)
ssh root@studio-26-204 "mkdir -p /locals/<component>/volume0"
ssh root@studio-26-204 "mkdir -p /locals/<component>/volume1"

# Step 3: Bind mount (if required)
ssh root@studio-26-204 "mount --bind /locals/<component>/volume0 /mnt/locals/<component>/volume0"
ssh root@studio-26-204 "mount --bind /locals/<component>/volume1 /mnt/locals/<component>/volume1"

# Step 4: Verify mount
ssh root@studio-26-204 "mount | grep <component>"
ssh root@studio-26-204 "ls -la /mnt/locals/<component>/"

# Step 5: Add to fstab for persistence (optional but recommended)
ssh root@studio-26-204 "echo '/locals/<component>/volume0 /mnt/locals/<component>/volume0 none bind 0 0' >> /etc/fstab"
ssh root@studio-26-204 "echo '/locals/<component>/volume1 /mnt/locals/<component>/volume1 none bind 0 0' >> /etc/fstab"
```

#### 4.3.3 Quick Example: ClickHouse on Studio-26-204

```bash
# Create all required directories for ClickHouse
ssh root@studio-26-204 "mkdir -p /mnt/locals/ch-data/volume0 /mnt/locals/ch-data/volume1"
ssh root@studio-26-204 "mkdir -p /mnt/locals/ch-metadata/volume0"
ssh root@studio-26-204 "mkdir -p /mnt/locals/ch-keeper/volume0"

# Verify
ssh root@studio-26-204 "ls -la /mnt/locals/ | grep ch"
```

### 4.4 Verification

```bash
# Check StorageClasses
kubectl get sc | grep <component>

# Check PVCs
kubectl get pvc -n component | grep <component>

# Check mounts
mount | grep <component>
```

## 5. Secret Configuration

### 5.1 Global Secret (password-secrets)

Many components use the global `password-secrets` in the `component` namespace:

```bash
# Check if password-secrets exists
kubectl get secret -n component password-secrets

# View available keys
kubectl get secret -n component password-secrets -o jsonpath='{.data}' | jq 'keys'
```

### 5.2 Chart Secret Logic

Some Charts use conditional logic for Secret selection:

```yaml
# Example from ClickHouse Chart
{{ if $.Values.global.isViper }}password-secrets{{ else }}{{ $fullname }}-secret{{ end }}
```

To use global Secret, add to values:
```yaml
global:
  isViper: true
```

### 5.3 Component-Specific Secrets

If using independent secrets, ensure they contain required keys:
- `<component>_admin_username`
- `<component>_admin_password`
- Dependency credentials (redis, kafka, etc.)

## 6. Configuration Files

### 6.1 release.yaml

```yaml
<component>:
  version: <version-tag>
  group: <group-name>
  repo: sf
  # local_chart: /data/awesome/cdf/chart/<component>  # Use only for local development
```

### 6.2 base.yaml

```yaml
<component>:
  <instance>:
    enabled: true
    namespace: component
    needs:
      - component/<dependency-1>
      - component/<dependency-2>
    nodeSelector:
      <label-key>: "<label-value>"
    # Additional configuration
```

### 6.3 values-<instance>.yaml

```yaml
global:
  isViper: true  # Use global password-secrets

dep:
  <dependency>:
    enabled: true
    nameSuffix: <suffix>
    namespace: component

persistence:
  storageClass: storageclass-local-<component>
  volumeSize: 10G
  volumeType: localvolume

# Component-specific configuration
```

## 7. Legacy Deployment Commands

### 7.1 Using Helmfile (Legacy)

```bash
# Deploy specific component
helmfile -f release.yaml sync <component>

# Deploy with specific values
helmfile -f release.yaml -e <environment> sync <component>

# Dry run
helmfile -f release.yaml sync --dry-run <component>
```

### 7.2 Using Helm (Legacy) (for testing)

```bash
# Install/upgrade
helm upgrade --install <release-name> <chart> \
  --version <version> \
  -n <namespace> \
  -f values/<component>/values-<instance>.yaml

# Template to verify
helm template <release-name> <chart> \
  --version <version> \
  -n <namespace> \
  -f values/<component>/values-<instance>.yaml
```

## 8. Troubleshooting

### 8.1 Common Errors

| Error | Cause | Solution |
|-------|-------|----------|
| Mount point does not exist | Directory not created on node | Create directory: `mkdir -p /mnt/locals/<component>/volume0` |
| StorageClass not found | Local Volume Provisioner not configured | Add StorageClass to values.yaml.gotmpl and redeploy |
| Pod has unbound immediate PersistentVolumeClaims | PVC cannot bind to PV | Check StorageClass name matches, check directory exists |
| Error: couldn't find key xxx in Secret | Secret missing required key | Add `global.isViper: true` to use password-secrets, or create component-specific Secret |
| ImagePullBackOff | Image not found or no pull secret | Check image tag, check imagePullSecrets |
| CrashLoopBackOff | Container crashing | Check logs: `kubectl logs <pod> -n component` |

### 8.2 Debug Commands

#### 8.2.1 General Debug Commands

```bash
# Check pod status
kubectl get pods -n component | grep <component>

# Describe pod for events
kubectl describe pod <pod-name> -n component

# Check logs
kubectl logs <pod-name> -n component
kubectl logs <pod-name> -n component --previous  # Previous container

# Check PVC
kubectl describe pvc <pvc-name> -n component

# Check PV
kubectl get pv | grep <component>

# Check events
kubectl get events -n component --sort-by='.lastTimestamp' | grep <component>
```

#### 8.2.2 Studio-26-204 Node Specific Debug

```bash
# SSH to studio-26-204 and check storage
ssh root@studio-26-204 "ls -la /mnt/locals/<component>/"
ssh root@studio-26-204 "mount | grep <component>"
ssh root@studio-26-204 "df -h"

# Check if directories are properly created
ssh root@studio-26-204 "ls -la /mnt/locals/"
ssh root@studio-26-204 "ls -la /locals/"

# Verify bind mounts
ssh root@studio-26-204 "cat /etc/fstab | grep locals"

# Fix permission issues
ssh root@studio-26-204 "chmod 755 /mnt/locals/<component>/volume0"
ssh root@studio-26-204 "chown 1000:1000 /mnt/locals/<component>/volume0"

# Recreate missing directories
ssh root@studio-26-204 "mkdir -p /mnt/locals/<component>/volume0 && mount --bind /locals/<component>/volume0 /mnt/locals/<component>/volume0"
```

## 9. Environment Comparison

### 9.1 Compare with 109 Reference Environment (Test)

```bash
# SSH to reference environment
ssh root@172.20.26.109

# Check helmfile directory
cd /data/awesome/sensefoundry

# Compare deployments
ssh root@172.20.26.109 "kubectl get pods -n component | grep <component>"
ssh root@172.20.26.109 "kubectl get pvc -n component | grep <component>"
ssh root@172.20.26.109 "helm list -n component | grep <component>"
ssh root@172.20.26.109 "helm get values <release-name> -n component"
ssh root@172.20.26.109 "cat /data/awesome/sensefoundry/values/<component>/values-<instance>.yaml"
```

### 9.2 Compare with Studio-26-204 (Production/Staging)

```bash
# Check storage directories on studio-26-204
ssh root@studio-26-204 "ls -la /mnt/locals/ | grep <component>"
ssh root@studio-26-204 "mount | grep <component>"
ssh root@studio-26-204 "df -h | grep locals"

# Check node labels
ssh root@studio-26-204 "kubectl get nodes --show-labels | grep <component>"

# Compare with 109
ssh root@172.20.26.109 "ls -la /mnt/locals/ | grep <component>"
ssh root@studio-26-204 "ls -la /mnt/locals/ | grep <component>"
```

## 10. Best Practices

1. **Always compare with reference environment (172.20.26.109)** before making changes
2. **Use Chart repository versions** instead of local charts for production
3. **Set `global.isViper: true`** to use centralized password-secrets
4. **Create storage directories before deployment**
5. **Verify dependencies are ready** before deploying dependent components
6. **Use nodeSelector** to schedule pods on appropriate nodes
7. **Check resource limits** to ensure nodes have sufficient capacity
8. **Keep local (sensestudio-cdf) and 109 (sensefoundry) configurations in sync**

## 11. Quick Reference

### 11.1 File Locations

**Local Environment (sensestudio-cdf):**
- Charts: `/data/awesome/cdf/chart/`
- Values: `/data/awesome/sensestudio-cdf/values/`
- Helmfiles: `/data/awesome/sensestudio-cdf/helmfiles/`
- Release config: `/data/awesome/sensestudio-cdf/release.yaml`
- Base config: `/data/awesome/sensestudio-cdf/base.yaml`

**Remote Environment 109 (sensefoundry):**
- Charts: `/data/awesome/cdf/chart/` (shared)
- Values: `/data/awesome/sensefoundry/values/`
- Helmfiles: `/data/awesome/sensefoundry/helmfiles/`
- Release config: `/data/awesome/sensefoundry/release.yaml`
- Base config: `/data/awesome/sensefoundry/base.yaml`
- SSH: `root@172.20.26.109`

### Common Components
| Component | Dependencies | Storage Required |
|-----------|-------------|------------------|
| ClickHouse | zookeeper, kafka, redis | Yes (3 types) |
| Hadoop | - | Yes |
| Redis | - | Optional |
| Kafka | zookeeper | Yes |
| ZooKeeper | - | Yes |
| TiDB | - | Yes |

### 11.2 Common Components

| Component | Dependencies | Storage Required |
|-----------|-------------|------------------|
| ClickHouse | zookeeper, kafka, redis | Yes (3 types) |
| Hadoop | - | Yes |
| Redis | - | Optional |
| Kafka | zookeeper | Yes |
| ZooKeeper | - | Yes |
| TiDB | - | Yes |

### 11.3 Useful Aliases
```bash
alias k='kubectl'
alias kc='kubectl -n component'
alias kcg='kubectl -n component get'
alias kcd='kubectl -n component describe'
alias kcl='kubectl -n component logs'
```
