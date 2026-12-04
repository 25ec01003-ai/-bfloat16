module bfloat16(
    input [15:0] a, 
    input [15:0] b, 
    input op, 
    output reg [15:0] result 
);

    // declaration of wres
    wire [7:0] exponent_a = a[14:7];
    wire [7:0] exponent_b = b[14:7];

    wire sign_b = b[15] ^ op;
    wire sign_a = a[15];
    //NaN points
    wire a_NaN = (exponent_a == 8'hFF) && (a[6:0] != 0);
    wire b_NaN = (exponent_b == 8'hFF) && (b[6:0] != 0);
    //INF ponits
    wire a_INF = (exponent_a == 8'hFF) && (a[6:0] == 0);
    wire b_INF = (exponent_b == 8'hFF) && (b[6:0] == 0);
    //Zeros
    wire a_zero = (exponent_a == 0);
    wire b_zero = (exponent_b == 0);
    //subnormal cases forced to zeros
    wire [9:0] mantissa_a = (a_zero) ? 10'd0 : {1'b1, a[6:0], 2'b00};
    wire [9:0] mantissa_b = (b_zero) ? 10'd0 : {1'b1, b[6:0], 2'b00};

    //comparing ******
    wire a_gre_b = (exponent_a > exponent_b) || ((exponent_a == exponent_b) && (mantissa_a >= mantissa_b));

    wire [7:0] exponent_large = a_gre_b ? exponent_a : exponent_b;
    wire [7:0] exponent_small = a_gre_b ? exponent_b : exponent_a;

    wire [9:0] mantissa_large = a_gre_b ? mantissa_a : mantissa_b;
    wire [9:0] mantissa_small = a_gre_b ? mantissa_b : mantissa_a;

    wire sign_large = a_gre_b ? sign_a : sign_b;
    wire sign_small = a_gre_b ? sign_b : sign_a;
    //************
    // Exponential Alignment
    wire [7:0] exponent_diff = exponent_large - exponent_small;

    wire [9:0] mantissa_shifted = mantissa_small >> exponent_diff;
    //extra bit for carry bit 
    reg [10:0] mantissa_sum;

    always @(*) begin
        if (sign_large == sign_small)               //addition
            mantissa_sum = {1'b0, mantissa_large} + {1'b0, mantissa_shifted};
        else                                        //subtraction
            mantissa_sum = {1'b0, mantissa_large} - {1'b0, mantissa_shifted};
    end

    //Normalization
    reg [9:0] mantissa_norm;
    reg [8:0] exponent_norm;
    
    integer i;

    always @(*) begin
        result = 16'h0000;

        mantissa_norm = mantissa_sum[9:0];
        exponent_norm = {1'b0, exponent_large}; //extra bit for carry

        if (a_NaN || b_NaN) begin          //operation with NaN gives NaN
            result = 16'h7FC0;
        end
        
        else if (a_INF && b_INF) begin        
                 if (sign_a != sign_b)          // INF-INF = NaN
                     result = 16'h7FC0;     
                 else
                      result = {sign_a, 8'hFF, 7'b0000000};  // INF
        end

        // anyone is INF ******
        else if (a_INF) begin
            result = {sign_a, 8'hFF, 7'b0000000};
        end

        else if (b_INF) begin
            result = {sign_b, 8'hFF, 7'b0000000};
        end
        // ********* sum is INF

        else if (a_zero && b_zero) begin
                if(sign_a != sign_b) result = 16'h0000;    // 0 - 0 = 0;
                else result = {sign_a, 8'h00, 7'b0000000}; // -0 or +0
        end

        //dealing with zero cases
        else if (a_zero) begin
            result = {sign_b, b[14:0]};
        end

        else if (b_zero) begin
            result = a;
        end

        else if (mantissa_sum == 11'd0) begin  //if sum is zero then result is zero
            result = 16'h0000;
        end

        else begin

            // right alignment
            if (mantissa_sum[10]) begin

                mantissa_norm = mantissa_sum[10:1];
                exponent_norm = {1'b0, exponent_large} + 9'b000000001;
            end

            // left alignment
            else begin
                for (i = 0; i < 10; i = i + 1) begin
                    if (mantissa_norm[9] == 0 && exponent_norm > 0) begin
                        mantissa_norm = mantissa_norm << 1;
                        exponent_norm = exponent_norm - 9'b000000001;
                    end
                end
            end

            if (exponent_norm >= 9'd255) begin          //overflow cases
                result = {sign_large, 8'hFF, 7'b0000000};
            end

            else if (exponent_norm == 0 || mantissa_norm[9] == 0) begin     //underflow cases
                result = 16'h0000;
            end

            // packing
            else begin
                result = {
                    sign_large,
                    exponent_norm[7:0],
                    mantissa_norm[8:2]
                };
            end
        end

    end

endmodule
