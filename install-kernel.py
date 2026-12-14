#!/usr/bin/env python3
"""Stage only a self-describing YUXIN 3.18.140 kernel with a matching appended FDT."""
import pathlib, struct, sys, zlib
blob = pathlib.Path(sys.argv[1]).read_bytes()
gz = zlib.decompressobj(31)
image = gz.decompress(blob)
dt = gz.unused_data
if not gz.eof or image[56:60] != b'ARM\x64' or b'Linux version 3.18.140' not in image:
    sys.exit('Expected ARM64 Linux 3.18.140')
if dt[:4] != b'\xd0\x0d\xfe\xed' or struct.unpack_from('>I', dt, 4)[0] != len(dt) or b'reconstructed,ft6x36-readback' not in dt:
    sys.exit('Expected the K01 appended DTB')
config = zlib.decompress(image.split(b'IKCFG_ST', 1)[1],31).decode().splitlines()
for line in ['CONFIG_ARCH_MTK_PROJECT="k37mv1_64_yuxin"', 'CONFIG_CUSTOM_KERNEL_LCM="st7796s_hvga_dsi_cmd"',
             'CONFIG_LCM_WIDTH="240"', 'CONFIG_LCM_HEIGHT="320"', 'CONFIG_MTK_YUXIN_SPI_COMPOSITION=y',
             'CONFIG_TOUCHSCREEN_FT6X36_READBACK=y', 'CONFIG_SECURITY_SELINUX=y', '# CONFIG_KSU is not set']:
    if line not in config:
        sys.exit('Missing recovery setting ' + line)
out = pathlib.Path(__file__).resolve().parent / 'prebuilt' / 'Image.gz-dtb'
out.parent.mkdir(exist_ok=True)
if not out.exists() or out.read_bytes() != blob:
    out.write_bytes(blob)
print('YUXIN 3.18.140, verified built-in config and appended K01 FDT')
