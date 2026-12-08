module log2_x #(
    parameter i_n_frac=5, // input fraction bits.
    parameter o_n_frac=10
)(
    input wire [i_n_frac:0]x, // because msb of x is 1'b1(integer part) 
    input wire clk,
    input wire rstb,
    output wire [o_n_frac-1:0]o
);

localparam IDLE=2'b00, SQR=2'b01, SHL=2'b10, RES=2'b11;

wire [i_n_frac-1:0] sh_o_tmp;
reg [i_n_frac + o_n_frac:0] o_tmp; // +1 bit 
wire [i_n_frac-1:0] o_bridge;

wire [2*i_n_frac-1:0] sqrer;


reg [1:0] next_state;
reg [1:0] curr_state;
reg en;

assign sh_o_tmp = o_tmp >> 1;

// combinational logic
assign o = (en)? o_tmp[o_n_frac+i_n_frac : i_n_frac+1] : {i_n_frac{1'b0}}; // +1 bit 

assign o_bridge = (o_tmp[i_n_frac]==1'b0) ? o_tmp[i_n_frac-1:0] : sh_o_tmp[i_n_frac-1:0]; //o_tmp[i_n_frac] is cmp bit.
assign sqrer = o_bridge * o_bridge;
// FSM
reg [31:0] i;
always@(*)begin
    en=1'b0;
    case(curr_state)
        IDLE:begin 
            en=1'b0;
            next_state = SQR;
        end
        SQR:begin
            next_state = SHL;
        end
        SHL:begin
            if(i==o_n_frac-1) next_state = RES;
            else next_state = SQR;en=1'b0;
        end
        RES:begin
            en=1'b1;
            next_state = RES;
        end
        default:begin
            en=1'b0;
            next_state = RES;
        end 
    endcase
end

// sequential logic
always@(posedge clk)begin
    if(~rstb) begin
        curr_state <=IDLE;
    end
    else begin
        curr_state <= next_state;
    end
end
// output o
always@(posedge clk)begin
    o_tmp <={i_n_frac+o_n_frac{1'b0}};
    if(curr_state==IDLE)begin
        i<=0;
        o_tmp <={{o_n_frac{1'b0}} ,1'b0,x};
    end
    else if(curr_state==SQR)begin
        o_tmp <={o_tmp[o_n_frac+i_n_frac : i_n_frac+1], sqrer[2*i_n_frac-1:i_n_frac-1]}; // +1bit
    end
    else if(curr_state==SHL)begin
        i<=i+1;
        o_tmp <= {o_tmp[o_n_frac+i_n_frac-1 : i_n_frac], o_tmp[i_n_frac:0] };
    end
    else if(curr_state==RES)begin
        o_tmp <= o_tmp;
    end
end
endmodule