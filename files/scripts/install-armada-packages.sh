#!/bin/bash
set -euxo pipefail

dnf5 -y remove NetworkManager-wwan NetworkManager-ppp NetworkManager-bluetooth NetworkManager-adsl || true

pkgs=(
    /tmp/pkg/networkmanager/*.rpm
    /tmp/pkg/wpa_supplicant/*.rpm
    /tmp/pkg/openabl-updater/*.rpm
    /tmp/pkg/armada-ssc/*.rpm
    /tmp/pkg/inputplumber/*.rpm
    /tmp/pkg/libssc/*.rpm
    /tmp/pkg/hexagonrpc/*.rpm
)

dnf5 -y install --setopt=install_weak_deps=False "${pkgs[@]}"

rm -rf /tmp/pkg
