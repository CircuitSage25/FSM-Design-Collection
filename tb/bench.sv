`timescale 1ns/1ps
module bench;

    reg clk=0,rst,bit_in;
    reg [1:0] coin;
    wire mealy,moore,vend,change;
    wire [2:0] ns,ew;
    wire [1:0] credit;
    controllers dut(.*);
    integer i,j,cycles=0,age=0,balance=0,hits=0,sales=0,refunds=0;
    reg [2:0] history=0;
    reg hit,sell,refund;
    reg [5:0] lamps;
    reg [11:0] seen=0;
    task automatic step(input reset_in,bit_value,input [1:0] payment);
        begin
            rst=reset_in; bit_in=bit_value; coin=payment;
            history=rst ? 3'b0 : {history[1:0],bit_in};
            hit=(history==3'b101);
            #4;
            assert(mealy===hit) else $fatal(1,"Mealy before edge %d",cycles);
            #1 clk=1;
            if(rst) begin
                balance=0;
                age=0;
            end else begin
                seen[4*(balance/5)+int'(coin)]=1;
                if(coin==1) balance=balance+5;
                if(coin==2) balance=balance+10;
                age=age+1;
            end
            sell=balance>=15;
            refund=balance>15;
            if(sell) balance=0;
            case(age%10)
                1,2,3: lamps=6'b001100;
                4: lamps=6'b010100;
                6,7,8: lamps=6'b100001;
                9: lamps=6'b100010;
                default: lamps=6'b100100;
            endcase
            #1;
            assert(moore===hit) else $fatal(1,"Moore after edge %d",cycles);
            assert({ns,ew}===lamps && !(ns[0] && ew[0]))
                else $fatal(1,"traffic phase %d",age%10);
            assert({vend,change}==={sell,refund} && (5*int'(credit))===balance)
                else $fatal(1,"vending cycle %d",cycles);
            if(hit) hits=hits+1;
            if(sell) sales=sales+1;
            if(refund) refunds=refunds+1;
            cycles=cycles+1;
            #4 clk=0;
        end
    endtask
    initial begin
        `ifndef VERILATOR
        $dumpfile("build/trace.vcd");
        $dumpvars(0,bench);
`endif
        step(1,0,0);
        for(i=0;i<30;i=i+1) step(0,~i[0],(i%3==2) ? 1 : 2);
        // Three consecutive fives exercise the 5 + 5 credit transition.
        step(1,0,0);
        repeat(3) step(0,0,1);
        // All eight-bit histories, with a reset between independent streams.
        for(i=0;i<256;i=i+1) begin
            step(1,1,2);
            for(j=7;j>=0;j=j-1) step(0,i[j],i[1:0] ^ j[1:0]);
        end
        assert(seen==12'hfff && hits==206 && sales>0 && refunds>0)
            else $fatal(1,"coverage=%h matches=%d",seen,hits);
        $display("PASS %0d cycles | %0d matches | %0d sales | %0d change | 12 credit/coin pairs",cycles,hits,sales,refunds);
        $finish;
    end

endmodule
