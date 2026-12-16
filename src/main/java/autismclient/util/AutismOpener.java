package autismclient.util;

import java.awt.Desktop;
import java.io.File;
import java.net.URI;
import java.util.Locale;

/** Replaces {@code Util.getPlatform().openUri/openFile}, which 26.3 removed. */
public final class AutismOpener {
    private AutismOpener() {}

    public static void openUri(String url) {
        if (url == null) return;
        openUri(URI.create(url));
    }

    public static void openUri(URI uri) {
        try {
            if (Desktop.isDesktopSupported() && Desktop.getDesktop().isSupported(Desktop.Action.BROWSE)) {
                Desktop.getDesktop().browse(uri);
                return;
            }
        } catch (Throwable ignored) {
        }
        run(uri.toString());
    }

    public static void openFile(File file) {
        if (file == null) return;
        try {
            if (Desktop.isDesktopSupported() && Desktop.getDesktop().isSupported(Desktop.Action.OPEN)) {
                Desktop.getDesktop().open(file);
                return;
            }
        } catch (Throwable ignored) {
        }
        run(file.getAbsolutePath());
    }

    private static void run(String target) {
        String os = System.getProperty("os.name", "").toLowerCase(Locale.ROOT);
        try {
            if (os.contains("win")) new ProcessBuilder("rundll32", "url.dll,FileProtocolHandler", target).start();
            else if (os.contains("mac")) new ProcessBuilder("open", target).start();
            else new ProcessBuilder("xdg-open", target).start();
        } catch (Throwable ignored) {
        }
    }
}
