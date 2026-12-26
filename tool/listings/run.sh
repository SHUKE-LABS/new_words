#!/usr/bin/env bash
# Makes the store screenshots in listings/screenshots/.
#
#   tool/listings/run.sh                 capture, add the captions, validate
#   tool/listings/run.sh --compose-only  add the captions to the last captures
#
# Needs Flutter, Python 3 with Pillow and fontTools, and the Noto fonts.
set -euo pipefail

cd "$(dirname -- "${BASH_SOURCE[0]}")/../.."

noto=${LISTING_NOTO_DIR:-/usr/share/fonts}
cjk=$noto/opentype/noto/NotoSansCJK
latin=$noto/truetype/noto/NotoSans
export LISTING_OUT=$PWD/tool/listings/out
export LISTING_CJK_FONT=$cjk-Bold.ttc

die() {
  echo "run.sh: $*" >&2
  exit 1
}

[[ $# -eq 0 || ( $# -eq 1 && $1 == --compose-only ) ]] || die "usage: $0 [--compose-only]"
python3 -c 'import PIL, fontTools' || die "Python needs Pillow and fontTools"
for font in "$cjk-Regular.ttc" "$cjk-Bold.ttc" "$latin-Regular.ttf" "$latin-Bold.ttf"; do
  [[ -f $font ]] || die "missing $font (Debian packages: fonts-noto-cjk, fonts-noto-core)"
done

if [[ ${1:-} != --compose-only ]]; then
  mkdir -p "$LISTING_OUT/fonts"
  for weight in Regular Bold; do
    cp "$latin-$weight.ttf" "$LISTING_OUT/fonts/latin-${weight,,}"
    # Flutter reads only the first face of a collection, which is Japanese.
    python3 -c '
import sys
from fontTools.ttLib import TTFont
TTFont(sys.argv[1], fontNumber=2).save(sys.argv[2])
' "$cjk-$weight.ttc" "$LISTING_OUT/fonts/cjk-${weight,,}"
  done
  rm -rf "$LISTING_OUT/raw"
  # flutter test runs the three devices side by side.
  TZ=UTC flutter test --concurrency=3 tool/listings/{iphone,ipad,play_phone}_test.dart
fi

python3 tool/listings/compose_screenshots.py
python3 tool/listings/validate_screenshots.py
dart run tool/validate_store_listings.dart
