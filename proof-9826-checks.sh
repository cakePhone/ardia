#!/bin/bash
set -uo pipefail
rm -f proof-9826-checks.sh
GPUI_CHECKS_HERE=1 scripts/gpui-checks.sh --crates ardia-ui,ardia-app fmt clippy test || { echo "CHECKS FAILED"; exit 1; }
echo "CHECKS PASSED"
perl -0pi -e 's/\n        self\.hand_keys_to_side_panel\(&panel_motion, window, cx\);//' crates/ardia-ui/src/window/browser_window.rs
echo "calls left: $(grep -c 'self.hand_keys_to_side_panel' crates/ardia-ui/src/window/browser_window.rs)"
cargo test -p ardia-ui --lib extension_side_panel_focus > revert.log 2>&1; rc=$?
grep -E "^test |test result|panicked|assert" revert.log | head -30
if [ $rc -ne 0 ]; then echo "REVERT FAILS AS EXPECTED"; else echo "REVERT PASSED UNEXPECTEDLY"; exit 1; fi
