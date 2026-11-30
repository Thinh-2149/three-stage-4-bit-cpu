module test;
    reg clk=0,reset=1,step=0;
    wire [3:0] fetch_address,accumulator,retired_address;
    wire halted,retired,forwarded,flushed;
    reg [7:0] rom [0:15];
    wire [7:0] instruction=rom[fetch_address];
    circuit dut(.*);
    always #5 clk=~clk;
    task tick; begin @(posedge clk); #1; end endtask
    task run(input [3:0] answer,input integer count,input bit skip_three);
        integer i,n;
        reg forward_seen, flush_seen;
        begin
            reset=1; step=0; tick; reset=0;
            tick; if(fetch_address!==0) $fatal(1,"Step disabled");
            step=1; n=0; forward_seen=0; flush_seen=0;
            for(i=0;i<60 && !halted;i=i+1) begin
                tick;
                if(retired) begin
                    n=n+1;
                    if(skip_three && retired_address==3) $fatal(1,"wrong-path retirement");
                end
                forward_seen=forward_seen|forwarded;
                flush_seen=flush_seen|flushed;
            end
            if(!halted || accumulator!==answer || n!=count || !forward_seen || !flush_seen)
                $fatal(1,"pipeline result A=%0d retired=%0d",accumulator,n);
        end
    endtask
    integer i;
    initial begin
        $dumpfile("trace.vcd"); $dumpvars(0,test);
        for(i=0;i<16;i=i+1) rom[i]=8'hf0;
        rom[0]=8'h03; rom[1]=8'h14; rom[2]=8'h22; rom[3]=8'hf0; run(5,4,0);
        rom[0]=8'h01; rom[1]=8'h21; rom[2]=8'h44; rom[3]=8'h0f;
        rom[4]=8'h17; rom[5]=8'hf0; run(7,5,1);
        rom[0]=8'h02; rom[3]=8'h31; rom[4]=8'hf0; run(0,7,0);
        $display("PASS pipeline hazards and retirement"); $finish;
    end
endmodule
