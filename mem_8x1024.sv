// 8-bit wide x 1024 deep trellis memory
module mem (
   input                  clk,
   input                  wr,       // write enable
   input         [9:0]    addr,
   input         [7:0]    d_i,      // data in (8-bit)
   output logic  [7:0]    d_o);     // data out

   logic [7:0] mem [1024];

   always @ (posedge clk) begin
      if (wr)
         mem[addr] <= d_i;
      d_o <= mem[addr];
   end

endmodule

// 1-bit wide x 1024 deep display memory
module mem_disp (
   input                  clk,
   input                  wr,       // write enable
   input         [9:0]    addr,
   input                  d_i,      // data in (1-bit)
   output logic           d_o);     // data out

   logic mem [1024];

   always @ (posedge clk) begin
      if (wr)
         mem[addr] <= d_i;
      d_o <= mem[addr];
   end

endmodule
