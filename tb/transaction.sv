`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.08.2025 20:19:52
// Design Name: 
// Module Name: transaction
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

// operation kind: what the transaction asks the DUT to do this cycle
typedef enum {WR_ONLY, RD_ONLY, RW_BOTH, IDLE_OP} op_e;

class transaction;
    rand op_e op;
    rand bit [7:0] wr_data;
    bit wr_en;
    bit rd_en;

    // observed DUT outputs, filled in by the monitor
    bit full;
    bit empty;
    bit [7:0] rd_data;
    bit rd_valid;

    // weighted mix used by the random traffic phase
    constraint op_dist {
        op dist {WR_ONLY := 40, RD_ONLY := 40, RW_BOTH := 15, IDLE_OP := 5};
    }

    function void post_randomize();
        case (op)
            WR_ONLY : begin wr_en = 1; rd_en = 0; end
            RD_ONLY : begin wr_en = 0; rd_en = 1; end
            RW_BOTH : begin wr_en = 1; rd_en = 1; end
            IDLE_OP : begin wr_en = 0; rd_en = 0; end
        endcase
    endfunction

    function void display(string tag = "TRANS");
        $display("[%0s] op=%s wr_en=%0d wr_data=%0d rd_en=%0d", tag, op.name(), wr_en, wr_data, rd_en);
    endfunction
endclass
