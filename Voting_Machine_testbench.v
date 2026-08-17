`timescale 1ns/1ps

module voting_machine_testbench;

reg clk;
reg reset;
reg candidate_1;
reg candidate_2;
reg candidate_3;
reg end_signal;
reg [7:0] voter_id;

wire [1:0] winner;
wire voting_done;
wire [15:0] votes_candidate_1;
wire [15:0] votes_candidate_2;
wire [15:0] votes_candidate_3;
wire [6:0] seg_display;
wire [6:0] seg_out;
wire [2:0] led;

// Instantiate the voting machine
voting_machine_test uut (
    .winner(winner),
    .voting_done(voting_done),
    .votes_candidate_1(votes_candidate_1),
    .votes_candidate_2(votes_candidate_2),
    .votes_candidate_3(votes_candidate_3),
    .clk(clk),
    .reset(reset),
    .candidate_1(candidate_1),
    .candidate_2(candidate_2),
    .candidate_3(candidate_3),
    .voter_id(voter_id),
    .end_signal(end_signal),
    .seg_display(seg_display),
    .led(led)
);

bin_to_7seg display_converter(
    .bin_in(seg_display[3:0]),
    .seg_out(seg_out)
);

// Clock generation
initial clk = 0;
always #5 clk = ~clk;

initial begin
    $monitor("T=%0t | ID=%d | C1=%d C2=%d C3=%d | Winner=%b | LED=%b | Seg7=%b | Done=%b | Timer=%d",
    $time, voter_id, votes_candidate_1, votes_candidate_2, votes_candidate_3,
    winner, led, seg_out, voting_done, uut.vote_timer);
    
    // Initialize
    #10
    candidate_1 = 0;
    candidate_2 = 0;
    candidate_3 = 0;
    voter_id = 0;
    end_signal = 0;

    reset = 1;
    #12;
    reset = 0;
    #10;

    $display("\n--- VOTING MACHINE TEST STARTED ---\n");

    // Voter 1 votes for Candidate 1
    voter_id = 8'd1; candidate_1 = 1;
    #20 candidate_1 = 0; voter_id = 0; 
    #20;

    voter_id = 8'd2; candidate_1 = 1;
    #20 candidate_1 = 0; voter_id = 0; 
    #20;

    // Voting delay 
    voter_id = 8'd5; 
    #600;
    voter_id = 0;
    #20

    // cast vote after timout
    voter_id = 8'd5; candidate_3 = 1;
    #20 candidate_3 = 0; voter_id = 0; 
    #20;

    // cast vote after timout
    voter_id = 8'd5; candidate_3 = 1;
    #20 candidate_3 = 0; voter_id = 0; 
    #20;

    // duplicate vote
    voter_id = 8'd7; candidate_1 = 1;
    #20 candidate_1 = 0; voter_id = 0; 
    #20;

    // Voter 3 votes for Candidate 2
    voter_id = 8'd3; candidate_2 = 1;
    #20 candidate_2 = 0; voter_id = 0;
    #20;

    // End voting
    end_signal = 1;
    #20;

    #20

    $display("\n--- VOTING RESULTS ---");
    $display("Candidate 1 Votes: %d", votes_candidate_1);
    $display("Candidate 2 Votes: %d", votes_candidate_2);
    $display("Candidate 3 Votes: %d", votes_candidate_3);
    case (winner)
        2'b01: $display("WINNER: Candidate 1");
        2'b10: $display("WINNER: Candidate 2");
        2'b11: $display("WINNER: Candidate 3");
        default: $display("RESULT: Tie or No Winner");
    endcase

    if (voting_done)
        $display("Voting Process Completed Successfully");
    else
        $display("Voting Process Not Completed");

    $display("\n--- TEST FINISHED ---\n");
    $finish;
end

endmodule
