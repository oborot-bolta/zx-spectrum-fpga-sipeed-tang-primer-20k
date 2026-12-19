    initial begin
        $monitor("t=%0t st=%0d err=%0d dir=%b nxt=%b oe=%b stp=%b bus=%02h ps=%0d wn=%0d ser=%b",
                 $time, st, err, dir, nxt, oe_all, stp, bus, ps, wn, ser_active);
    end
