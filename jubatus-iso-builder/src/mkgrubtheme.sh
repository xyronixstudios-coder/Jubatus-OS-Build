#!/bin/sh
# kullanım: mkgrubtheme.sh gui|tui HEDEF_DİZİN ASSET_DİZİNİ
V=$1; D=$2; A=$3; mkdir -p "$D"
if [ "$V" = tui ]; then
  cp "$A/grub-theme/hackb_16.pf2" "$D/font.pf2"; BG="#050805"; ACC="#5dffa8"; DIM="#3f8f66"; TITLE="Jubatus OS 3.0  ::  TUI"; LOGO=0
else
  cp "$A/grub-theme/spacegrotesk_21.pf2" "$D/font.pf2"; BG="#0d0b09"; ACC="#f2a93b"; DIM="#6d655a"; TITLE="Jubatus OS 3.0"; LOGO=1
  convert "$A/icons/logo.png" -strip -resize 192x192 PNG32:"$D/logo.png"
fi
mkdir -p "$D/icons"; convert -size 32x32 xc:none PNG32:"$D/icons/unknown.png"; cp "$D/icons/unknown.png" "$D/icons/jubatus.png"
FN=$(perl -0777 -ne 'print $1 if /NAME\0\0\0.([^\0]+)/s' "$D/font.pf2" 2>/dev/null || true); [ -n "$FN" ] || FN="Unifont Regular 16"
echo "GRUB font adi ($V): $FN"
{ echo "desktop-color: \"$BG\""; echo 'title-text: ""'; echo "terminal-font: \"$FN\""
  [ "$LOGO" = 1 ] && echo '+ image { left = 50%-48 top = 7% width = 96 height = 96 file = "logo.png" }'
  echo "+ label { left = 0 top = 21% width = 100% align = \"center\" text = \"$TITLE\" color = \"$ACC\" font = \"$FN\" }"
  echo "+ boot_menu { left = 30% top = 32% width = 40% height = 52% item_font = \"$FN\" item_color = \"$DIM\" selected_item_color = \"$ACC\" item_height = 36 item_padding = 8 item_spacing = 4 scrollbar = false }"
  echo "+ label { left = 0 top = 92% width = 100% align = \"center\" text = \"Enter: boot   e: edit   c: command line\" color = \"$DIM\" font = \"$FN\" }"
} > "$D/theme.txt"
exit 0
