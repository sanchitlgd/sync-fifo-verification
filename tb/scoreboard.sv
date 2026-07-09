`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Module Name: scoreboard
// Description: keeps a reference FIFO model and compares it against what the
//              monitor observed on the DUT, then prints a pass/fail report
// 
//////////////////////////////////////////////////////////////////////////////////


class scoreboard;
    mailbox mon2scb;
    transaction trans;
    int depth;

    bit [7:0] ref_q[$];   // reference model: content currently held by the FIFO

    int write_count, read_count;
    int overflow_count, underflow_count;
    int match_count, mismatch_count;

    function new(mailbox mon2scb, int depth = 512);
        this.mon2scb = mon2scb;
        this.depth = depth;
    endfunction

    function void check_bit(string what, bit exp, bit act);
        if (exp !== act) begin
            $display("MISMATCH %0s: expected=%0d actual=%0d", what, exp, act);
            mismatch_count++;
        end else begin
            match_count++;
        end
    endfunction

    task check(transaction t);
        bit prev_full, prev_empty;
        bit [7:0] exp_data;
        bit exp_valid;

        // state before this cycle's action - this is what the DUT itself
        // used internally to decide whether to accept the write/read
        prev_full  = (ref_q.size() == depth);
        prev_empty = (ref_q.size() == 0);

        // write side: ordering + overflow protection
        if (t.wr_en) begin
            if (!prev_full) begin
                ref_q.push_back(t.wr_data);
                write_count++;
            end else begin
                overflow_count++;
            end
        end

        // read side: ordering + data integrity + underflow protection
        exp_valid = 0;
        if (t.rd_en) begin
            if (!prev_empty) begin
                exp_data  = ref_q.pop_front();
                exp_valid = 1;
                read_count++;
                check_bit("rd_data", exp_data, t.rd_data);
            end else begin
                underflow_count++;
            end
        end

        check_bit("rd_valid", exp_valid, t.rd_valid);

        // full/empty are registered outputs, so the DUT reports them
        // *after* this cycle's action - compare against the model's
        // post-action state, not the pre-action state used above
        check_bit("full", (ref_q.size() == depth), t.full);
        check_bit("empty", (ref_q.size() == 0), t.empty);
    endtask

    task run();
        forever begin
            mon2scb.get(trans);
            check(trans);
        end
    endtask

    function void report();
        $display("=====================================================");
        $display(" FIFO SCOREBOARD REPORT");
        $display(" writes committed    : %0d", write_count);
        $display(" reads committed     : %0d", read_count);
        $display(" overflow attempts   : %0d", overflow_count);
        $display(" underflow attempts  : %0d", underflow_count);
        $display(" checks passed       : %0d", match_count);
        $display(" checks failed       : %0d", mismatch_count);
        if (mismatch_count == 0)
            $display(" RESULT              : PASS");
        else
            $display(" RESULT              : FAIL");
        $display("=====================================================");
    endfunction
endclass
