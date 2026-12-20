module traffic_light_controller #(
	MAX_CLK_D_COUNT = 100_000_000
    )(
    input logic sys_clk, 
    input logic sys_rst_n,
    input logic cross_request, 
    output logic[2:0] light_one,
    output logic[2:0] light_two,
    output logic[2:0] light_three,
    output logic[2:0] pedestrian_crossing
);
	
	logic sys_clk_div;

	clk_div #(.MAX_CLK_D_COUNT(MAX_CLK_D_COUNT)) u_clk_div (
		.clk(sys_clk),
		.div_clk(sys_clk_div)
		);

	typedef enum logic [1:0] {
		LIGHT_RED,
		LIGHT_YELLOW,
		LIGHT_GREEN
	} light_t;

	typedef enum logic [3:0] {
		S_L1_G,
		S_L2_G,
		S_L3_G,
		S_L1_Y,
		S_L2_Y,
		S_L3_Y,
		S_ALL_RED,
	} state_t;

	state_t state, next_state;


	
endmodule	

module clk_div #(
	MAX_CLK_D_COUNT = 100_000_000
    )(
    input logic clk,
    output logic div_clk
);
    logic [$clog2(MAX_CLK_D_COUNT)-1:0] clk_d_count;

    // clock divider, 100 MHz to 1Hz
    always_ff @(posedge sys_clk) begin
	if (!sys_rst_n)
		clk_d_count <= '0;
		div_clk <= '0;
	else begin
		if (clk_d_count == (MAX_CLK_D_COUNT / 2) - 1)
			clk_d_count <= '0;
			div_clk <= ~div_clk;
		else
			clk_d_count <= clk_d_count + 1'b1;
	end
    end	


endmodule
