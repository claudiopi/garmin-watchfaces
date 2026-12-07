import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Watch face lifecycle: when to draw and in which mode.
//
// Battery saving: with the screen active the system calls onUpdate every second, but the watch face
// is drawn into a buffer and most seconds it is only copied. It is redrawn when the minute changes,
// every REFRESH_MS (heart rate, steps...) or when the settings change.
// On AMOLED with always-on display (sleep) it shows only the time, dimmed and shifting every
// minute so it does not burn in the screen.
class WabiView extends WatchUi.WatchFace {
    private const REFRESH_MS = 10000;
    private const LOW_POWER_COLOR = 0x505050;
    private const LOW_POWER_SHIFT = 0.03;   // anti burn-in shift, as a fraction of the width

    private var _settings as Settings;
    private var _hits as HitMap = new HitMap();
    private var _renderer as FaceRenderer?;
    private var _frame as Graphics.BufferedBitmapReference?;
    private var _dirty as Boolean = true;
    private var _lastMinute as Number = -1;
    private var _lastRenderMs as Number = 0;
    private var _burnInProtection as Boolean = false;

    function initialize(settings as Settings) {
        WatchFace.initialize();
        _settings = settings;
        var device = System.getDeviceSettings();
        if (device has :requiresBurnInProtection) {
            _burnInProtection = device.requiresBurnInProtection;
        }
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _renderer = new FaceRenderer(dc.getWidth(), _hits);
        _dirty = true;
    }

    // Forces a redraw on the next onUpdate (for example, when the settings change).
    function invalidate() as Void {
        _dirty = true;
    }

    // What the tapped point does: a complication type or a WabiAction, or null if nothing.
    function actionAt(x as Number, y as Number) as Number? {
        return _hits.find(x, y);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var clock = System.getClockTime();
        if (lowPower()) {
            drawLowPower(dc, clock);
            _dirty = true;
            return;
        }
        var renderer = _renderer;
        if (renderer == null) {
            return;
        }

        var buffer = frameBuffer(dc);
        if (buffer == null) {
            renderer.draw(dc, clock, _settings);
            return;
        }
        var now = System.getTimer();
        if (_dirty || clock.min != _lastMinute || now - _lastRenderMs >= REFRESH_MS) {
            renderer.draw(buffer.getDc(), clock, _settings);
            _lastMinute = clock.min;
            _lastRenderMs = now;
            _dirty = false;
        }
        dc.drawBitmap(0, 0, buffer);
    }

    function onEnterSleep() as Void {
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        WatchUi.requestUpdate();
    }

    // Asks the display, not onEnterSleep: the face may start while the screen is already in always-on mode.
    private function lowPower() as Boolean {
        return _burnInProtection && System.getDisplayMode() != System.DISPLAY_MODE_HIGH_POWER;
    }

    // Screen-sized buffer (in the graphics pool). Null if the device does not support it or
    // the system freed it; in that case drawing goes straight to the screen.
    private function frameBuffer(dc as Graphics.Dc) as Graphics.BufferedBitmap? {
        if (_frame == null && (Graphics has :createBufferedBitmap)) {
            _frame = Graphics.createBufferedBitmap({:width => dc.getWidth(), :height => dc.getHeight()});
        }
        var frame = _frame;
        if (frame == null) {
            return null;
        }
        var buffer = frame.get();
        if (buffer == null) {
            _frame = null;   // the system freed the buffer: create a new one on the next frame
            _dirty = true;
        }
        return buffer as Graphics.BufferedBitmap?;
    }

    private function drawLowPower(dc as Graphics.Dc, clock as System.ClockTime) as Void {
        var w = dc.getWidth();
        var step = (w * LOW_POWER_SHIFT).toNumber();
        var dx = ((clock.min % 5) - 2) * step;
        var dy = (((clock.min / 5) % 5) - 2) * step;
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(LOW_POWER_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2 + dx, dc.getHeight() / 2 + dy, Graphics.FONT_NUMBER_MEDIUM, Format.time(clock),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
