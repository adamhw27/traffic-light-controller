module traffic_light_controller #(
	MAX_CLK_D_COUNT = 100_000_000
    )(
    input logic sys_clk, 
    input logic sys_rst_n,
    input logic cross_request, 
    output logic light_one,
    output logic light_two,
    output logic light_three,
    output logic pedestrian_crossing
);


    logic [$clog2(MAX_CLK_D_COUNT)-1:0] clk_d_count;

    // clock divider, 100 MHz to 1Hz
    always_ff @(posedge sys_clk) begin
	if (!sys_rst_n)
		clk_d_count <= '0;
	else begin
		if (clk_d_count == MAX_CLK_D_COUNT)
			clk_d_count <= '0;
		else
			clk_d_count <= clk_d_count + 1'b1;
	end
    end
	
	
	
	
endmodule	
