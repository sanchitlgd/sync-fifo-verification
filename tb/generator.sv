`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.08.2025 20:24:56
// Design Name: 
// Module Name: generator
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
class generator;
    mailbox gen2dri;
    transaction trans;
    event done;

    // depth must match syn_FIFO's depth parameter
    int depth        = 512;
    int overflow_extra = 30;   // extra writes issued once the FIFO is already full
    int underflow_reads = 20;  // reads issued while the FIFO is empty
    int random_count  = 300;   // length of the mixed random traffic phase

    function new(mailbox gen2dri);
        this.gen2dri = gen2dri;
    endfunction

    // send one directed transaction with a fixed op (no randomize needed)
    task send_directed(op_e o);
        trans = new();
        trans.op = o;
        case (o)
            WR_ONLY : begin trans.wr_en = 1; trans.rd_en = 0; trans.wr_data = $random; end
            RD_ONLY : begin trans.wr_en = 0; trans.rd_en = 1; trans.wr_data = 0; end
            default : begin trans.wr_en = 0; trans.rd_en = 0; trans.wr_data = 0; end
        endcase
        gen2dri.put(trans);
        trans.display("GEN-DIRECTED");
    endtask

    task run();
        // phase 1: underflow - try to read from an empty FIFO right after reset
        for (int i = 0; i < underflow_reads; i++)
            send_directed(RD_ONLY);

        // phase 2: overflow - fill the FIFO completely, then keep writing
        for (int i = 0; i < depth + overflow_extra; i++)
            send_directed(WR_ONLY);

        // phase 3: drain the FIFO back to empty
        for (int i = 0; i < depth; i++)
            send_directed(RD_ONLY);

        // phase 4: randomized mixed traffic - write only, read only,
        // simultaneous read/write and idle cycles, weighted in transaction.sv
        for (int i = 0; i < random_count; i++) begin
            trans = new();
            trans.randomize();
            gen2dri.put(trans);
            trans.display("GEN-RANDOM");
        end

        ->done;
    endtask
endclass
