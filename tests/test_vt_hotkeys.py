import importlib.util
from pathlib import Path
from types import SimpleNamespace
import unittest

try:
    from evdev import ecodes as keys
except ImportError:
    keys = None


@unittest.skipIf(keys is None, 'python-evdev is not installed')
class VTHotkeysTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        path = Path(__file__).resolve().parents[1] / 'setup/vt-hotkeys.py'
        spec = importlib.util.spec_from_file_location('vt_hotkeys', path)
        cls.module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cls.module)

    def targets(self, *events, active=None):
        states = iter(active or [[]])
        keyboard = SimpleNamespace(active_keys=lambda: next(states), read_loop=lambda: iter(events))
        return list(self.module.hotkeys(keyboard))

    def test_requires_both_modifiers_and_ignores_repeats(self):
        def key(code, value=1):
            return SimpleNamespace(type=keys.EV_KEY, code=code, value=value)

        self.assertEqual(self.targets(
            key(keys.KEY_3), key(keys.KEY_LEFTCTRL), key(keys.KEY_3),
            key(keys.KEY_RIGHTSHIFT), key(keys.KEY_3), key(keys.KEY_3, 2), key(keys.KEY_3, 0),
            key(keys.KEY_2), key(keys.KEY_LEFTCTRL, 0), key(keys.KEY_1),
            key(keys.KEY_RIGHTCTRL), key(keys.KEY_1),
        ), [3, 1])

    def test_resync_after_dropped_events(self):
        digit = SimpleNamespace(type=keys.EV_KEY, code=keys.KEY_1, value=1)
        dropped = SimpleNamespace(type=keys.EV_SYN, code=keys.SYN_DROPPED)
        report = SimpleNamespace(type=keys.EV_SYN, code=keys.SYN_REPORT)
        self.assertEqual(self.targets(dropped, digit, report, digit,
                                      active=[[], [keys.KEY_RIGHTCTRL, keys.KEY_LEFTSHIFT]]), [1])
