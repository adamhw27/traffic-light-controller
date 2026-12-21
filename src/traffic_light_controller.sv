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

	// next state 
	always_ff @(posedge sys_clk) begin
		if (!sys_rst_n) state <= S_ALL_RED;
		else state <= next_state;
	end
	
	// next state logic
	always_comb begin
		next_state = state;
		if (!sys_rst_n) next_state = S_L1_G;
		else begin
			if (l1_timer_up)
				next_state <= S_L1_Y;
			else if (l2_timer_up)
				next_state <= S_L2_Y;
			else if (l3_timer_up)
				next_state <= S_L3_Y;
			else if (l1_yellow_up)
				next_state <= S_ALL_RED;
			else if (l2_yellow_up)
				next_state <= S_ALL_RED;
			else if (l3_yellow_up)
				next_state <= S_ALL_RED;
			else if (state == S_ALL_RED && coming_from == L1)
				next_state <= S_L2_G;
			else if (state == S_ALL_RED && coming_from == L2)
				next_state <= S_L3_G;
			else if (state == S_ALL_RED && coming_from == L3)
				next_state <= S_L1_G;
		end
	end

	// output logic
	always_comb begin
		case (state)
			S_L1_G: 

		endcase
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
