apiVersion: v1
kind: PersistentVolume
metadata:
  name: ${pv_name}
spec:
  capacity:
    storage: ${storage_size}
  accessModes:
    - ReadWriteOnce
  hostPath:
    path: /data/${pv_name}
  persistentVolumeReclaimPolicy: Retain
  storageClassName: "${storage_class}"
