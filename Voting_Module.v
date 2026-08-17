// voting_machine_test.v
module voting_machine_test(
    winner,
    voting_done,
    votes_candidate_1,
    votes_candidate_2,
    votes_candidate_3,
    clk,
    reset,
    candidate_1,
    candidate_2,
    candidate_3,
    voter_id,
    end_signal, 
    seg_display,
    led
);

input clk;
input reset;
// 3 candidates in the voting process
input candidate_1;
input candidate_2;
input candidate_3;
input end_signal;

// voter_id to ensure one vote per voter (8-bit Identification)
input [7:0] voter_id;

parameter idle = 2'b00, vote = 2'b01, hold = 2'b10, finish = 2'b11;
reg [1:0] present_state, next_state;


output reg [6:0] seg_display; // 7-seg output
output reg [2:0] led;         // LED indicator for winner

output reg [1:0] winner; // 2-bit output to represent 3 candidates
output reg voting_done;  // signal to indicate voting is done
output reg [15:0] votes_candidate_1; // 16-bit vote count for candidate 1
output reg [15:0] votes_candidate_2; // 16-bit vote count for candidate 2
output reg [15:0] votes_candidate_3; // 16-bit vote count for candidate 3
output reg Valid_voter;
output reg already_voted;

reg [7:0] vote_timer;  
parameter VOTE_TIME_LIMIT = 8'd50; // Number of clock cycles allowed to vote

reg [7:0] voter_id_memory [0:7];
reg [7:0] voted_voters_id [0:7];
integer i;
integer total_votes;

initial begin
    voter_id_memory[0] = 8'd1;
    voter_id_memory[1] = 8'd2;
    voter_id_memory[2] = 8'd3;
    voter_id_memory[3] = 8'd4;
    voter_id_memory[4] = 8'd5;
    voter_id_memory[5] = 8'd6;
    voter_id_memory[6] = 8'd7;
    voter_id_memory[7] = 8'd8;

    for(i = 0; i < 8; i = i + 1)
        voted_voters_id[i] = 8'd0;

    votes_candidate_1 = 0;
    votes_candidate_2 = 0;
    votes_candidate_3 = 0;
    Valid_voter = 0;
    already_voted = 0;
    present_state = idle;
    total_votes = 0;
    voting_done = 0;
    winner = 2'b00;
    vote_timer = 0;
end

always @(posedge clk or posedge reset) begin
    if (reset) begin
        present_state <= idle;
        votes_candidate_1 <= 0;
        votes_candidate_2 <= 0;
        votes_candidate_3 <= 0;
        voting_done <= 0;
        total_votes <= 0;
        Valid_voter <= 0;
        already_voted <= 0;
        winner <= 2'b00;
        vote_timer <= 0;
        for (i = 0; i < 8; i = i + 1)
            voted_voters_id[i] <= 8'd0;
    end 
    else begin
        present_state <= next_state;

        // TIMER BEHAVIOR
        case (present_state)
            idle: vote_timer <= 0; // Reset timer in idle
            vote: begin
                if (vote_timer < VOTE_TIME_LIMIT)
                    vote_timer <= vote_timer + 1;
            end
            hold: vote_timer <= 0; // Reset timer after successful vote
            finish: vote_timer <= 0;
        endcase

        // STATE ACTIONS
        case (present_state)
            vote: begin
                if (Valid_voter && !already_voted) begin
                    if (candidate_1)
                        votes_candidate_1 <= votes_candidate_1 + 1;
                    else if (candidate_2)
                        votes_candidate_2 <= votes_candidate_2 + 1;
                    else if (candidate_3)
                        votes_candidate_3 <= votes_candidate_3 + 1;

                    voted_voters_id[total_votes] <= voter_id;
                    total_votes <= total_votes + 1;
                end
            end

            finish: begin
                voting_done <= 1'b1;
                if ((votes_candidate_1 == votes_candidate_2) || (votes_candidate_2 == votes_candidate_3)) begin
                    winner <= 2'b00;
                    led <= 3'b000;   // All LEDs off
                end
                else if (votes_candidate_1 >= votes_candidate_2 && votes_candidate_1 >= votes_candidate_3) begin
                    winner <= 2'b01;
                    led <= 3'b001;   // LED1 ON
                end
                else if (votes_candidate_2 >= votes_candidate_1 && votes_candidate_2 >= votes_candidate_3) begin
                    winner <= 2'b10;
                    led <= 3'b010;   // LED2 ON
                end
                else begin
                    winner <= 2'b11;
                    led <= 3'b100;   // LED3 ON
                end

                case (winner)
                2'b01: seg_display <= votes_candidate_1[3:0];
                2'b10: seg_display <= votes_candidate_2[3:0];
                2'b11: seg_display <= votes_candidate_3[3:0];
                default: seg_display <= 4'd0;

                endcase
            end
        endcase
    end
end

always @(*) begin
    next_state = present_state;
    Valid_voter = 0;
    already_voted = 0;

    case (present_state)
        idle: begin
            if (end_signal)
                next_state = finish;
            else if (voter_id != 0)
                next_state = vote;
        end

        vote: begin
            for (i = 0; i < 8; i = i + 1) begin
                if (voter_id == voter_id_memory[i]) begin
                    Valid_voter = 1;
                    if (voter_id == voted_voters_id[i])
                        already_voted = 1;
                end
            end

            if (Valid_voter && !already_voted) begin
                if (candidate_1 || candidate_2 || candidate_3)
                    next_state = hold; // vote registered
                else if (vote_timer >= VOTE_TIME_LIMIT)
                    next_state = idle; // timeout, go back to idle
                else
                    next_state = vote; // still waiting
            end
            else
                next_state = idle;
        end

        hold: begin
            if ((total_votes == 8) || (end_signal == 1))
                next_state = finish;
            else
                next_state = idle;
        end

        finish: next_state = finish;
        default: next_state = idle;
    endcase
end
endmodule