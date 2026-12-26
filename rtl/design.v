`timescale 1ns/1ps

module detect101(input clk,rst,bit_in,output mealy,moore);
    localparam IDLE=2'd0, ONE=2'd1, TEN=2'd2, MATCH=2'd3;
    reg [1:0] m,q;
    assign mealy = !rst && m==TEN && bit_in;
    assign moore = q==MATCH;
    always @(posedge clk) begin
        if (rst) begin
            m <= IDLE;
            q <= IDLE;
        end else begin
            case(m)
                IDLE: m <= bit_in ? ONE : IDLE;
                ONE:  m <= bit_in ? ONE : TEN;
                TEN:  m <= bit_in ? ONE : IDLE;
                default: m <= IDLE;
            endcase
            case(q)
                IDLE: q <= bit_in ? ONE : IDLE;
                ONE:  q <= bit_in ? ONE : TEN;
                TEN:  q <= bit_in ? MATCH : IDLE;
                MATCH:q <= bit_in ? ONE : TEN; // Preserve trailing 1.
                default: q <= IDLE;
            endcase
        end
    end
endmodule

module junction(input clk,rst,output reg [2:0] ns,ew);
    localparam RED=3'b100, AMBER=3'b010, GREEN=3'b001;
    localparam START=0, NS_GO=1, NS_WARN=2, CLEAR=3, EW_GO=4, EW_WARN=5;
    reg [2:0] state;
    reg [1:0] ticks;
    always @(posedge clk) begin
        if(rst) begin
            state <= START;
            ticks <= 0;
        end else begin
            ticks <= 0;
            case(state)
                START: state <= NS_GO;
                NS_GO,EW_GO:
                    if(ticks==2) state <= (state==NS_GO) ? NS_WARN : EW_WARN;
                    else ticks <= ticks + 1'b1;
                NS_WARN: state <= CLEAR;
                CLEAR: state <= EW_GO;
                EW_WARN: state <= START;
                default: state <= START;
            endcase
        end
    end
    always @* begin
        ns=RED;
        ew=RED;
        case(state)
            NS_GO: ns=GREEN;
            NS_WARN: ns=AMBER;
            EW_GO: ew=GREEN;
            EW_WARN: ew=AMBER;
            default: begin ns=RED; ew=RED; end
        endcase
    end
endmodule

module vending(input clk,rst,input [1:0] coin,output reg [1:0] credit,
               output reg vend,change);
    // Units of five. Coin code 3 is invalid. Price is three units.
    wire [2:0] total = {1'b0,credit} + ((coin==3) ? 3'b0 : {1'b0,coin});
    always @(posedge clk) begin
        if(rst) begin
            credit <= 0;
            vend <= 0;
            change <= 0;
        end else begin
            vend <= total>=3;
            change <= total==4;
            credit <= (total>=3) ? 2'b0 : total[1:0];
        end
    end
endmodule

module controllers(input clk,rst,bit_in,input [1:0] coin,
                   output mealy,moore,output [2:0] ns,ew,
                   output [1:0] credit,output vend,change);
    detect101 seq(clk,rst,bit_in,mealy,moore);
    junction road(clk,rst,ns,ew);
    vending sale(clk,rst,coin,credit,vend,change);
endmodule
