`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Module Name: monitor
// Description: passively observes the DUT through the interface and forwards
//              a sample of every clock cycle to the scoreboard
// 
//////////////////////////////////////////////////////////////////////////////////
 
 
class monitor;
    virtual intf vif;
    mailbox mon2scb;
    transaction trans;
 
    // control signals seen on the PREVIOUS sample - buffered by one cycle
    // because the driver and the DUT are triggered on the same posedge, so
    // the DUT only actually acts on wr_en/rd_en one clock after they become
    // visible on the interface. Pairing "this cycle's cause" with "this
    // cycle's outputs" would compare against stale full/empty/rd_data, so we
    // pair it with the outputs one cycle later instead.
    bit prev_wr_en, prev_rd_en;
    bit [7:0] prev_wr_data;
    bit have_prev;
 
    function new(virtual intf vif, mailbox mon2scb);
        this.vif = vif;
        this.mon2scb = mon2scb;
    endfunction
 
    task run();
        forever begin
            // sample on negedge, half a cycle after the driver/DUT update on
            // posedge, so every signal has already settled
            @(negedge vif.clk);
            if (!vif.rst) begin
                if (have_prev) begin
                    trans = new();
                    trans.wr_en    = prev_wr_en;
                    trans.wr_data  = prev_wr_data;
                    trans.rd_en    = prev_rd_en;
                    trans.full     = vif.full;
                    trans.empty    = vif.empty;
                    trans.rd_data  = vif.rd_data;
                    trans.rd_valid = vif.rd_valid;
                    mon2scb.put(trans);
                end
                prev_wr_en   = vif.wr_en;
                prev_wr_data = vif.wr_data;
                prev_rd_en   = vif.rd_en;
                have_prev    = 1;
            end else begin
                have_prev = 0; // reset breaks the cause/effect pairing
            end
        end
    endtask
endclass