`timescale 1ns/1ns

module tb_traffic_clk_div();


   logic sys_clk, sys_rst_n, cross_request;
   logic [2:0] light_one, light_two, light_three, pedestrian_crossing;


   traffic_light_controller #(
	   .MAX_CLK_D_COUNT(100)
	   ) dut (
	   .sys_clk(sys_clk),
	   .sys_rst_n(sys_rst_n),
	   .cross_request(cross_request),
	   .light_one(light_one),
	   .light_two(light_two),
	   .light_three(light_three),
	   .pedestrian_crossing(pedestrian_crossing)
	);

     // clock gen
    initial begin
	    sys_clk = 0;
	    forever  #5 sys_clk = ~sys_clk;
    end

    initial begin
	    $dumpfile("dump.vcd");
	    $dumpvars;
	    sys_rst_n = 0;
	    repeat(10) @(posedge sys_clk);
	    sys_rst_n = 1;

	    repeat(100000) @(posedge sys_clk);

	    $finish;
    end

endmodule	

    
