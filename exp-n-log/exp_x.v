module exp_x #( // input x is (-inf,0]
    parameter i_n_frac = 5,
    parameter i_n = 10,
    parameter o_n_frac = 3,
    parameter o_n = 6
)(
    input wire signed [i_n-1:0]x,
    output wire [o_n-o_n_frac-1:0]o_int,
    output wire [o_n_frac-1:0]o_frac
);

//combinational logic
wire [i_n_frac+4:0]     f_add_1;      // 1 + F, 정수 1비트 + 소수 i_n_frac+4비트
wire signed [i_n+3:0]   xs;        // x/16 즉 x >>4 계산을 위해 뒤로 4자리를 만들어둠.
wire signed [i_n+4:0]   xlog_2e;
wire [i_n-i_n_frac:0]   abs_i;
wire [o_n-1:0] o_;

assign xs      = {x, 4'b0};                        // 소수 i_n_frac+4비트
assign xlog_2e = xs + (xs>>>1) - (xs>>>4);
assign abs_i   = ~(xlog_2e[i_n+4 : i_n_frac+4] - 1); // I -> |I|를 위해 -1후 ~
assign f_add_1 = {1'b1, xlog_2e[i_n_frac+3:0]}; // 정수자리에(소숫점 바로 윗자리) +1

wire flag_gt;
assign flag_gt =  (i_n_frac+4 >= o_n_frac) ? 1'b1: 1'b0;
assign o_      = (i_n_frac+4 >= o_n_frac)? (f_add_1 >> (i_n_frac+4-o_n_frac)) >> abs_i :
                                           (f_add_1 << (o_n_frac - (i_n_frac+4))) >> abs_i; // 1+F >> |I| = e^x
assign o_int = o_[o_n-1:o_n_frac];
assign o_frac = o_[o_n_frac-1:0];

endmodule