module top(
    input logic sys_clk,
    input logic sys_rst_n,
    input logic cross_request,
    output logic light_one,
    output logic light_two,
    output logic light_three,
    output logic pedestrian_crossing
);

   traffic_light_controller u_tlc (
	   .sys_clk(sys_clk),
	   .sys_rst_n(sys_rst_n),
	   .cross_request(cross_request),
	   .light_one(light_one),
	   .light_two(light_two),
	   .light_three(light_three),
	   .pedestrian_crossing(pedestrian_crossing)
	);

endmodule
