module top_bfloat16(input clk,rst, input [15:0] sw, output [15:0] led);

    reg [15:0] a_out = 16'h0000;
    reg [15:0] b_out = 16'h0000;
    reg op = 1'b0;

    wire [15:0] result;
    wire [15:0] data;

    assign data = {sw[13] ,sw[12:5] ,sw[4:0] ,2'b00};

    always @(posedge clk , posedge rst) begin
        if(rst) begin
            a_out <=16'h0000;
            b_out <=16'h0000;
            op    <=1'b0;
        end
        else begin 
            case (sw[15:14])
                2'b00: a_out <= data;
                2'b01: b_out <= data;
                2'b10: op    <= sw[0];
                2'b11: ;
            endcase
        end
    end

    bfloat16 uut(.a(a_out) ,.b(b_out) ,.op(op) ,.result(result) );

    assign led = result;

endmodule
