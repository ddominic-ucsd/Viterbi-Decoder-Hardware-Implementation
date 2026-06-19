module decoder
(
   input             clk,
   input             rst,
   input             enable,
   input [1:0]       d_in,
   output logic      d_out);

// BMC module outputs (8 BMCs x 2 paths x 2-bit each)
   wire  [1:0] bmc0_path_0_bmc, bmc0_path_1_bmc;
   wire  [1:0] bmc1_path_0_bmc, bmc1_path_1_bmc;
   wire  [1:0] bmc2_path_0_bmc, bmc2_path_1_bmc;
   wire  [1:0] bmc3_path_0_bmc, bmc3_path_1_bmc;
   wire  [1:0] bmc4_path_0_bmc, bmc4_path_1_bmc;
   wire  [1:0] bmc5_path_0_bmc, bmc5_path_1_bmc;
   wire  [1:0] bmc6_path_0_bmc, bmc6_path_1_bmc;
   wire  [1:0] bmc7_path_0_bmc, bmc7_path_1_bmc;

// ACS module signals
   logic   [7:0]       validity;
   logic   [7:0]       selection;
   logic   [7:0]       path_cost   [8];
   wire    [7:0]       validity_nets;
   wire    [7:0]       selection_nets;

   wire    [7:0]       ACS0_path_cost, ACS1_path_cost, ACS2_path_cost, ACS3_path_cost;
   wire    [7:0]       ACS4_path_cost, ACS5_path_cost, ACS6_path_cost, ACS7_path_cost;
   wire                ACS0_selection, ACS1_selection, ACS2_selection, ACS3_selection;
   wire                ACS4_selection, ACS5_selection, ACS6_selection, ACS7_selection;
   wire                ACS0_valid_o,   ACS1_valid_o,   ACS2_valid_o,   ACS3_valid_o;
   wire                ACS4_valid_o,   ACS5_valid_o,   ACS6_valid_o,   ACS7_valid_o;

// Trellis memory write/read counters and bank management
   logic   [1:0]       mem_bank;
   logic   [1:0]       mem_bank_Q;
   logic   [1:0]       mem_bank_Q2;
   logic               mem_bank_Q3;
   logic               mem_bank_Q4;
   logic               mem_bank_Q5;
   logic   [9:0]       wr_mem_counter;
   logic   [9:0]       rd_mem_counter;

// 4 memory banks -- address pointers
   logic   [9:0]       addr_mem_A, addr_mem_B, addr_mem_C, addr_mem_D;
// write enables
   logic               wr_mem_A, wr_mem_B, wr_mem_C, wr_mem_D;
// data to memories
   logic   [7:0]       d_in_mem_A, d_in_mem_B, d_in_mem_C, d_in_mem_D;
// data from memories
   wire    [7:0]       d_o_mem_A, d_o_mem_B, d_o_mem_C, d_o_mem_D;

// Trace back module signals
   logic               selection_tbu_0;
   logic               selection_tbu_1;

   logic   [7:0]       d_in_0_tbu_0;
   logic   [7:0]       d_in_1_tbu_0;
   logic   [7:0]       d_in_0_tbu_1;
   logic   [7:0]       d_in_1_tbu_1;

   wire                d_o_tbu_0;
   wire                d_o_tbu_1;

   logic               enable_tbu_0;
   logic               enable_tbu_1;

// Display memory operations
   wire                wr_disp_mem_0;
   wire                wr_disp_mem_1;

   wire                d_in_disp_mem_0;
   wire                d_in_disp_mem_1;

   logic   [9:0]       wr_mem_counter_disp;
   logic   [9:0]       rd_mem_counter_disp;

   logic   [9:0]       addr_disp_mem_0;
   logic   [9:0]       addr_disp_mem_1;

   wire                d_o_disp_mem_0;
   wire                d_o_disp_mem_1;

// -----------------------------------------------------------------------
// Branch Metric Computation modules (8 total)
// Butterfly trellis: ACS index i connects states j and k
//   i = 0,1,2,3,4,5,6,7
//   j = 0,3,4,7,1,2,5,6   (path_0 comes from state j)
//   k = 1,2,5,6,0,3,4,7   (path_1 comes from state k)
// Each ACS maps to a bmc with the same index
// -----------------------------------------------------------------------
   bmc0  bmc0_inst (.rx_pair(d_in), .path_0_bmc(bmc0_path_0_bmc), .path_1_bmc(bmc0_path_1_bmc));
   bmc1  bmc1_inst (.rx_pair(d_in), .path_0_bmc(bmc1_path_0_bmc), .path_1_bmc(bmc1_path_1_bmc));
   bmc2  bmc2_inst (.rx_pair(d_in), .path_0_bmc(bmc2_path_0_bmc), .path_1_bmc(bmc2_path_1_bmc));
   bmc3  bmc3_inst (.rx_pair(d_in), .path_0_bmc(bmc3_path_0_bmc), .path_1_bmc(bmc3_path_1_bmc));
   bmc4  bmc4_inst (.rx_pair(d_in), .path_0_bmc(bmc4_path_0_bmc), .path_1_bmc(bmc4_path_1_bmc));
   bmc5  bmc5_inst (.rx_pair(d_in), .path_0_bmc(bmc5_path_0_bmc), .path_1_bmc(bmc5_path_1_bmc));
   bmc6  bmc6_inst (.rx_pair(d_in), .path_0_bmc(bmc6_path_0_bmc), .path_1_bmc(bmc6_path_1_bmc));
   bmc7  bmc7_inst (.rx_pair(d_in), .path_0_bmc(bmc7_path_0_bmc), .path_1_bmc(bmc7_path_1_bmc));

// -----------------------------------------------------------------------
// Add-Compare-Select modules (8 copies)
// Butterfly connections:
//   ACS0: states j=0, k=1   ACS1: j=3, k=2   ACS2: j=4, k=5   ACS3: j=7, k=6
//   ACS4: j=1, k=0          ACS5: j=2, k=3   ACS6: j=5, k=4   ACS7: j=6, k=7
// -----------------------------------------------------------------------
   ACS ACS0 (.path_0_valid(validity[0]), .path_1_valid(validity[1]),
             .path_0_bmc(bmc0_path_0_bmc), .path_1_bmc(bmc0_path_1_bmc),
             .path_0_pmc(path_cost[0]),    .path_1_pmc(path_cost[1]),
             .selection(ACS0_selection),   .valid_o(ACS0_valid_o), .path_cost(ACS0_path_cost));

   ACS ACS1 (.path_0_valid(validity[3]), .path_1_valid(validity[2]),
             .path_0_bmc(bmc1_path_0_bmc), .path_1_bmc(bmc1_path_1_bmc),
             .path_0_pmc(path_cost[3]),    .path_1_pmc(path_cost[2]),
             .selection(ACS1_selection),   .valid_o(ACS1_valid_o), .path_cost(ACS1_path_cost));

   ACS ACS2 (.path_0_valid(validity[4]), .path_1_valid(validity[5]),
             .path_0_bmc(bmc2_path_0_bmc), .path_1_bmc(bmc2_path_1_bmc),
             .path_0_pmc(path_cost[4]),    .path_1_pmc(path_cost[5]),
             .selection(ACS2_selection),   .valid_o(ACS2_valid_o), .path_cost(ACS2_path_cost));

   ACS ACS3 (.path_0_valid(validity[7]), .path_1_valid(validity[6]),
             .path_0_bmc(bmc3_path_0_bmc), .path_1_bmc(bmc3_path_1_bmc),
             .path_0_pmc(path_cost[7]),    .path_1_pmc(path_cost[6]),
             .selection(ACS3_selection),   .valid_o(ACS3_valid_o), .path_cost(ACS3_path_cost));

   ACS ACS4 (.path_0_valid(validity[1]), .path_1_valid(validity[0]),
             .path_0_bmc(bmc4_path_0_bmc), .path_1_bmc(bmc4_path_1_bmc),
             .path_0_pmc(path_cost[1]),    .path_1_pmc(path_cost[0]),
             .selection(ACS4_selection),   .valid_o(ACS4_valid_o), .path_cost(ACS4_path_cost));

   ACS ACS5 (.path_0_valid(validity[2]), .path_1_valid(validity[3]),
             .path_0_bmc(bmc5_path_0_bmc), .path_1_bmc(bmc5_path_1_bmc),
             .path_0_pmc(path_cost[2]),    .path_1_pmc(path_cost[3]),
             .selection(ACS5_selection),   .valid_o(ACS5_valid_o), .path_cost(ACS5_path_cost));

   ACS ACS6 (.path_0_valid(validity[5]), .path_1_valid(validity[4]),
             .path_0_bmc(bmc6_path_0_bmc), .path_1_bmc(bmc6_path_1_bmc),
             .path_0_pmc(path_cost[5]),    .path_1_pmc(path_cost[4]),
             .selection(ACS6_selection),   .valid_o(ACS6_valid_o), .path_cost(ACS6_path_cost));

   ACS ACS7 (.path_0_valid(validity[6]), .path_1_valid(validity[7]),
             .path_0_bmc(bmc7_path_0_bmc), .path_1_bmc(bmc7_path_1_bmc),
             .path_0_pmc(path_cost[6]),    .path_1_pmc(path_cost[7]),
             .selection(ACS7_selection),   .valid_o(ACS7_valid_o), .path_cost(ACS7_path_cost));

   // Concatenate ACS selections and validities
   assign selection_nets = {ACS7_selection, ACS6_selection, ACS5_selection, ACS4_selection,
                            ACS3_selection, ACS2_selection, ACS1_selection, ACS0_selection};
   assign validity_nets  = {ACS7_valid_o,   ACS6_valid_o,   ACS5_valid_o,   ACS4_valid_o,
                            ACS3_valid_o,   ACS2_valid_o,   ACS1_valid_o,   ACS0_valid_o};

// -----------------------------------------------------------------------
// Path metric / validity / selection pipeline
// Normalize when all path_cost MSBs are set (saturating)
// -----------------------------------------------------------------------
   always @ (posedge clk, negedge rst) begin
      if (!rst) begin
         validity          <= 8'b1;          // start with state 0 valid
         selection         <= 8'b0;
         path_cost[0]      <= 8'd0;
         path_cost[1]      <= 8'd0;
         path_cost[2]      <= 8'd0;
         path_cost[3]      <= 8'd0;
         path_cost[4]      <= 8'd0;
         path_cost[5]      <= 8'd0;
         path_cost[6]      <= 8'd0;
         path_cost[7]      <= 8'd0;
      end
      else if (!enable) begin
         validity          <= 8'b1;
         selection         <= 8'b0;
         path_cost[0]      <= 8'd0;
         path_cost[1]      <= 8'd0;
         path_cost[2]      <= 8'd0;
         path_cost[3]      <= 8'd0;
         path_cost[4]      <= 8'd0;
         path_cost[5]      <= 8'd0;
         path_cost[6]      <= 8'd0;
         path_cost[7]      <= 8'd0;
      end
      // Normalize: mask off MSB when all path costs are high (prevent overflow)
      else if (&{ACS0_path_cost[7], ACS1_path_cost[7], ACS2_path_cost[7], ACS3_path_cost[7],
                 ACS4_path_cost[7], ACS5_path_cost[7], ACS6_path_cost[7], ACS7_path_cost[7]}) begin
         validity          <= validity_nets;
         selection         <= selection_nets;
         path_cost[0]      <= 8'b01111111 & ACS0_path_cost;
         path_cost[1]      <= 8'b01111111 & ACS1_path_cost;
         path_cost[2]      <= 8'b01111111 & ACS2_path_cost;
         path_cost[3]      <= 8'b01111111 & ACS3_path_cost;
         path_cost[4]      <= 8'b01111111 & ACS4_path_cost;
         path_cost[5]      <= 8'b01111111 & ACS5_path_cost;
         path_cost[6]      <= 8'b01111111 & ACS6_path_cost;
         path_cost[7]      <= 8'b01111111 & ACS7_path_cost;
      end
      else begin
         validity          <= validity_nets;
         selection         <= selection_nets;
         path_cost[0]      <= ACS0_path_cost;
         path_cost[1]      <= ACS1_path_cost;
         path_cost[2]      <= ACS2_path_cost;
         path_cost[3]      <= ACS3_path_cost;
         path_cost[4]      <= ACS4_path_cost;
         path_cost[5]      <= ACS5_path_cost;
         path_cost[6]      <= ACS6_path_cost;
         path_cost[7]      <= ACS7_path_cost;
      end
   end

// -----------------------------------------------------------------------
// Write counter: increments each clock while enabled; resets to 0
// -----------------------------------------------------------------------
   always @ (posedge clk, negedge rst) begin
      if (!rst)
         wr_mem_counter <= 10'd0;
      else if (!enable)
         wr_mem_counter <= 10'd0;
      else
         wr_mem_counter <= wr_mem_counter + 10'd1;
   end

// -----------------------------------------------------------------------
// Read counter: counts down (starts at max 1023)
// -----------------------------------------------------------------------
   always @ (posedge clk, negedge rst) begin
      if (!rst)
         rd_mem_counter <= 10'd1023;
      else if (enable)
         rd_mem_counter <= rd_mem_counter - 10'd1;
   end

// -----------------------------------------------------------------------
// Memory bank: advance when wr_mem_counter wraps (hits 1023 -> next clock)
// -----------------------------------------------------------------------
   always @ (posedge clk, negedge rst)
      if (!rst)
         mem_bank <= 2'b0;
      else begin
         if (wr_mem_counter == 10'd1023)
            mem_bank <= mem_bank + 2'b1;
      end

// -----------------------------------------------------------------------
// Capture selection into all 4 memory data inputs each cycle
// -----------------------------------------------------------------------
   always @ (posedge clk) begin
      d_in_mem_A  <= selection;
      d_in_mem_B  <= selection;
      d_in_mem_C  <= selection;
      d_in_mem_D  <= selection;
   end

// -----------------------------------------------------------------------
// Memory bank address / write-enable management
// Write to current bank, clear (addr=0, no write) the bank two ahead,
// read from the other two.
// -----------------------------------------------------------------------
   always @ (posedge clk) begin
      case (mem_bank)
         2'b00: begin    // write A, clear C, read B & D
            addr_mem_A <= wr_mem_counter;  wr_mem_A <= 1'b1;
            addr_mem_B <= rd_mem_counter;  wr_mem_B <= 1'b0;
            addr_mem_C <= 10'd0;           wr_mem_C <= 1'b0;
            addr_mem_D <= rd_mem_counter;  wr_mem_D <= 1'b0;
         end
         2'b01: begin    // write B, clear D, read A & C
            addr_mem_A <= rd_mem_counter;  wr_mem_A <= 1'b0;
            addr_mem_B <= wr_mem_counter;  wr_mem_B <= 1'b1;
            addr_mem_C <= rd_mem_counter;  wr_mem_C <= 1'b0;
            addr_mem_D <= 10'd0;           wr_mem_D <= 1'b0;
         end
         2'b10: begin    // write C, clear A, read B & D
            addr_mem_A <= 10'd0;           wr_mem_A <= 1'b0;
            addr_mem_B <= rd_mem_counter;  wr_mem_B <= 1'b0;
            addr_mem_C <= wr_mem_counter;  wr_mem_C <= 1'b1;
            addr_mem_D <= rd_mem_counter;  wr_mem_D <= 1'b0;
         end
         2'b11: begin    // write D, clear B, read A & C
            addr_mem_A <= rd_mem_counter;  wr_mem_A <= 1'b0;
            addr_mem_B <= 10'd0;           wr_mem_B <= 1'b0;
            addr_mem_C <= rd_mem_counter;  wr_mem_C <= 1'b0;
            addr_mem_D <= wr_mem_counter;  wr_mem_D <= 1'b1;
         end
      endcase
   end

// -----------------------------------------------------------------------
// Trellis memory instantiation (4 banks, 8-bit wide x 1024 deep)
// -----------------------------------------------------------------------
   mem trelis_mem_A (
      .clk,
      .wr  (wr_mem_A),
      .addr(addr_mem_A),
      .d_i (d_in_mem_A),
      .d_o (d_o_mem_A)
   );

   mem trelis_mem_B (
      .clk,
      .wr  (wr_mem_B),
      .addr(addr_mem_B),
      .d_i (d_in_mem_B),
      .d_o (d_o_mem_B)
   );

   mem trelis_mem_C (
      .clk,
      .wr  (wr_mem_C),
      .addr(addr_mem_C),
      .d_i (d_in_mem_C),
      .d_o (d_o_mem_C)
   );

   mem trelis_mem_D (
      .clk,
      .wr  (wr_mem_D),
      .addr(addr_mem_D),
      .d_i (d_in_mem_D),
      .d_o (d_o_mem_D)
   );

// -----------------------------------------------------------------------
// Trace back: pipeline mem_bank -> Q -> Q2
// -----------------------------------------------------------------------
   always @ (posedge clk) begin
      mem_bank_Q  <= mem_bank;
      mem_bank_Q2 <= mem_bank_Q;
   end

   always @ (posedge clk, negedge rst)
      if (!rst)
         enable_tbu_0 <= 1'b0;
      else if (mem_bank_Q2 == 2'b10)
         enable_tbu_0 <= 1'b1;

   always @ (posedge clk, negedge rst)
      if (!rst)
         enable_tbu_1 <= 1'b0;
      else if (mem_bank_Q2 == 2'b11)
         enable_tbu_1 <= 1'b1;

   always @ (posedge clk)
      case (mem_bank_Q2)
         2'b00: begin
            d_in_0_tbu_0   <= d_o_mem_D;
            d_in_1_tbu_0   <= d_o_mem_C;
            d_in_0_tbu_1   <= d_o_mem_C;
            d_in_1_tbu_1   <= d_o_mem_B;
            selection_tbu_0<= 1'b0;
            selection_tbu_1<= 1'b1;
         end
         2'b01: begin
            d_in_0_tbu_0   <= d_o_mem_D;
            d_in_1_tbu_0   <= d_o_mem_C;
            d_in_0_tbu_1   <= d_o_mem_A;
            d_in_1_tbu_1   <= d_o_mem_D;
            selection_tbu_0<= 1'b1;
            selection_tbu_1<= 1'b0;
         end
         2'b10: begin
            d_in_0_tbu_0   <= d_o_mem_B;
            d_in_1_tbu_0   <= d_o_mem_A;
            d_in_0_tbu_1   <= d_o_mem_A;
            d_in_1_tbu_1   <= d_o_mem_D;
            selection_tbu_0<= 1'b0;
            selection_tbu_1<= 1'b1;
         end
         2'b11: begin
            d_in_0_tbu_0   <= d_o_mem_B;
            d_in_1_tbu_0   <= d_o_mem_A;
            d_in_0_tbu_1   <= d_o_mem_C;
            d_in_1_tbu_1   <= d_o_mem_B;
            selection_tbu_0<= 1'b1;
            selection_tbu_1<= 1'b0;
         end
      endcase

// -----------------------------------------------------------------------
// Trace-Back module instantiation
// -----------------------------------------------------------------------
   tbu tbu_0 (
      .clk,
      .rst,
      .enable(enable_tbu_0),
      .selection(selection_tbu_0),
      .d_in_0(d_in_0_tbu_0),
      .d_in_1(d_in_1_tbu_0),
      .d_o(d_o_tbu_0),
      .wr_en(wr_disp_mem_0)
   );

   tbu tbu_1 (
      .clk,
      .rst,
      .enable(enable_tbu_1),
      .selection(selection_tbu_1),
      .d_in_0(d_in_0_tbu_1),
      .d_in_1(d_in_1_tbu_1),
      .d_o(d_o_tbu_1),
      .wr_en(wr_disp_mem_1)
   );

// -----------------------------------------------------------------------
// Display memory connections
// -----------------------------------------------------------------------
   assign d_in_disp_mem_0 = d_o_tbu_0;
   assign d_in_disp_mem_1 = d_o_tbu_1;

// -----------------------------------------------------------------------
// Display memory modules
// -----------------------------------------------------------------------
   mem_disp disp_mem_0 (
      .clk,
      .wr  (wr_disp_mem_0),
      .addr(addr_disp_mem_0),
      .d_i (d_in_disp_mem_0),
      .d_o (d_o_disp_mem_0)
   );

   mem_disp disp_mem_1 (
      .clk,
      .wr  (wr_disp_mem_1),
      .addr(addr_disp_mem_1),
      .d_i (d_in_disp_mem_1),
      .d_o (d_o_disp_mem_1)
   );

// -----------------------------------------------------------------------
// Display memory counter management
// wr counter starts at min+2 (2), counts down
// rd counter starts at max-2 (1021), counts up
// -----------------------------------------------------------------------
   always @ (posedge clk) begin
      if (!rst) begin
         wr_mem_counter_disp <= 10'd2;
         rd_mem_counter_disp <= 10'd1021;
      end
      else if (!enable) begin
         wr_mem_counter_disp <= 10'd2;
         rd_mem_counter_disp <= 10'd1021;
      end
      else begin
         wr_mem_counter_disp <= wr_mem_counter_disp - 10'd1;
         rd_mem_counter_disp <= rd_mem_counter_disp + 10'd1;
      end
   end

// -----------------------------------------------------------------------
// Display memory address mux: swap rd/wr based on mem_bank_Q3
// -----------------------------------------------------------------------
   always @ (posedge clk)
      mem_bank_Q3 <= mem_bank_Q2[0];

   always @ (posedge clk) begin
      if (!mem_bank_Q3) begin
         addr_disp_mem_0 <= rd_mem_counter_disp;
         addr_disp_mem_1 <= wr_mem_counter_disp;
      end
      else begin
         addr_disp_mem_0 <= wr_mem_counter_disp;
         addr_disp_mem_1 <= rd_mem_counter_disp;
      end
   end

// -----------------------------------------------------------------------
// Pipeline mem_bank_Q3 -> Q4 -> Q5, then select output
// -----------------------------------------------------------------------
   always @ (posedge clk) begin
      mem_bank_Q4 <= mem_bank_Q3;
      mem_bank_Q5 <= mem_bank_Q4;
   end

   always @ (posedge clk)
      d_out <= mem_bank_Q5 ? d_o_disp_mem_1 : d_o_disp_mem_0;

endmodule
