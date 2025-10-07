#!/bin/bash
set -eu

# cluster1

ssh-keyscan 192.168.0.10 >> /root/.ssh/known_hosts

mkdir -p /root/.kube
scp 192.168.0.10:/etc/rancher/k3s/k3s.yaml /root/.kube/cluster1.yaml
sed -i -e 's/127.0.0.1/192.168.0.10/g' -e 's/default/cluster1/g' /root/.kube/cluster1.yaml

mkdir -p /home/$LAB_USER/.kube
cp /root/.kube/cluster1.yaml /home/$LAB_USER/.kube/cluster1.yaml

# cluster2

ssh-keyscan 192.168.0.20 >> /root/.ssh/known_hosts

mkdir -p /root/.kube
scp 192.168.0.20:/etc/rancher/k3s/k3s.yaml /root/.kube/cluster2.yaml
sed -i -e 's/127.0.0.1/192.168.0.20/g' -e 's/default/cluster2/g' /root/.kube/cluster2.yaml

mkdir -p /home/$LAB_USER/.kube
cp /root/.kube/cluster2.yaml /home/$LAB_USER/.kube/cluster2.yaml



chown -R $LAB_USER:$LAB_USER /home/$LAB_USER/.kube
