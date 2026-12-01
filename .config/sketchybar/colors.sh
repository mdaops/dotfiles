#!/bin/bash

# Palette colours (BLACK, WHITE, RED, ..., BG0-2, BATTERY_1-5) come from the
# shared theme. Change them with scripts/theme in the dotfiles repo.
source "$CONFIG_DIR/theme.sh"
export TRANSPARENT=0x00000000

# General bar colors
export BAR_COLOR=$BG0
export BAR_BORDER_COLOR=$BG2
export BACKGROUND_1=$BG1
export BACKGROUND_2=$BG2
export ICON_COLOR=$WHITE # Color of all icons
export LABEL_COLOR=$WHITE # Color of all labels
export POPUP_BACKGROUND_COLOR=$BAR_COLOR
export POPUP_BORDER_COLOR=$WHITE
export SHADOW_COLOR=$BLACK

