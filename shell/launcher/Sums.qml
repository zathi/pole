pragma Singleton

import Quickshell

// The calculator's last answer and past sums, until Pole closes.
Singleton {
    property var ans: null
    property var past: [] // the latest first

    function keep(text: string, value: real): void {
        ans = value;
        past = [text, ...past.filter(t => t !== text)].slice(0, Spec.sums);
    }
}
