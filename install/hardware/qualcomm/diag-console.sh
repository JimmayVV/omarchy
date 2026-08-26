# DIAGNOSTIC ONLY -- fork branch snapdragon-diag, never for upstream.
# Show the kernel's own messages on the panel during boot so a hang on real
# hardware leaves its last lines on screen instead of a black panel.
if omarchy-hw-qualcomm-soc; then
  mkdir -p /etc/limine-entry-tool.d
  cat >/etc/limine-entry-tool.d/zz-snapdragon-diag.conf <<'CONF'
# DIAGNOSTIC (snapdragon-diag): visible boot on the panel
KERNEL_CMDLINE[default]+=" earlycon=efifb console=tty0 loglevel=7 ignore_loglevel"
CONF
fi
