package com.flynew.photomanager;

import java.util.Arrays;
import java.util.UUID;

/** OM smartphone transfer mode only. No shutter, settings, or power-off commands. */
final class OmBleProtocol {
    static final UUID SERVICE = UUID.fromString("adc505f9-4e58-4b71-b8ca-983bb8c73e4f");
    static final UUID COMMAND = UUID.fromString("82f949b4-f5dc-4cf3-ab3c-fd9fd4017b68");
    static final UUID RESPONSE = UUID.fromString("b7a8015c-cb94-4efa-bda2-b7921fa9951f");
    static final UUID EVENT = UUID.fromString("05a02050-0860-4919-8add-9801fba8b6ed");
    static final UUID CCCD = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb");

    // Android removes the company ID before returning manufacturer data.
    static int flags(int company, byte[] data) {
        if (company != 0x04d0 && company != 0x09f1) return -1;
        if (data == null || data.length != 6 || data[0] != 1 || data[1] != 0) return -1;
        return data[3] & 255;
    }

    enum Action { WARM, POWER, WIFI, UNSUPPORTED }

    static Action action(int flags) {
        if (flags < 0 || flags > 255) return Action.UNSUPPORTED;
        if ((flags & 1) == 0) return Action.WARM;
        if ((flags & 8) != 0) return Action.WIFI;
        if ((flags & 32) != 0) return Action.UNSUPPORTED;
        return Action.POWER;
    }

    enum Request {
        AUTH(12, 2), POWER(15, 1), WIFI(29, 1);

        private final int family;
        private final int sub;
        Request(int family, int sub) {
            this.family = family;
            this.sub = sub;
        }

        byte[] frame(byte[] secret) {
            byte[] data = this == AUTH ? secret : new byte[]{2};
            if (data == null || data.length < 1 || data.length > 12) {
                throw new IllegalArgumentException("Invalid BLE payload length");
            }
            byte[] bytes = new byte[data.length + 8];
            bytes[0] = 1;
            bytes[1] = (byte)(this == AUTH ? 1 : 2);
            bytes[2] = (byte)(data.length + 3);
            bytes[3] = (byte)family;
            bytes[4] = 1;
            bytes[5] = (byte)sub;
            System.arraycopy(data, 0, bytes, 6, data.length);
            int sum = family + 1 + sub;
            for (byte b : data) sum += b & 255;
            bytes[bytes.length - 2] = (byte)sum;
            return bytes;
        }

        boolean accepts(int status) {
            return status == 0 || (this == POWER && status == 1);
        }
    }

    /** Notifications can arrive before Android completes the command write. */
    static final class Exchange {
        final Request request;
        private boolean written;
        private boolean acknowledged;
        private int sequence;
        private int status = -1;
        private byte[] frame;

        Exchange(Request request, byte[] secret) {
            this.request = request;
            frame = request.frame(secret);
        }

        byte[] outgoing() { return frame; }

        void clear() {
            if (frame != null) Arrays.fill(frame, (byte)0);
            frame = null;
        }

        void written() {
            if (written) throw new IllegalStateException("Duplicate write");
            written = true;
            clear();
        }

        void receive(byte[] value) {
            if (status != -1 || value.length < 7 || value.length > 20 || value[0] != 4 ||
                    value[3] != request.family || value[5] != request.sub) {
                throw new IllegalArgumentException("Unexpected BLE response");
            }
            sequence = value[1] & 255;
            status = value[6] & 255;
        }

        byte[] takeAck() {
            if (!written || status < 0 || acknowledged) return null;
            acknowledged = true;
            return new byte[]{2, (byte)sequence, 0, 0, 0};
        }

        boolean accepted() { return acknowledged && request.accepts(status); }
    }

    private OmBleProtocol() {}
}
