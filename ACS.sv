module ACS                              
(  input       path_0_valid,
   input       path_1_valid,
   input [1:0] path_0_bmc,             
   input [1:0] path_1_bmc,			
   input [7:0] path_0_pmc,				
   input [7:0] path_1_pmc,

   output logic        selection,
   output logic        valid_o,
   output      [7:0] path_cost);  

   wire  [7:0] path_cost_0;           
   wire  [7:0] path_cost_1;


   assign path_cost_0 = path_0_pmc + {6'b0, path_0_bmc};
   assign path_cost_1 = path_1_pmc + {6'b0, path_1_bmc};
   assign valid_o = path_0_valid | path_1_valid;


   always_comb begin
      if (!path_1_valid)
         selection = 1'b0;
      else if (!path_0_valid)
         selection = 1'b1;
      else
         selection = (path_cost_0 > path_cost_1) ? 1'b1 : 1'b0;
   end

   // add costs to the path based on seelcection
   assign path_cost = (!valid_o)  ? 8'd0 :(!selection) ? path_cost_0 : path_cost_1;

endmodule
