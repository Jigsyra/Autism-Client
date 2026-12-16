package autismclient.util;

import java.awt.FileDialog;
import java.awt.Frame;
import java.awt.GraphicsEnvironment;
import java.io.File;

/** Native "open file" dialog; replaces LWJGL tinyfd, which 26.3 no longer ships. */
public final class AutismFileDialog {
    private AutismFileDialog() {}

    /** Returns the chosen absolute path, or null when cancelled or no dialog is available. */
    public static String open(String title, String defaultPath) {
        if (GraphicsEnvironment.isHeadless()) return null;
        try {
            FileDialog dialog = new FileDialog((Frame) null, title == null ? "Open" : title, FileDialog.LOAD);
            if (defaultPath != null && !defaultPath.isBlank()) {
                File f = new File(defaultPath);
                File dir = f.isDirectory() ? f : f.getParentFile();
                if (dir != null) dialog.setDirectory(dir.getAbsolutePath());
                if (f.isFile()) dialog.setFile(f.getName());
            }
            dialog.setVisible(true);
            String file = dialog.getFile();
            if (file == null) return null;
            String dir = dialog.getDirectory();
            return dir == null ? file : new File(dir, file).getAbsolutePath();
        } catch (Throwable t) {
            return null;
        }
    }
}
