# syntax=docker/dockerfile:1
ARG ROOTFS_RELEASE
FROM ghcr.io/wizzro/iximiuz-labs-playground:ubuntu-24-04-${ROOTFS_RELEASE}

ARG ARKADE_BIN_DIR
ARG K3S_KUBECTL_VERSION
ARG K9S_VERSION
ARG LAB_USER
ARG NERDCTL_VERSION
ARG NERDCTL_CNI_VERSION

ARG GOGS_VERSION="0.13.3"
ARG GOGS_SHA256="a0702e0cd03a80e7c964b4cec8fa5102f58f506a919c33b1ba454bd3db77e875"

USER root
ENV HOME=/root

RUN --mount=type=bind,source=scripts,target=/tmp/scripts KUBECTL_VERSION=${K3S_KUBECTL_VERSION} \
    /tmp/scripts/get-kubectl.sh
RUN --mount=type=bind,source=scripts,target=/tmp/scripts /tmp/scripts/add-kubectl-alias.sh

RUN --mount=type=bind,source=scripts,target=/tmp/scripts /tmp/scripts/get-helm.sh
RUN --mount=type=bind,source=scripts,target=/tmp/scripts /tmp/scripts/get-krew.sh
RUN --mount=type=bind,source=scripts,target=/tmp/scripts /tmp/scripts/get-krew-plugins.sh
RUN --mount=type=bind,source=scripts,target=/tmp/scripts /tmp/scripts/get-k9s.sh
RUN --mount=type=bind,source=scripts,target=/tmp/scripts /tmp/scripts/get-kubectx.sh
RUN --mount=type=bind,source=scripts,target=/tmp/scripts /tmp/scripts/get-nerdctl.sh

COPY 300.rootfs-ubuntu-k3s-dev-machine-multi-cluster/kubeconfig-setup.sh /opt/iximiuz-labs/kubeconfig-setup.sh
COPY 300.rootfs-ubuntu-k3s-dev-machine-multi-cluster/kubeconfig-setup.service /etc/systemd/system/kubeconfig-setup.service

RUN <<EOR
set -eu

envsubst < /etc/systemd/system/kubeconfig-setup.service > /tmp/kubeconfig-setup.service.tmp
mv /tmp/kubeconfig-setup.service.tmp \
    /etc/systemd/system/kubeconfig-setup.service

ln -s /etc/systemd/system/kubeconfig-setup.service \
    /etc/systemd/system/multi-user.target.wants/kubeconfig-setup.service
EOR


USER $LAB_USER
ENV HOME=/home/$LAB_USER

COPY 300.rootfs-ubuntu-k3s-dev-machine/welcome $HOME/.welcome

RUN --mount=type=bind,source=scripts,target=/tmp/scripts /tmp/scripts/add-kubectl-alias.sh
RUN --mount=type=bind,source=scripts,target=/tmp/scripts /tmp/scripts/get-krew-plugins.sh
RUN --mount=type=bind,source=scripts,target=/tmp/scripts KUBECONFIG=$HOME/.kube/config \
    /tmp/scripts/get-kexp.sh

RUN arkade get kubie
RUN mkdir -p $HOME/.kube && cat > $HOME/.kube/kubie.yaml <<EOF
theme:
  context: cyan
  namespace: yellow
  info: green

kubeconfig_paths:
  - ~/.kube/config
  - ~/.kube/*.yml
  - ~/.kube/*.yaml
EOF

RUN arkade get flux

USER root
RUN adduser --quiet --disabled-password --shell /bin/bash --home /home/git --gecos "git" git
RUN wget https://github.com/gogs/gogs/releases/download/v${GOGS_VERSION}/gogs_${GOGS_VERSION}_linux_amd64.tar.gz
RUN echo "${GOGS_SHA256} gogs_${GOGS_VERSION}_linux_amd64.tar.gz" | sha256sum --check
RUN tar -C /home/git -xzf gogs_${GOGS_VERSION}_linux_amd64.tar.gz
RUN rm gogs_${GOGS_VERSION}_linux_amd64.tar.gz

RUN mkdir -p /home/git/gogs/custom/conf
COPY config/gogs/app.ini /home/git/gogs/custom/conf/
RUN mkdir -p /home/git/.ssh
RUN cat > /home/git/.ssh/authorized_keys <<EOF
command="/home/git/gogs/gogs serv key-2 --config='/home/git/gogs/custom/conf/app.ini'",no-port-forwarding,no-X11-forwarding,no-agent-forwarding,no-pty $(cat /home/laborant/.ssh/id_ed25519.pub)
EOF
RUN systemctl enable /home/git/gogs/scripts/systemd/gogs.service
RUN mkdir -p /home/git/gogs-repositories
COPY config/gogs/flux-repositories.tgz /tmp/
RUN tar -C /home/git/gogs-repositories -xf /tmp/flux-repositories.tgz

RUN chown git -R /home/git
