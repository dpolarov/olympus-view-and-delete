import com.flynew.photomanager.CameraRange;

/** Run with java -ea after compiling together with CameraRange.java. */
class CameraRangeCheck {
    public static void main(String[] args) {
        long size = 8_000_000_000L;
        long from = 6_000_000_000L;
        String suffix = "bytes 6000000000-7999999999/8000000000";
        assert CameraRange.offset(206, suffix, size - from, from, size) == from;
        assert CameraRange.offset(200, null, size, from, size) == 0;
        assert CameraRange.offset(200, null, -1, 0, size) == 0;
        rejects(206, null, size - from, from, size);
        rejects(206, suffix, 1, from, size);
        rejects(206, suffix, -1, from + 1, size);
        rejects(206, suffix, -1, from, size + 1);
        rejects(206, "bytes 6000000000-6999999999/8000000000", -1, from, size);
        rejects(200, null, 1024, from, size);
        rejects(416, null, -1, from, size);
        String row = "/DCIM/100OMSYS,FILE.MOV,8000000000,32,22000,121";
        String path = "/DCIM/100OMSYS/FILE.MOV";
        assert CameraRange.matches(row, path, size, 22000, 121);
        assert !CameraRange.matches(row, path, size, 22000, 120);
        assert !CameraRange.matches(row, path, size - 1, 22000, 121);
        assert !CameraRange.matches(row, path + "2", size, 22000, 121);
        System.out.println("CameraRange checks passed");
    }

    private static void rejects(int code, String range, long length, long from, long size) {
        try {
            CameraRange.offset(code, range, length, from, size);
            throw new AssertionError("Invalid response accepted");
        } catch (IllegalArgumentException expected) {
            // Expected.
        }
    }
}
