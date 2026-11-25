#!/usr/bin/python3
"""Switch between the desktop and text console from the built-in keyboard."""
from contextlib import closing
import ctypes
import fcntl
import os
import struct
import sys

from evdev import InputDevice, ecodes as keys

# Linux UAPI: _IOW('E', 0x93, struct input_mask), and linux/vt.h.
EVIOCSMASK = 0x40104593
VT_ACTIVATE = 0x5606
CONTROL = {keys.KEY_LEFTCTRL, keys.KEY_RIGHTCTRL}
SHIFT = {keys.KEY_LEFTSHIFT, keys.KEY_RIGHTSHIFT}
TARGETS = {keys.KEY_1: 1, keys.KEY_3: 3}
WATCHED = CONTROL | SHIFT | TARGETS.keys()


def set_event_mask(fd, event_type, codes):
    # The kernel requires bitmaps in native unsigned-long units.
    word_bits = 8 * ctypes.sizeof(ctypes.c_ulong)
    bitmap = (ctypes.c_ulong * (max(codes) // word_bits + 1))()
    for code in codes:
        word, bit = divmod(code, word_bits)
        bitmap[word] |= 1 << bit
    mask = struct.pack('=IIQ', event_type, ctypes.sizeof(bitmap), ctypes.addressof(bitmap))
    fcntl.ioctl(fd, EVIOCSMASK, mask)


def hotkeys(keyboard):
    modifiers = (CONTROL | SHIFT).intersection(keyboard.active_keys())
    dropped = False
    for event in keyboard.read_loop():
        if event.type == keys.EV_SYN and event.code == keys.SYN_DROPPED:
            dropped = True
        elif dropped:
            if event.type == keys.EV_SYN and event.code == keys.SYN_REPORT:
                modifiers = (CONTROL | SHIFT).intersection(keyboard.active_keys())
                dropped = False
        elif event.type == keys.EV_KEY:
            if event.code in CONTROL or event.code in SHIFT:
                if event.value == 1:
                    modifiers.add(event.code)
                elif event.value == 0:
                    modifiers.discard(event.code)
            elif event.value == 1 and modifiers & CONTROL and modifiers & SHIFT:
                if event.code in TARGETS:
                    yield TARGETS[event.code]


def main(device):
    with closing(InputDevice(device)) as keyboard:
        # Filter at the kernel on this descriptor only. No grabbing, forwarding,
        # or logging normal keystrokes, and no changes to the compositor.
        set_event_mask(keyboard.fd, keys.EV_KEY, WATCHED)
        set_event_mask(keyboard.fd, keys.EV_SYN, {keys.EV_KEY})
        console = os.open('/dev/tty0', os.O_RDONLY | os.O_NOCTTY)
        try:
            for vt in hotkeys(keyboard):
                fcntl.ioctl(console, VT_ACTIVATE, vt)
        finally:
            os.close(console)


if __name__ == '__main__':
    main(sys.argv[1])
