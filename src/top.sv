module top(
    input logic sys_clk,
    input logic sys_rst_n,
    input logic cross_request,
    output logic light_one,
    output logic light_two,
    output logic light_three,
    output logic pedestrian_crossing
);

	logic [2:0] light_one_full, light_two_full, light_three_full, pedestrian_crossing_full;

	traffic_light_controller u_tlc (
		.sys_clk(sys_clk),
		.sys_rst_n(sys_rst_n),
		.cross_request(cross_request),
	   	.light_one(light_one_full),
	   	.light_two(light_two_full),
	   	.light_three(light_three_full),
	   	.pedestrian_crossing(pedestrian_crossing_full)
	);
	
	pwm #(
		.STRENGTH(50) // out of 100
	) u_pwm (
		.sys_clk(sys_clk),
		.sys_rst_n(sys_rst_n),
		.s1(light_one_full),
		.s2(light_two_full),
		.s3(light_three_full),
		.s4(pedestrian_crossing_full),
		.s1_o(light_one),
		.s2_o(light_two),
		.s3_o(light_three),
		.s4_o(pedestrian_crossing)
	);
		
endmodule

module pwm #(
	STRENGTH = 50
)(
	input logic sys_clk,
	input logic sys_rst_n,
	input logic [2:0] s1,
	input logic [2:0] s2,	
	input logic [2:0] s3,	
	input logic [2:0] s4,
	output logic [2:0] s1_o,
	output logic [2:0] s2_o,
	output logic [2:0] s3_o,
	output logic [2:0] s4_o
);
	localparam MAX = 100;

	// need to get a counter to count to 100
	//
	
	logic [6:0] pwm_counter;
	logic on;
	
	always_ff @(posedge sys_clk)
	begin
		if (!sys_rst_n)
			pwm_counter <= '0;
		else 
		begin
			if (pwm_counter == MAX - 1)
				pwm_counter <= '0;
			else
				pwm_counter <= pwm_counter + 1'b1;
		end
	end

	always_ff @(posedge sys_clk)
	begin
		if (!sys_rst_n)
			on <= 1;
		else begin
			if (pwm_counter == MAX - 1)
				on <= 1;
			if (pwm_counter == STRENGTH - 1)
				on <= 0;
		end
	end
	
	assign s1_o = s1 & {3{on}};
	assign s2_o = s2 & {3{on}};
	assign s3_o = s3 & {3{on}};
	assign s4_o = s4 & {3{on}};

endmodule
