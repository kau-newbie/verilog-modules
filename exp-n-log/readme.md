# exp & log_2X

## exp

- signed 입력
- 단, x는 (-inf,0]이다.
> 이렇게 해야 e^x가 (0,1]값으로 나온다.
- 근사값이 나온다.
- combinational logic이다.

## log_2X ($\log_2{X}$)

- Unsigned를 가정함.
- sequential logic 구현.
- 입력은 U1.n ( `[1,2)`를 가정한다.)
- output이자 중간 계산 저장 레지스터는 하나로 간소화했다.

예시 - log_4X

```verilog

module KAU_DSD(

	//////////// CLOCK //////////
	input 		          		ADC_CLK_10,
	input 		          		MAX10_CLK1_50,
	input 		          		MAX10_CLK2_50,

	//////////// SEG7 //////////
	output		     [7:0]		HEX0,
	output		     [7:0]		HEX1,
	output		     [7:0]		HEX2,
	output		     [7:0]		HEX3,
	output		     [7:0]		HEX4,
	output		     [7:0]		HEX5,

	//////////// KEY //////////
	input 		     [1:0]		KEY,

	//////////// LED //////////
	output		     [9:0]		LEDR,

	//////////// SW //////////
	input 		     [9:0]		SW
);

//=======================================================
wire [7:0] fin_x = (SW[7:0] >= 8'b00_100_000) ? SW[7:0]>>1 :SW[7:0] ;
wire [47:0]fin_bridge = (SW[7:0]>=2) ? bridge_doubled : bridge_0;


wire [47:0]bridge_0; // decoder는 binary를 받는다. 얘는 log_2(X+1)
wire [47:0]bridge_doubled; // 얘는 log_2(X)

log2_x #(
    .i_n_frac(4),
    .o_n_frac(3)
)log2_u0(
    .x({1'b1,fin_x[3:0]}),// 정수부 1 추가 후, i_n_frac만큼 fraction.
    .clk(MAX10_CLK1_50),
    .rstb(KEY[1]),
    .o(bridge_0[9:0])
);

assign bridge_doubled = bridge_0 << 1;

decoder_seg7_dec #(
    .i_n_frac(3),
    .i_n_int(5) // it contains sign bit. (sign bit + integer bits)
)dec_deci_u(
    .i_frac(fin_bridge[9:7]),
    .i_int({1'b0,fin_bridge[14:10]}), // msb = sign, 나머지 = 절댓값(unsigned)
    .o({HEX5,HEX4,HEX3,HEX2,HEX1,HEX0}) // 8x6=48
);

endmodule


```

아래는 FSM, schema이다.

![Moore Machine FSM](./imgs/log2x_fsm.drawio.png)

![schema]()

