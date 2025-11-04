#!/usr/bin/env bash
set -e

echo "=== 🔧 Bootable USB Utility ==="
echo

# Ask for ISO file
read -rp "Enter path to ISO file: " ISO
if [[ ! -f "$ISO" ]]; then
  echo "❌ ISO file not found: $ISO"
  exit 1
fi

# Ask for USB device
read -rp "Enter USB device path (e.g., /dev/sdb): " DEV
if [[ ! -b "$DEV" ]]; then
  echo "❌ Device not found: $DEV"
  exit 1
fi

# Confirm
echo
echo "You selected:"
echo "  ISO : $ISO"
echo "  USB : $DEV"
echo
read -rp "⚠️  Are you sure these are correct? This may erase $DEV. (y/N): " CONFIRM
[[ "$CONFIRM" != [yY] ]] && echo "Aborted." && exit 0

# Choose action
echo
echo "Choose an option:"
echo "  1) Check for safety only"
echo "  2) Write ISO to USB and then check"
read -rp "Enter choice [1-2]: " CHOICE
echo

# Safety check function
check_safety() {
  echo "🔍 Checking USB integrity..."
  if sudo dd if="$DEV" bs=4M status=none | sha256sum | grep -q "$(sha256sum "$ISO" | awk '{print $1}')"; then
    echo "✅ USB matches ISO (safe)"
  else
    echo "❌ USB does NOT match ISO!"
  fi
}

# Option 1: Only check
if [[ "$CHOICE" == "1" ]]; then
  check_safety
  exit 0
fi

# Option 2: Write and check
if [[ "$CHOICE" == "2" ]]; then
  echo "💽 Writing ISO to USB..."
  sudo umount "${DEV}"* 2>/dev/null || true
  sudo dd if="$ISO" of="$DEV" bs=4M status=progress conv=fsync
  sync
  echo "✅ Write complete."
  echo
  check_safety
  exit 0
fi

echo "❌ Invalid choice."
exit 1
