module traffic_light_controller #(
	MAX_CLK_D_COUNT = 100_000_000,
	RED_TIMER_LENGTH = 1,
	YELLOW_TIMER_LENGTH = 2,
	L1_TIMER_LENGTH = 8,
	L2_TIMER_LENGTH = 5,
	L3_TIMER_LENGTH = 5
    )(
    input logic sys_clk, 
    input logic sys_rst_n,
    input logic cross_request, 
    output logic[2:0] light_one,
    output logic[2:0] light_two,
    output logic[2:0] light_three,
    output logic[2:0] pedestrian_crossing
);
	
	logic [5:0] red_timer_counter, l1_g_timer_counter, l2_g_timer_counter, l3_g_timer_counter, y_timer_counter;

	logic sys_clk_div;
	
	// l1
	logic l1_g_timer_done, l1_g_timer_on;
	//l2
	logic l2_g_timer_done, l2_g_timer_on;
	//l3
	logic l3_g_timer_done, l3_g_timer_on;

	logic y_timer_on, y_timer_done;
	logic red_timer_on, red_timer_done;

	logic [2:0] l1, l2, l3;

	assign light_one = l1;
	assign light_two = l2;
	assign light_three = l3;

	clk_div #(.MAX_CLK_D_COUNT(MAX_CLK_D_COUNT)) u_clk_div (
		.clk(sys_clk),
		.rst_n(sys_rst_n),
		.div_clk(sys_clk_div)
		);

	typedef enum logic [1:0] {
		L1,
		L2,
		L3
	} light_t;
	light_t coming_from;

	typedef enum logic [3:0] {
		S_L1_G,
		S_L2_G,
		S_L3_G,
		S_L1_Y,
		S_L2_Y,
		S_L3_Y,
		S_ALL_RED
	} state_t;

	state_t state, next_state;

	// next state 
	always_ff @(posedge sys_clk_div) begin
		if (!sys_rst_n) state <= S_ALL_RED;
		else state <= next_state;
	end
	
	// next state logic
	always_comb 
	begin
		next_state = state;
		if (!sys_rst_n)
			next_state = S_L1_G;
		else begin
			case (state)
				S_L1_G: begin
					if (l1_g_timer_done)
						next_state = S_L1_Y;
				end
				S_L2_G: begin
					if (l2_g_timer_done)
						next_state = S_L2_Y;
				end
				S_L3_G: begin
					if (l3_g_timer_done)
						next_state = S_L3_Y;
				end
				S_L1_Y: begin
					if (y_timer_done)
						next_state = S_ALL_RED;
				end
				S_L2_Y: begin
					if (y_timer_done)
						next_state = S_ALL_RED;
				end
				S_L3_Y: begin
					if (y_timer_done)
						next_state = S_ALL_RED;
				end
				S_ALL_RED: begin
					if (coming_from == L1 && red_timer_done)
						next_state = S_L2_G;
					else if (coming_from == L2 && red_timer_done)
						next_state = S_L3_G;
					else if (coming_from == L3 && red_timer_done)
						next_state = S_L1_G;
				end
				default:
					next_state = S_ALL_RED;
			endcase
		end
	end

	always_ff @(posedge sys_clk)
	begin
		if (!sys_rst_n) 
			coming_from = L1;
		else if (next_state == S_L1_G || next_state == S_L1_Y)
			coming_from = L1;
		else if (next_state == S_L2_G || next_state == S_L2_Y)
			coming_from = L2;
		else if (next_state == S_L3_G || next_state == S_L3_Y)
			coming_from = L3;
	end

	// output logic
	always_comb begin
		case (state)
			S_L1_G: 
			begin
				l1_g_timer_on = 1;
				l2_g_timer_on = 0;
				l3_g_timer_on = 0;
				y_timer_on = 0;
				l1 = {1'b0,1'b1,1'b0}; // rgb
				l2 = {1'b1,1'b0,1'b0};
				l3 = {1'b1,1'b0,1'b0};
				red_timer_on = 0;	
			end
			S_L2_G:
			begin
				l2_g_timer_on = 1;
				l1_g_timer_on = 0;
				l3_g_timer_on = 0;
				y_timer_on = 0;
				l1 = {1'b1,1'b0,1'b0};
				l2 = {1'b0,1'b1,1'b0};
				l3 = {1'b1,1'b0,1'b0};
				red_timer_on = 0;	
			end
			S_L3_G:
			begin
				l3_g_timer_on = 1;
				l1_g_timer_on = 0;
				l2_g_timer_on = 0;
				y_timer_on = 0;
				l1 = {1'b1,1'b0,1'b0};
				l2 = {1'b1,1'b0,1'b0};
				l3 = {1'b1,1'b0,1'b0};
				red_timer_on = 0;	
			end
			S_L1_Y:
			begin
				l2_g_timer_on = 0;
				l1_g_timer_on = 0;
				l3_g_timer_on = 0;
				y_timer_on = 1;
				l1 = {1'b1,1'b1,1'b0};
				l2 = {1'b1,1'b0,1'b0};
				l3 = {1'b1,1'b0,1'b0};
				red_timer_on = 0;	
			end
			S_L2_Y:
			begin
				l2_g_timer_on = 0;
				l1_g_timer_on = 0;
				l3_g_timer_on = 0;
				y_timer_on = 1;
				l1 = {1'b1,1'b0,1'b0};
				l2 = {1'b1,1'b1,1'b0};
				l3 = {1'b1,1'b0,1'b0};
				red_timer_on = 0;	
			end
			S_L3_Y:
			begin
				red_timer_on = 0;	
				l2_g_timer_on = 0;
				l1_g_timer_on = 0;
				l3_g_timer_on = 0;
				y_timer_on = 1;
				l1 = {1'b1,1'b0,1'b0};
				l2 = {1'b1,1'b0,1'b0};
				l3 = {1'b1,1'b1,1'b0};
			end
			S_ALL_RED:
			begin
				red_timer_on = 1;
				l2_g_timer_on = 0;
				l1_g_timer_on = 0;
				l3_g_timer_on = 0;
				y_timer_on = 0;
				l1 = {1'b1,1'b0,1'b0};
				l2 = {1'b1,1'b0,1'b0};
				l3 = {1'b1,1'b0,1'b0};
			end
			default:
			begin
				red_timer_on = 0;
				l2_g_timer_on = 0;
				l1_g_timer_on = 0;
				l3_g_timer_on = 0;
				y_timer_on = 0;
				l1 = {1'b0,1'b0,1'b0};
				l2 = {1'b0,1'b0,1'b0};
				l3 = {1'b0,1'b0,1'b0};
			end
		endcase
	end

		
	// RED TIMER HANDLER
	always_ff @(posedge sys_clk_div)
	begin
		if (!sys_rst_n)
			red_timer_counter = '0;
		else if (red_timer_on)
			red_timer_counter = red_timer_counter + 1'b1;
		else
			red_timer_counter = '0;
	end
		
	always_comb
	begin
		if (!sys_rst_n)
			red_timer_done = 0;
		else if (red_timer_counter == RED_TIMER_LENGTH)
			red_timer_done = 1;
		else
			red_timer_done = 0;
	end

	// L1 G TIMER HANDLER
	always_ff @(posedge sys_clk_div)
	begin
		if (!sys_rst_n)
			l1_g_timer_counter = '0;
		else if (l1_g_timer_on)
			l1_g_timer_counter = l1_g_timer_counter + 1'b1;
		else
			l1_g_timer_counter = '0;
	end
		
	always_comb
	begin
		if (!sys_rst_n)
			l1_g_timer_done = 0;
		else if (l1_g_timer_counter == L1_TIMER_LENGTH)
			l1_g_timer_done = 1;
		else
			l1_g_timer_done = 0;
	end

	// L2 G TIMER HANDLER
	always_ff @(posedge sys_clk_div)
	begin
		if (!sys_rst_n)
			l2_g_timer_counter = '0;
		else if (l2_g_timer_on)
			l2_g_timer_counter = l2_g_timer_counter + 1'b1;
		else
			l2_g_timer_counter = '0;
	end
		
	always_comb
	begin
		if (!sys_rst_n)
			l2_g_timer_done = 0;
		else if (l2_g_timer_counter == L2_TIMER_LENGTH)
			l2_g_timer_done = 1;
		else
			l2_g_timer_done = 0;
	end

	// L3 G TIMER HANDLER
	always_ff @(posedge sys_clk_div)
	begin
		if (!sys_rst_n)
			l3_g_timer_counter = '0;
		else if (l3_g_timer_on)
			l3_g_timer_counter = l3_g_timer_counter + 1'b1;
		else
			l3_g_timer_counter = '0;
	end
		
	always_comb
	begin
		if (!sys_rst_n)
			l3_g_timer_done = 0;
		else if (l3_g_timer_counter == L3_TIMER_LENGTH)
			l3_g_timer_done = 1;
		else
			l3_g_timer_done = 0;
	end

	// Yellow timer handler
	always_ff @(posedge sys_clk_div)
	begin
		if (!sys_rst_n)
			y_timer_counter = '0;
		else if (y_timer_on)
			y_timer_counter = y_timer_counter + 1'b1;
		else
			y_timer_counter = '0;
	end

	always_comb
	begin
		if (!sys_rst_n)
			y_timer_done = 0;
		else if (y_timer_counter == YELLOW_TIMER_LENGTH)
			y_timer_done = 1;
		else
			y_timer_done = 0;
	end
endmodule	

module clk_div #(
	MAX_CLK_D_COUNT = 100_000_000
    )(
    input logic clk,
    input logic rst_n,
    output logic div_clk
);
    logic [$clog2(MAX_CLK_D_COUNT)-1:0] clk_d_count;

    // clock divider, 100 MHz to 1Hz
    always_ff @(posedge clk) begin
	    if (!rst_n) begin
		clk_d_count <= '0;
		div_clk <= '0;
	end
	else begin
		if (clk_d_count == (MAX_CLK_D_COUNT / 2) - 1)
		begin
			clk_d_count <= '0;
			div_clk <= ~div_clk;
		end
		else
			clk_d_count <= clk_d_count + 1'b1;

	end
    end	

endmodule
