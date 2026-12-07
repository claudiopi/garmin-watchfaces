import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Draws the whole watch face: background, gradient time, chips and batteries (as chips or as semicircles).
class FaceRenderer {
    private const TIME_STRIPS = 28;          // strips of the time's vertical gradient
    private const PROGRESS_STRENGTH = 0.62;  // how much of the level color is blended into the bar
    private const ICON_GAP = 6;              // space between icon and text
    private const BATTERY_W = 20;            // battery icon drawn in the battery chip
    private const BATTERY_H = 11;
    private const BATTERY_TIP = 3;
    private const ARC_TRACK = 0x2A2A30;      // empty part of the semicircles
    private const ARC_PIECE = 3;             // degrees of each gradient segment
    // Layers of the lit part, from back to front: [radial offset of the center and
    // thickness, both in arc widths; tint: >= 0 blends with white, < 0 intensity over black].
    private const ARC_LAYERS = [
        [-0.95, 0.35, -0.12],   // far glow toward the center
        [-0.65, 0.35, -0.28],   // near glow
        [0.0, 1.0, 0.0],        // the arc
        [0.3, 0.4, 0.3]         // lighter outer edge
    ];
    // Chip fonts, from largest to smallest: the largest one that fits in all of them is used.
    private const CHIP_FONTS = [Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];

    private var _size as Number;
    private var _layout as ChipLayout;
    private var _arcLayout as ArcLayout;
    private var _hits as HitMap;
    private var _timeFont as WatchUi.FontResource;
    private var _background as WatchUi.BitmapResource?;
    private var _backgroundIndex as Number = 0;   // background loaded in _background (0 = none)
    private var _thousandsSeparator as String;
    private var _iconBolt as WatchUi.BitmapResource;
    private var _iconFire as WatchUi.BitmapResource;
    private var _iconSteps as WatchUi.BitmapResource;
    private var _iconHeart as WatchUi.BitmapResource;
    private var _iconThermo as WatchUi.BitmapResource;

    function initialize(size as Number, hits as HitMap) {
        _size = size;
        _layout = new ChipLayout(size);
        _arcLayout = new ArcLayout(size);
        _hits = hits;
        _timeFont = WatchUi.loadResource(Rez.Fonts.TimeFont) as WatchUi.FontResource;
        _thousandsSeparator = WatchUi.loadResource(Rez.Strings.ThousandsSeparator) as String;
        _iconBolt = WatchUi.loadResource(Rez.Drawables.IcBolt) as WatchUi.BitmapResource;
        _iconFire = WatchUi.loadResource(Rez.Drawables.IcFire) as WatchUi.BitmapResource;
        _iconSteps = WatchUi.loadResource(Rez.Drawables.IcSteps) as WatchUi.BitmapResource;
        _iconHeart = WatchUi.loadResource(Rez.Drawables.IcHeart) as WatchUi.BitmapResource;
        _iconThermo = WatchUi.loadResource(Rez.Drawables.IcThermo) as WatchUi.BitmapResource;
    }

    function draw(dc as Graphics.Dc, clock as System.ClockTime, settings as Settings) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        _hits.clear();
        drawBackground(dc, settings.background);

        var data = new Readings();
        var chips = buildChips(data);
        if (settings.batteryArcs) {
            chips = chips.slice(2, null);   // the batteries go in the semicircles
        }
        var centers = settings.batteryArcs ? _arcLayout.chipCenters : _layout.chipCenters;
        var w = settings.batteryArcs ? _arcLayout.chipWidth : _layout.chipWidth;
        var h = settings.batteryArcs ? _arcLayout.chipHeight : _layout.chipHeight;
        var font = chipFont(dc, chips, w, h);
        if (settings.batteryArcs) {
            drawBatteryArcs(dc, data, font, settings);
        }
        for (var i = 0; i < chips.size(); i++) {
            drawChip(dc, centers[i][0], centers[i][1], w, h, chips[i], font, settings.chipColor);
        }
        drawTime(dc, Format.time(clock), settings.batteryArcs ? _arcLayout.timeCenterY : _layout.timeCenterY, settings);
    }

    // Top arc: watch battery; bottom arc: Body Battery, each with its value near it. Touching and holding one opens
    // its widget.
    private function drawBatteryArcs(dc as Graphics.Dc, data as Readings, font as Graphics.FontType,
                                 settings as Settings) as Void {
        var bodyBattery = data.bodyBattery != null ? data.bodyBattery as Number : 0;
        drawArcGauge(dc, true, data.battery, settings.timeBottomColor, settings.accentColor);
        drawArcGauge(dc, false, bodyBattery, settings.timeBottomColor, settings.accentColor);

        var battery = new Chip(null, Format.percent(data.battery), null, data.battery, 0);
        var body = new Chip(_iconBolt, Format.number(data.bodyBattery), null, null, 0);
        drawContent(dc, _size / 2, _arcLayout.topLabelY, battery, font);
        drawContent(dc, _size / 2, _arcLayout.bottomLabelY, body, font);

        var bandHeight = _arcLayout.topLabelY + dc.getFontHeight(font) / 2;
        _hits.add(_size / 5, 0, _size * 3 / 5, bandHeight, Complications.COMPLICATION_TYPE_BATTERY);
        _hits.add(_size / 5, _size - bandHeight, _size * 3 / 5, bandHeight,
                  Complications.COMPLICATION_TYPE_BODY_BATTERY);
    }

    // Continuous semicircle centered at the top (`top`) or at the bottom, in the style of the fenix 8
    // native watch faces.
    // The lit part (level 0-100, clockwise) has a gradient from `from` to `to` along
    // the arc, a lighter outer edge and a faint inward glow; the rest stays gray.
    private function drawArcGauge(dc as Graphics.Dc, top as Boolean, level as Number,
                                  from as Number, to as Number) as Void {
        var c = _size / 2;
        var width = _arcLayout.gaugeWidth;
        var radius = c - _arcLayout.margin - width / 2;
        var span = _arcLayout.arcSpan;
        // Angles in degrees, 0 = 3 o'clock, counterclockwise. Both fill clockwise:
        // the top one from the left and the bottom one from the right.
        var start = top ? 90 + span / 2 : 270 + span / 2;
        var filled = span * level / 100;

        if (filled < span) {
            dc.setPenWidth(width);
            dc.setColor(ARC_TRACK, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(c, c, radius, Graphics.ARC_CLOCKWISE, start - filled, start - span);
        }
        // Short segments, each with its own gradient color; they overlap by one degree so there are no seams.
        for (var done = 0; done < filled; done += ARC_PIECE) {
            var piece = filled - done < ARC_PIECE ? filled - done : ARC_PIECE;
            var color = Palette.mix(from, to, (done + piece / 2.0) / span);
            var end = start - done - piece - (done + piece < filled ? 1 : 0);
            for (var g = 0; g < ARC_LAYERS.size(); g++) {
                var layer = ARC_LAYERS[g] as Array<Float>;
                var tint = layer[2] >= 0 ? Palette.mix(color, Graphics.COLOR_WHITE, layer[2])
                                         : Palette.mix(Graphics.COLOR_BLACK, color, -layer[2]);
                dc.setPenWidth((width * layer[1]).toNumber() + 1);
                dc.setColor(tint, Graphics.COLOR_TRANSPARENT);
                dc.drawArc(c, c, radius + (width * layer[0]).toNumber(), Graphics.ARC_CLOCKWISE, start - done, end);
            }
        }
        dc.setPenWidth(1);
    }

    // Same order as ChipLayout.chipCenters.
    private function buildChips(data as Readings) as Array<Chip> {
        var bodyBattery = data.bodyBattery != null ? data.bodyBattery as Number : 0;
        return [
            new Chip(null, Format.percent(data.battery), Complications.COMPLICATION_TYPE_BATTERY,
                     data.battery, Palette.batteryColor(data.battery)),
            new Chip(_iconBolt, Format.number(data.bodyBattery), Complications.COMPLICATION_TYPE_BODY_BATTERY,
                     bodyBattery, Palette.bodyBatteryColor(bodyBattery)),
            new Chip(_iconFire, Format.thousands(data.calories, _thousandsSeparator),
                     Complications.COMPLICATION_TYPE_CALORIES, null, 0),
            new Chip(_iconSteps, Format.thousands(data.steps, _thousandsSeparator),
                     Complications.COMPLICATION_TYPE_STEPS, null, 0),
            new Chip(_iconHeart, Format.number(data.heartRate), Complications.COMPLICATION_TYPE_HEART_RATE, null, 0),
            // The sensor temperature widget is not available to third-party watch faces: it opens nothing.
            new Chip(_iconThermo, Format.temperature(data.temperature), null, null, 0)
        ];
    }

    // Chosen background (index from Settings.background; 0 = black). The bitmap stays loaded as long as
    // the setting does not change, and is released when switching to black.
    private function drawBackground(dc as Graphics.Dc, index as Number) as Void {
        if (index != _backgroundIndex) {
            _background = null;
            _backgroundIndex = index;
            var resource = backgroundResource(index);
            if (resource != null) {
                _background = WatchUi.loadResource(resource) as WatchUi.BitmapResource;
            }
        }
        var bitmap = _background;
        if (bitmap != null) {
            dc.drawBitmap(0, 0, bitmap);
        }
    }

    private function backgroundResource(index as Number) as ResourceId? {
        switch (index) {
            case 1: return Rez.Drawables.BgTopo;
            case 2: return Rez.Drawables.BgCircuit;
            default: return null;
        }
    }

    // The time is drawn several times, each clipped to a horizontal strip with a different
    // color: that builds the vertical gradient (Connect IQ has no gradient text).
    private function drawTime(dc as Graphics.Dc, text as String, centerY as Number, settings as Settings) as Void {
        var height = dc.getFontHeight(_timeFont);
        var top = centerY - height / 2;
        var strip = (height + TIME_STRIPS - 1) / TIME_STRIPS;
        var width = dc.getTextWidthInPixels(text, _timeFont);
        _hits.add((_size - width) / 2, top, width, height, WabiAction.NEXT_THEME);
        for (var i = 0; i < TIME_STRIPS; i++) {
            var t = i.toFloat() / (TIME_STRIPS - 1);
            dc.setClip(0, top + i * strip, _size, strip);
            dc.setColor(Palette.mix(settings.timeTopColor, settings.timeBottomColor, t), Graphics.COLOR_TRANSPARENT);
            dc.drawText(_size / 2, top, _timeFont, text, Graphics.TEXT_JUSTIFY_CENTER);
        }
        dc.clearClip();
    }

    // The largest font with which the content of every chip fits in its pill.
    private function chipFont(dc as Graphics.Dc, chips as Array<Chip>, w as Number, h as Number) as Graphics.FontType {
        var font = Graphics.FONT_XTINY;
        for (var i = 0; i < CHIP_FONTS.size(); i++) {
            font = CHIP_FONTS[i] as Graphics.FontType;
            var widest = 0;
            for (var j = 0; j < chips.size(); j++) {
                var width = contentWidth(dc, chips[j], font);
                widest = width > widest ? width : widest;
            }
            if (widest + h / 3 <= w && dc.getFontHeight(font) <= h + 12) {
                break;
            }
        }
        return font;
    }

    private function drawChip(dc as Graphics.Dc, cx as Number, cy as Number, w as Number, h as Number, chip as Chip,
                              font as Graphics.FontType, chipColor as Number) as Void {
        var x = cx - w / 2;
        var y = cy - h / 2;

        dc.setColor(chipColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x, y, w, h, h / 2);
        var progress = chip.progress;
        if (progress != null && progress > 0) {
            dc.setClip(x, y, w * progress / 100, h);
            dc.setColor(Palette.mix(chipColor, chip.progressColor, PROGRESS_STRENGTH), Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(x, y, w, h, h / 2);
            dc.clearClip();
        }
        var type = chip.complicationType;
        if (type != null) {
            _hits.add(x, y, w, h, type);
        }

        drawContent(dc, cx, cy, chip, font);
    }

    // Chip icon (or battery icon) + text, centered at (cx, cy).
    private function drawContent(dc as Graphics.Dc, cx as Number, cy as Number, chip as Chip,
                                 font as Graphics.FontType) as Void {
        var contentX = cx - contentWidth(dc, chip, font) / 2;
        var icon = chip.icon;
        if (icon == null) {
            var level = chip.progress;
            drawBatteryGlyph(dc, contentX, cy, level != null ? level : 0);
            contentX += BATTERY_W + BATTERY_TIP;
        } else {
            dc.drawBitmap(contentX, cy - icon.getHeight() / 2, icon);
            contentX += icon.getWidth();
        }
        dc.setColor(Palette.TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(contentX + ICON_GAP, cy, font, chip.text,
                    Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function contentWidth(dc as Graphics.Dc, chip as Chip, font as Graphics.FontType) as Number {
        var icon = chip.icon;
        var iconWidth = icon == null ? BATTERY_W + BATTERY_TIP : icon.getWidth();
        return iconWidth + ICON_GAP + dc.getTextWidthInPixels(chip.text, font);
    }

    // Battery icon with its charge level, vertically centered at cy.
    private function drawBatteryGlyph(dc as Graphics.Dc, x as Number, cy as Number, level as Number) as Void {
        var y = cy - BATTERY_H / 2;
        dc.setColor(Palette.TEXT, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(x, y, BATTERY_W, BATTERY_H, 3);
        dc.setPenWidth(1);
        dc.fillRectangle(x + BATTERY_W, y + 3, BATTERY_TIP, BATTERY_H - 6);
        dc.fillRectangle(x + 3, y + 3, (BATTERY_W - 6) * level / 100, BATTERY_H - 6);
    }
}
