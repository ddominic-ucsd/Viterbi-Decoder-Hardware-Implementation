module bmc0 (
   input    [1:0] rx_pair,
   output   [1:0] path_0_bmc,
   output   [1:0] path_1_bmc);
   wire tmp00, tmp01, tmp10, tmp11;
   assign tmp00 = rx_pair[0];
   assign tmp01 = rx_pair[1];
   assign tmp10 = ~tmp00;
   assign tmp11 = ~tmp01;
   assign path_0_bmc[1] = tmp00 & tmp01;
   assign path_0_bmc[0] = tmp00 ^ tmp01;
   assign path_1_bmc[1] = tmp10 & tmp11;
   assign path_1_bmc[0] = tmp10 ^ tmp11;
endmodule

// BMC 1 (inverter)
module bmc1 (
   input    [1:0] rx_pair,
   output   [1:0] path_0_bmc,
   output   [1:0] path_1_bmc);
   wire tmp00, tmp01, tmp10, tmp11;
   assign tmp00 = rx_pair[0];
   assign tmp01 = ~rx_pair[1];   // inverted
   assign tmp10 = ~tmp00;
   assign tmp11 = ~tmp01;
   assign path_0_bmc[1] = tmp00 & tmp01;
   assign path_0_bmc[0] = tmp00 ^ tmp01;
   assign path_1_bmc[1] = tmp10 & tmp11;
   assign path_1_bmc[0] = tmp10 ^ tmp11;
endmodule

//invert
module bmc2 (
   input    [1:0] rx_pair,
   output   [1:0] path_0_bmc,
   output   [1:0] path_1_bmc);
   wire tmp00, tmp01, tmp10, tmp11;
   assign tmp00 = rx_pair[0];
   assign tmp01 = ~rx_pair[1];   // inverted
   assign tmp10 = ~tmp00;
   assign tmp11 = ~tmp01;
   assign path_0_bmc[1] = tmp00 & tmp01;
   assign path_0_bmc[0] = tmp00 ^ tmp01;
   assign path_1_bmc[1] = tmp10 & tmp11;
   assign path_1_bmc[0] = tmp10 ^ tmp11;
endmodule

//normal
module bmc3 (
   input    [1:0] rx_pair,
   output   [1:0] path_0_bmc,
   output   [1:0] path_1_bmc);
   wire tmp00, tmp01, tmp10, tmp11;
   assign tmp00 = rx_pair[0];
   assign tmp01 = rx_pair[1];
   assign tmp10 = ~tmp00;
   assign tmp11 = ~tmp01;
   assign path_0_bmc[1] = tmp00 & tmp01;
   assign path_0_bmc[0] = tmp00 ^ tmp01;
   assign path_1_bmc[1] = tmp10 & tmp11;
   assign path_1_bmc[0] = tmp10 ^ tmp11;
endmodule

//normal
module bmc4 (
   input    [1:0] rx_pair,
   output   [1:0] path_0_bmc,
   output   [1:0] path_1_bmc);
   wire tmp00, tmp01, tmp10, tmp11;
   assign tmp00 = rx_pair[0];
   assign tmp01 = rx_pair[1];
   assign tmp10 = ~tmp00;
   assign tmp11 = ~tmp01;
   assign path_0_bmc[1] = tmp00 & tmp01;
   assign path_0_bmc[0] = tmp00 ^ tmp01;
   assign path_1_bmc[1] = tmp10 & tmp11;
   assign path_1_bmc[0] = tmp10 ^ tmp11;
endmodule

//inv
module bmc5 (
   input    [1:0] rx_pair,
   output   [1:0] path_0_bmc,
   output   [1:0] path_1_bmc);
   wire tmp00, tmp01, tmp10, tmp11;
   assign tmp00 = rx_pair[0];
   assign tmp01 = ~rx_pair[1];   // inverted
   assign tmp10 = ~tmp00;
   assign tmp11 = ~tmp01;
   assign path_0_bmc[1] = tmp00 & tmp01;
   assign path_0_bmc[0] = tmp00 ^ tmp01;
   assign path_1_bmc[1] = tmp10 & tmp11;
   assign path_1_bmc[0] = tmp10 ^ tmp11;
endmodule

//inverted
module bmc6 (
   input    [1:0] rx_pair,
   output   [1:0] path_0_bmc,
   output   [1:0] path_1_bmc);
   wire tmp00, tmp01, tmp10, tmp11;
   assign tmp00 = rx_pair[0];
   assign tmp01 = ~rx_pair[1];   // inverted
   assign tmp10 = ~tmp00;
   assign tmp11 = ~tmp01;
   assign path_0_bmc[1] = tmp00 & tmp01;
   assign path_0_bmc[0] = tmp00 ^ tmp01;
   assign path_1_bmc[1] = tmp10 & tmp11;
   assign path_1_bmc[0] = tmp10 ^ tmp11;
endmodule

//inverted
module bmc7 (
   input    [1:0] rx_pair,
   output   [1:0] path_0_bmc,
   output   [1:0] path_1_bmc);
   wire tmp00, tmp01, tmp10, tmp11;
   assign tmp00 = rx_pair[0];
   assign tmp01 = rx_pair[1];
   assign tmp10 = ~tmp00;
   assign tmp11 = ~tmp01;
   assign path_0_bmc[1] = tmp00 & tmp01;
   assign path_0_bmc[0] = tmp00 ^ tmp01;
   assign path_1_bmc[1] = tmp10 & tmp11;
   assign path_1_bmc[0] = tmp10 ^ tmp11;
endmodule
