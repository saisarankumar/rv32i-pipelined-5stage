// Store path: both halves of "how does this store reach memory".
//   be        -> which byte lanes of data_memory may be written
//   mem_wdata -> the register value relocated into the lane it will occupy
// These were separate modules (byte_enable_gen + store_align_unit) but they
// share the same inputs (alu_result[1:0], funct3) and answer one question,
// so they are one unit.
module store_unit (
    input  logic [31:0] rs2_data,    // raw rs2 value (value to store)
    input  logic [31:0] alu_result,  // address, alu_result[1:0] = byte offset
    input  logic [2:0]  funct3,      // 000/100=byte, 001/101=half, 010=word

    output logic [31:0] mem_wdata,   // rs2_data shifted into the correct lane(s)
    output logic [3:0]  be           // be[i] -> data_memory bank i
);

    logic [1:0] addr_lsb;
    assign addr_lsb = alu_result[1:0];

    // ---- byte lanes: which banks get written ----
    always_comb begin
        be = 4'b0000;
        case (funct3[1:0])
            2'b00: be = 4'b0001 << addr_lsb;        // 1 byte, shifted into place
            2'b01: be = 4'b0011 << addr_lsb;        // 2 bytes (aligned half)
            2'b10: be = 4'b1111;                    // full word -- TODO:
                                                    // still ignores addr_lsb for
                                                    // unaligned words; see notes
            default: be = 4'b0000;
        endcase
    end

    // ---- data lanes: move the value into the lane it will occupy ----
    // data_memory reads bank N's wdata from ((N+1)*8-1 : N*8), but rs2_data has
    // its meaningful byte sitting at [7:0]. A shift by addr_lsb*8 relocates it.
    // This works uniformly for byte/half/word - no funct3 case needed here.
    assign mem_wdata = rs2_data << (addr_lsb * 8);

endmodule
