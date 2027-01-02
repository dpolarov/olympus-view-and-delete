package com.flynew.photomanager;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Only an exact suffix of the same original may be appended to a partial file. */
public final class CameraRange {
    private static final Pattern SUFFIX =
        Pattern.compile("bytes (\\d+)-(\\d+)/(\\d+)", Pattern.CASE_INSENSITIVE);

    private CameraRange() {}

    public static long offset(int status, String range, long length, long from, long total) {
        if (status == 200) {
            if (length >= 0 && total > 0 && length != total) {
                throw new IllegalArgumentException("Unexpected file length");
            }
            return 0;
        }
        Matcher match = SUFFIX.matcher(range == null ? "" : range.trim());
        if (status != 206 || from <= 0 || from >= total || !match.matches()
                || Long.parseLong(match.group(1)) != from
                || Long.parseLong(match.group(2)) != total - 1
                || Long.parseLong(match.group(3)) != total
                || (length >= 0 && length != total - from)) {
            throw new IllegalArgumentException("Invalid camera byte range");
        }
        return from;
    }

    public static boolean matches(String row, String path, long size, int date, int time) {
        String[] parts = row.split(",", 7);
        if (parts.length < 6 || !path.equals(parts[0].trim() + "/" + parts[1].trim())) {
            return false;
        }
        try {
            return Long.parseLong(parts[2].trim()) == size
                && (Integer.parseInt(parts[3].trim()) & 16) == 0
                && Integer.parseInt(parts[4].trim()) == date
                && Integer.parseInt(parts[5].trim()) == time;
        } catch (NumberFormatException malformed) {
            return false;
        }
    }
}
