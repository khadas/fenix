#!/bin/bash

LINUX_VER=`uname -r`
if [ ${LINUX_VER::3} == "4.9" ] || [ -f /boot/.next ]; then
	exit
fi

if systemctl is-enabled resize2fs.service | grep "^enabled$" > /dev/null; then
	exit
fi

sync_fbdev_mode()
{
	local mode width height
	mode=$(cat /sys/class/display/mode 2>/dev/null)
	width=
	height=

	case "$mode" in
		2160p*) width=3840; height=2160 ;;
		1080p*) width=1920; height=1080 ;;
		720p*)  width=1280; height=720 ;;
		576p*)  width=720; height=576 ;;
		480p*)  width=720; height=480 ;;
		[0-9]*x[0-9]*p*)
			width=${mode%%x*}
			height=${mode#*x}
			height=${height%%p*}
			;;
	esac

	if [[ "$width" =~ ^[0-9]+$ && "$height" =~ ^[0-9]+$ &&
		$width -gt 0 && $height -gt 0 ]]; then
		fbset -g "$width" "$height" "$width" "$((height * 2))" 32 >/dev/null 2>&1
	fi
}

if ! (systemctl is-active --quiet display-manager.service); then
	## For server
	## Get hdmi resolution
	for x in $(cat /proc/cmdline); do
		case ${x} in
			hdmimode=*)
				hdmimode=${x#*=}
			;;
		esac
	done

	if [ $hdmimode == none ]; then
		drm-setcrtc -d meson -s 0 > /dev/null 2>&1
	else
		drm-setcrtc -d meson -m ${hdmimode} -s 0 > /dev/null 2>&1
	fi
	sleep 0.5
	sync_fbdev_mode
	echo 1 > /sys/class/graphics/fb0/blank
	sleep 0.5
	echo 0 > /sys/class/graphics/fb0/blank
else
	## For desktop
	## Mutter handles the DRM hotplug and modeset itself. Do not restart GDM
	## or modify fbdev here; fbset can suppress the first compositor repaint.
	:
fi

exit
