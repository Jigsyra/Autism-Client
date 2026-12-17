package autismclient.gui.vanillaui;

import autismclient.util.AutismTheme;
import autismclient.util.AutismTheme.Channel;

public final class UiColors {
    public int screenScrim;
    public int window;
    public int windowStrong;
    public int header;
    public int headerHover;
    public int row;
    public int rowAlt;
    public int rowHover;
    public int field;
    public int fieldFocused;
    public int border;
    public int borderSoft;
    public int buttonBorder;
    public int hairline;
    public int hoverVeil;
    public int accent;
    public int accentDark;
    public int accentSoft;
    public int success;
    public int successSoft;
    public int text;
    public int muted;
    public int disabled;
    public int bad;

    public UiColors() {
        recompute();
    }

    public void recompute() {
        screenScrim = 0x66000000;
        window = 0xD8101010;
        windowStrong = 0xEE101010;
        header = 0xF0202020;
        headerHover = 0xFF303030;

        row = 0xB0181818;
        rowAlt = 0x94202020;
        rowHover = 0xC9303030;
        field = 0xD9101010;
        fieldFocused = 0xE8202020;
        border = 0xFFFFFFFF;
        borderSoft = 0xCC8B8B8B;

        buttonBorder = 0xFF8B8B8B;
        hairline = 0x2BFFFFFF;
        hoverVeil = 0x10FFFFFF;
        accent = 0xFFFFFFFF;
        accentDark = 0xFF4A4A4A;
        accentSoft = 0x44FFFFFF;
        success = AutismTheme.recolor(0xFF3FE87E, Channel.SUCCESS);
        successSoft = AutismTheme.recolor(0x663FE87E, Channel.SUCCESS);
        text = 0xFFFFFFFF;
        muted = 0xFFA0A0A0;
        disabled = 0xFF707070;
        bad = 0xFFFF5555;
    }
}
