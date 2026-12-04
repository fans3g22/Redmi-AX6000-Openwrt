#!/bin/bash
#
# OpenWrt DIY script part 2 (After Update feeds)
#

# Honk uses eBPF CO-RE and requires the running kernel to expose BTF.
# CONFIG_KERNEL_DEBUG_INFO_BTF in the OpenWrt .config selects the kernel
# option, but write the kernel-level options explicitly as well so target
# fragments cannot silently override them.
for kernel_config in target/linux/mediatek/filogic/config-*; do
  if [ -f "$kernel_config" ]; then
    sed -i -E '/^(# )?CONFIG_(DEBUG_INFO|DEBUG_INFO_BTF|DEBUG_INFO_REDUCED|BPF_SYSCALL|BPF_JIT|TRACEPOINTS|FTRACE|KPROBES|KPROBE_EVENTS|BPF_EVENTS)(=| is not set)/d' "$kernel_config"
    cat >> "$kernel_config" <<'EOF'

# Required by Honk eBPF CO-RE & raw_tracepoint (__skb_recv_udp). OpenWrt strips
# debug symbols from the final image, while retaining BTF & tracepoint support.
CONFIG_DEBUG_INFO=y
# CONFIG_DEBUG_INFO_REDUCED is not set
CONFIG_DEBUG_INFO_BTF=y
CONFIG_BPF_SYSCALL=y
CONFIG_BPF_JIT=y
CONFIG_TRACEPOINTS=y
CONFIG_FTRACE=y
CONFIG_KPROBES=y
CONFIG_KPROBE_EVENTS=y
CONFIG_BPF_EVENTS=y
EOF
  fi
done

# 默认开启全硬件流控 (Flow Offloading / HW NAT)
for f in package/network/config/firewall4/files/firewall.config package/network/config/firewall/files/firewall.config; do
  if [ -f "$f" ]; then
    sed -i '/config defaults/a \\toption flow_offloading '\''1'\''\n\toption flow_offloading_hw '\''1'\''' "$f"
  fi
done

# 移除第三方源中残留或不需要的包 (如 clashoo, 3proxy)
find feeds/ -type d -name "luci-app-clashoo" -exec rm -rf {} + 2>/dev/null || true
find feeds/ -type d -name "3proxy" -exec rm -rf {} + 2>/dev/null || true
find package/ -type d -name "luci-app-clashoo" -exec rm -rf {} + 2>/dev/null || true
find package/ -type d -name "3proxy" -exec rm -rf {} + 2>/dev/null || true
