module circuit (
    input wire clk, reset, step,
    input wire [7:0] instruction,
    output reg [3:0] fetch_address, accumulator,
    output reg halted, retired, forwarded, flushed,
    output reg [3:0] retired_address
);
    reg [7:0] f_word,x_word;
    reg [3:0] f_pc,x_pc,w_pc,w_value;
    reg f_valid,x_valid,w_valid,w_writes,w_halts,stop_fetch;
    wire [3:0] opcode=x_word[7:4];
    wire [3:0] literal=x_word[3:0];
    wire can_forward=w_valid && w_writes;
    wire [3:0] operand=can_forward?w_value:accumulator;
    wire redirect=opcode==3 || (opcode==4 && operand==0);
    wire halt_instruction=opcode>4;
    always @(posedge clk) begin
        if(reset) begin
            fetch_address<=0; accumulator<=0; halted<=0;
            f_word<=0; x_word<=0; f_pc<=0; x_pc<=0; w_pc<=0; w_value<=0;
            f_valid<=0; x_valid<=0; w_valid<=0; w_writes<=0; w_halts<=0; stop_fetch<=0;
            retired<=0; forwarded<=0; flushed<=0; retired_address<=0;
        end else begin
            retired<=0; forwarded<=0; flushed<=0;
            if(step && !halted) begin
                if(w_valid) begin
                    retired<=1; retired_address<=w_pc;
                    if(w_writes) accumulator<=w_value;
                    if(w_halts) halted<=1;
                end
                w_valid<=x_valid; w_pc<=x_pc;
                w_writes<=opcode<=2; w_halts<=halt_instruction;
                case(opcode)
                    0: w_value<=literal;
                    1: w_value<=operand+literal;
                    default: w_value<=operand-literal;
                endcase
                forwarded<=x_valid && can_forward && (opcode==1 || opcode==2 || opcode==4);
                if(x_valid && (redirect || halt_instruction)) begin
                    flushed<=f_valid;
                    f_valid<=0; x_valid<=0;
                    if(redirect) fetch_address<=literal;
                    if(halt_instruction) stop_fetch<=1;
                end else begin
                    x_valid<=f_valid; x_pc<=f_pc; x_word<=f_word;
                    f_valid<=!stop_fetch; f_pc<=fetch_address; f_word<=instruction;
                    if(!stop_fetch) fetch_address<=fetch_address+4'd1;
                end
            end
        end
    end
endmodule
