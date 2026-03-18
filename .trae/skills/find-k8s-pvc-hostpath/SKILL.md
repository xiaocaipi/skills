---
name: "find-k8s-pvc-hostpath"
description: "Finds the host path of a K8s PVC on the node where the pod is running. Invoke when user asks to locate PVC host path or needs to access PVC data from the host."
---

# Find K8s PVC Host Path

This skill helps you find the actual host path where a Kubernetes PVC is mounted on the node where the pod is running.

## When to Invoke

Invoke this skill when:
- User asks to find the host path of a PVC
- User needs to access PVC data directly from the host machine
- User wants to debug storage issues by checking files on the host
- User needs to verify PVC mounting on the node

## Required Information

Before starting, gather or ask for:
1. **Remote host**: SSH address of the K8s node (e.g., 10.151.5.195)
2. **Pod name**: The name of the pod using the PVC
3. **Namespace**: The namespace where the pod is located
4. **Volume name**: The volume mount name in the pod (e.g., "kestrel")

## Query Steps

### Step 1: Verify Pod Exists

```bash
ssh <remote-host> "kubectl get pods -A | grep <pod-name>"
```

Example:
```bash
ssh 10.151.5.195 "kubectl get pods -A | grep cognitivesvc-x-t4-cff7446cd-m88xg"
```

### Step 2: Get Pod Details

```bash
ssh <remote-host> "kubectl get pod <pod-name> -n <namespace> -o yaml"
```

Key information to extract:
- `metadata.uid`: Pod unique identifier
- `nodeName`: Node where pod is running
- `spec.volumes`: Find the PVC claim name for the volume

### Step 3: Get PVC Information

```bash
ssh <remote-host> "kubectl get pvc <pvc-name> -n <namespace> -o yaml"
```

Key information:
- `spec.volumeName`: The PV name bound to this PVC

### Step 4: Get PV Information

```bash
ssh <remote-host> "kubectl get pv <pv-name> -o yaml"
```

Key information:
- `spec.csi.driver`: Storage driver type (e.g., rook-ceph.cephfs.csi.ceph.com)
- `spec.csi.volumeAttributes.subvolumePath`: For CephFS

### Step 5: Find Mount Points on Host

```bash
ssh <remote-host> "mount | grep <pv-name>"
```

Or for CephFS:
```bash
ssh <remote-host> "mount | grep ceph"
```

### Step 6: Get Pod UID

```bash
ssh <remote-host> "kubectl get pod <pod-name> -n <namespace> -o jsonpath='{.metadata.uid}'"
```

### Step 7: Verify Host Path

```bash
ssh <remote-host> "ls -la /var/lib/kubelet/pods/<pod-uid>/volumes/kubernetes.io~csi/<pv-name>/mount"
```

## Host Path Format

### For CephFS CSI Storage
```
/var/lib/kubelet/pods/<pod-uid>/volumes/kubernetes.io~csi/<pv-name>/mount
```

Example:
```
/var/lib/kubelet/pods/718c43dc-891c-4bf1-a5f6-994064cadbf5/volumes/kubernetes.io~csi/pvc-c1de98a2-e932-400d-ae64-43c5df8ca9a5/mount
```

### For NFS Storage
```
/var/lib/kubelet/pods/<pod-uid>/volumes/kubernetes.io~nfs/<pv-name>/
```

### For hostPath
Directly use the path specified in the hostPath configuration.

## Quick Query Commands

### Quick Method (Known Pod UID and PV Name)
```bash
ssh <remote-host> "kubectl get pod <pod-name> -n <namespace> -o jsonpath='{.metadata.uid}' | xargs -I {} echo /var/lib/kubelet/pods/{}/volumes/kubernetes.io~csi/<pv-name>/mount"
```

### Using mount Command
```bash
ssh <remote-host> "mount | grep <pv-name>"
```

## Generic Query Script

```bash
#!/bin/bash

POD_NAME="<pod-name>"
NAMESPACE="<namespace>"
VOLUME_NAME="<volume-name>"
REMOTE_HOST="<remote-host>"

# Get Pod UID
POD_UID=$(ssh $REMOTE_HOST "kubectl get pod $POD_NAME -n $NAMESPACE -o jsonpath='{.metadata.uid}'")

# Get PVC name
PVC_NAME=$(ssh $REMOTE_HOST "kubectl get pod $POD_NAME -n $NAMESPACE -o jsonpath=\"{.spec.volumes[?(@.name==\\\"$VOLUME_NAME\\\")].persistentVolumeClaim.claimName}\"")

# Get PV name
PV_NAME=$(ssh $REMOTE_HOST "kubectl get pvc $PVC_NAME -n $NAMESPACE -o jsonpath='{.spec.volumeName}'")

# Build host path
HOST_PATH="/var/lib/kubelet/pods/$POD_UID/volumes/kubernetes.io~csi/$PV_NAME/mount"

echo "Pod: $POD_NAME"
echo "Namespace: $NAMESPACE"
echo "Volume: $VOLUME_NAME"
echo "PVC: $PVC_NAME"
echo "PV: $PV_NAME"
echo "Pod UID: $POD_UID"
echo "Host Path: $HOST_PATH"
```

## Important Notes

1. **Storage Type**: Different storage types have different path formats
   - CephFS: Uses CSI driver with specific path format
   - NFS: Different mount path structure
   - hostPath: Direct path access

2. **Permissions**: Requires SSH access to the K8s node and kubectl permissions

3. **Pod Status**: Pod must be running to see mount information

4. **Multi-node**: If pods run on different nodes, query the specific node where the pod is running

5. **StorageClass**: Confirm the storage type by checking PVC's storageClass

## Example Output

After completing the steps, provide the user with:

```
Pod Information:
- Name: cognitivesvc-x-t4-cff7446cd-m88xg
- Namespace: sfe
- UID: 718c43dc-891c-4bf1-a5f6-994064cadbf5
- Node: stduio-5-195 (10.151.5.195)

PVC Information:
- PVC Name: pvc-nas-kestrel
- PV Name: pvc-c1de98a2-e932-400d-ae64-43c5df8ca9a5
- Storage Type: CephFS (ReadWriteMany)
- Capacity: 50Gi

Host Path:
/var/lib/kubelet/pods/718c43dc-891c-4bf1-a5f6-994064cadbf5/volumes/kubernetes.io~csi/pvc-c1de98a2-e932-400d-ae64-43c5df8ca9a5/mount
```

## Troubleshooting

- **Pod not found**: Check namespace and pod name
- **Mount not found**: Verify pod is running and PVC is bound
- **Permission denied**: Check SSH and kubectl permissions
- **Path doesn't exist**: Verify storage type and path format
