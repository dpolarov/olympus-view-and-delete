package com.flynew.photomanager;

import java.util.Arrays;
import com.flynew.photomanager.OmBleProtocol.Action;
import com.flynew.photomanager.OmBleProtocol.Request;
import com.flynew.photomanager.OmBleProtocol.Exchange;

public final class OmBleProtocolCheck {
    public static void main(String[] args) {
        byte[] standby = {1, 0, 0, 0, 0, 0};
        assert OmBleProtocol.flags(0x04d0, standby) == 0;
        assert OmBleProtocol.flags(0x09f1, standby) == 0;
        assert OmBleProtocol.flags(0x1234, standby) == -1;
        assert OmBleProtocol.flags(0x04d0, new byte[5]) == -1;
        assert OmBleProtocol.flags(0x04d0, new byte[6]) == -1;
        assert OmBleProtocol.flags(0x09f1, null) == -1;
        assert OmBleProtocol.action(-1) == Action.UNSUPPORTED;
        assert OmBleProtocol.action(0) == Action.WARM;
        assert OmBleProtocol.action(2) == Action.WARM;
        assert OmBleProtocol.action(1) == Action.POWER;
        assert OmBleProtocol.action(9) == Action.WIFI;
        assert OmBleProtocol.action(0x21) == Action.UNSUPPORTED;
        assert OmBleProtocol.action(0x29) == Action.WIFI;
        assert Arrays.equals(Request.POWER.frame(null), new byte[]{1,2,4,15,1,1,2,19,0});
        assert Arrays.equals(Request.WIFI.frame(null), new byte[]{1,2,4,29,1,1,2,33,0});
        assert !Request.WIFI.accepts(1) && Request.POWER.accepts(1);
        assert !Request.AUTH.accepts(1) && !Request.POWER.accepts(2);
        rejects(() -> Request.AUTH.frame(new byte[13]));
        rejects(() -> Request.AUTH.frame(new byte[0]));
        var login = new Exchange(Request.AUTH, new byte[]{48, 49});
        byte[] payload = login.outgoing();
        assert Arrays.equals(payload, new byte[]{1,1,5,12,1,2,48,49,112,0});
        login.receive(new byte[]{4,71,4,12,1,2,0,15,0});
        assert login.takeAck() == null;
        login.written();
        assert Arrays.equals(payload, new byte[payload.length]);
        assert Arrays.equals(login.takeAck(), new byte[]{2,71,0,0,0});
        assert login.takeAck() == null && login.accepted();
        rejects(() -> login.receive(new byte[]{4,71,4,12,1,2,0}));
        var wifi = new Exchange(Request.WIFI, null);
        wifi.written();
        assert wifi.takeAck() == null;
        rejects(() -> wifi.receive(new byte[]{4}));
        rejects(() -> wifi.receive(new byte[]{5,7,4,29,1,1,0}));
        rejects(() -> wifi.receive(new byte[]{4,7,4,15,1,1,0}));
        rejects(() -> wifi.receive(new byte[]{4,7,4,29,1,2,0}));
        wifi.receive(new byte[]{4,7,4,29,1,1,1});
        assert wifi.takeAck() != null && !wifi.accepted();
        System.out.println("OM Bluetooth protocol checks passed");
    }

    private static void rejects(Runnable block) {
        try {
            block.run();
            throw new AssertionError("Invalid input accepted");
        } catch (IllegalArgumentException expected) { }
    }
}
