// 7-segment dec display (decimal version)
module decoder_seg7_dec #(
    parameter i_n_frac = 3,
    parameter i_n_int = 7 // it contains sign bit. (sign bit + integer bits)
)(
    input wire [i_n_frac-1:0]i_frac,
    input wire [i_n_int-1:0]i_int, // msb = sign, 나머지 = 절댓값(unsigned)
    output wire [47:0]o // 8x6=48
);

// 소수부: .k/2^n = k*5^n/10^n 이므로 n비트 소수는 10진수 n자리로 정확히 떨어진다.
// 예) n=3: .010(2) = 2/8 = 2*125/1000 = .250
localparam P5 = 5**i_n_frac;
localparam max_int = {1'b1, {(i_n_int-1){1'b0}}}; //max +1
localparam n_integer_deci = (max_int >= 100_000) ? 6 : (max_int >= 10_000) ? 5 :
                            (max_int >= 1_000) ? 4 : (max_int >= 100) ? 3 :
                            (max_int >= 10) ? 2 : 1 ;
localparam total = i_n_frac + n_integer_deci;
localparam n_disp = 5; // DELITE-10 has 6 displays.

wire [31:0] frac_val = i_frac * P5;       // 0 ~ 10^n - 1
wire [31:0] int_val = i_int[i_n_int-2:0]; // msb(sign) 제외한 절댓값

genvar i;
generate
    for(i=0; i < 6; i=i+1)begin: seg_blk
        if(i < i_n_frac)begin: frac_digit
            // 소수부 자리: i=0 이 가장 오른쪽 자리.
            wire [31:0] q = (frac_val / (10**i)) % 10; // 위에서 k*5^n은 했으니 여기서 (1/10)^n.
            seg7 s (
                .d(q[3:0]),
                .point(1'b0),
                .hex(o[8*i+7:8*i])
            );
        end
        else if(i < total)begin: int_digit
            wire [31:0] q = (int_val / (10**(i-i_n_frac))) % 10;
            seg7 s (
                .d(q[3:0]),
                .point(i==i_n_frac), // 소수 위 첫 자리에서 끝에 . 을 찍어야함.
                .hex(o[8*i+7:8*i])
            );
        end
        else if(i==n_disp)begin: sign_digit
            assign o[8*i+7:8*i] = (i_int[i_n_int-1]==1'b1) ? 8'b10111111 : 8'hff;
        end
        else begin: seg_blk_no_use
            assign o[8*i+7:8*i] = 8'hff;
        end
    end
endgenerate
endmodule


module seg7(
    input  wire [3:0] d,
    input  wire point,
    output wire  [7:0] hex      // hex[6:0] = segment 6..0 hex[7] is a point '.'
);

reg [6:0]hex_;
assign hex = point? {1'b0,hex_} : {1'b1,hex_};

always @(*) begin
    case (d)
        4'h0: hex_ = 7'b1000000;
        4'h1: hex_ = 7'b1111001;
        4'h2: hex_ = 7'b0100100;
        4'h3: hex_ = 7'b0110000;
        4'h4: hex_ = 7'b0011001;
        4'h5: hex_ = 7'b0010010;
        4'h6: hex_ = 7'b0000010;
        4'h7: hex_ = 7'b1111000;
        4'h8: hex_ = 7'b0000000;
        4'h9: hex_ = 7'b0010000;
        4'hA: hex_ = 7'b0001000; 
        4'hB: hex_ = 7'b0000011;   
        4'hC: hex_ = 7'b1000110;
        4'hD: hex_ = 7'b0100001;   
        4'hE: hex_ = 7'b0000110;
        4'hF: hex_ = 7'b0001110;
        default: hex_ = 7'b1111111;
    endcase
end

endmodule