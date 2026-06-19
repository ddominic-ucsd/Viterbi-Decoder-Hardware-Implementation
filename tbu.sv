module tbu
(
   input       clk,
   input       rst,
   input       enable,
   input       selection,
   input [7:0] d_in_0,
   input [7:0] d_in_1,
   output logic  d_o,
   output logic  wr_en);

   logic         d_o_reg;
   logic         wr_en_reg;
   
   logic   [2:0] pstate;
   logic   [2:0] next_state;

   logic         selection_buf;

   always @(posedge clk)    begin
      selection_buf  <= selection;
      wr_en          <= wr_en_reg;
      d_o            <= d_o_reg;
   end

   always @(posedge clk, negedge rst) begin
      if (!rst)
         pstate <= 3'd0;
      else if (enable && selection_buf && !selection)
         pstate <= next_state;
      else if (enable)
         pstate <= next_state;
     
   end


   always_comb begin
      wr_en_reg = selection;
      d_o_reg   = selection ? d_in_1[pstate] : 1'b0;

      begin
         logic din_sel;
         din_sel = selection ? d_in_1[pstate] : d_in_0[pstate];
         case (pstate)
            3'd0: next_state = din_sel ? 3'd1 : 3'd0;
            3'd1: next_state = din_sel ? 3'd2 : 3'd3;
            3'd2: next_state = din_sel ? 3'd5 : 3'd4;
            3'd3: next_state = din_sel ? 3'd6 : 3'd7;
            3'd4: next_state = din_sel ? 3'd0 : 3'd1;
            3'd5: next_state = din_sel ? 3'd3 : 3'd2;
            3'd6: next_state = din_sel ? 3'd4 : 3'd5;
            3'd7: next_state = din_sel ? 3'd7 : 3'd6;
            default: next_state = 3'd0;
         endcase
      end
   end

endmodule
