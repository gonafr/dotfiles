import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

// GNOME Shell reverses three-finger swipes when natural-scroll is off, and has no separate setting for them.
// Each swipe gesture only uses its settings object to read natural-scroll, so replacing that object
// changes the swipes and leaves two-finger scrolling alone.
const NATURAL_SETTINGS = {get_boolean: () => true};

export default class MacosSwipeGesturesExtension extends Extension {
    enable() {
        const {controls} = Main.overview._overview;

        // These are private GNOME Shell fields, so check them when adding a new version to metadata.json.
        this._patched = [
            Main.wm._workspaceAnimation, // left/right on the desktop: switch workspace
            Main.overview, // up/down: open or close the overview
            controls._workspacesDisplay, // left/right in the overview: switch workspace
            controls._appDisplay, // left/right in the app grid: switch page
        ]
            .map(owner => owner?._swipeTracker?._touchpadGesture)
            .filter(gesture => gesture?._touchpadSettings)
            .map(gesture => ({gesture, original: gesture._touchpadSettings}));

        for (const {gesture} of this._patched)
            gesture._touchpadSettings = NATURAL_SETTINGS;
    }

    disable() {
        for (const {gesture, original} of this._patched)
            gesture._touchpadSettings = original;
        this._patched = null;
    }
}
