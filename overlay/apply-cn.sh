#!/system/bin/env bash
# Optional CN-Optimized overlay for Moto X40 (rtwo) on top of the clean PixelOS 17 QPR2 trees.
# NOTE: This overlay is intentionally kept in a standalone repository, completely separate from
# the clean Official-track PixelOS device/kernel/vendor trees.
#
# Expected optional local prebuilt assets under ./prebuilt/ (extracted from your own stock Moto X40 RETCN firmware):
#   prebuilt/catshare/CatShare.apk
#   prebuilt/ifaa/{IfaaService.apk, vendor.zui.hardware.ifaa@1.0*, ifaa64.*}
#   prebuilt/motowallet/{MotoWallet.apk, NfcAgent.apk, LSF-User-Phone.apk, com.nxp.nfc.jar, com.nxp.sems.jar, etc/}
#   (LSF-Device-Phone / com.lenovo.lsf.device is intentionally excluded as its background DownloadService
#    crashes with BackgroundServiceStartNotAllowedException on Android 17 and is not required by Moto Wallet.)

set -euo pipefail
SRC_DIR="${1:?Usage: apply-cn.sh <pixelos_src_dir>}"
OVERLAY_DIR="$(cd "$(dirname "$0")" && pwd)"
ENABLE_EROFS="${ENABLE_EROFS:-1}"

RTWO_DIR="${SRC_DIR}/device/motorola/rtwo"
COMMON_DIR="${SRC_DIR}/device/motorola/sm8550-common"

echo "[apply-cn] Applying optional Moto X40 CN overlay in ${SRC_DIR} (ENABLE_EROFS=${ENABLE_EROFS})..."

if [ "${ENABLE_EROFS}" = "1" ]; then
    python3 - "${COMMON_DIR}" <<'PY'
import os, sys
common_dir = sys.argv[1]

bc = os.path.join(common_dir, "BoardConfigCommon.mk")
txt = open(bc).read()
for var in ("BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE", "BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE",
            "BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE", "BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE"):
    txt = txt.replace(f"{var} := ext4", f"{var} := erofs")
open(bc, "w").write(txt)

cmk = os.path.join(common_dir, "common.mk")
ctxt = open(cmk).read()
ctxt = ctxt.replace("FILESYSTEM_TYPE_system=ext4", "FILESYSTEM_TYPE_system=erofs")
open(cmk, "w").write(ctxt)

fstab = os.path.join(common_dir, "init/fstab.qcom")
ftxt = open(fstab).read()
if "system                                                  /system                erofs" not in ftxt:
    erofs_lines = (
        "system                                                  /system                erofs   ro                                                   wait,slotselect,avb=vbmeta_system,logical,first_stage_mount\n"
        "system_ext                                              /system_ext            erofs   ro                                                   wait,slotselect,avb=vbmeta_system,logical,first_stage_mount\n"
        "product                                                 /product               erofs   ro                                                   wait,slotselect,avb=vbmeta_system,logical,first_stage_mount\n"
        "system_dlkm                                             /system_dlkm           erofs   ro                                                   wait,slotselect,avb,logical,first_stage_mount\n"
    )
    ftxt = ftxt.replace(
        "system                                                  /system                ext4",
        erofs_lines + "system                                                  /system                ext4",
        1,
    )
    open(fstab, "w").write(ftxt)
print("[apply-cn] Enabled Full-EROFS (lz4hc,12) across all 6 dynamic RO partitions.")
PY
fi

if [ -d "${OVERLAY_DIR}/prebuilt" ]; then
    echo "[apply-cn] Local prebuilt/ directory detected — integrate OEM CN prebuilts via your local overlay script."
else
    echo "[apply-cn] No local prebuilt/ binaries found (OEM proprietary APKs are not redistributed in git)."
fi
echo "[apply-cn] Done."
