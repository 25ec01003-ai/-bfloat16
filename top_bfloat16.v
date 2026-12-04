module top_bfloat16(
    input clk,rst, 
    input [15:0] sw, 
    output [15:0] led
);

    //Inputs
    reg [15:0] a_out = 16'h0000;  
    reg [15:0] b_out = 16'h0000;
    reg op = 1'b0;
    //Outputs
    wire [15:0] result;
    wire [15:0] data;

    //assigning inputs to FPGA board switches 
    assign data = {sw[13] ,sw[12:5] ,sw[4:0] ,2'b00};

    //behavourial model
    always @(posedge clk , posedge rst) begin
        if(rst) begin       //reset state 
            a_out <=16'h0000;
            b_out <=16'h0000;
            op    <=1'b0;
        end
        else begin 
            case (sw[15:14])
                2'b00: a_out <= data;           // 00 for a input
                2'b01: b_out <= data;           // 01 for b inpiut
                2'b10: op    <= sw[0];          // 10 for op input 
                2'b11: ;                        // hold case
            endcase
        end
    end

    bfloat16 uut(.a(a_out) ,.b(b_out) ,.op(op) ,.result(result) );      //Instantiation

    assign led = result;            //assigning result to leds 

endmodule
