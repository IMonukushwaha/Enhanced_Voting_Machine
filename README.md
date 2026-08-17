# Voting Machine Using Verilog

A **Verilog-based digital voting machine** designed to simulate a secure and time-controlled electronic voting process. The system uses a **Finite State Machine (FSM)** to manage the voting process and includes voter ID verification, duplicate-vote prevention, voting time control, and LED/7-segment result indication.

## Features

* **Voter ID Verification:** Uses an 8-bit voter ID to validate registered voters.
* **Duplicate Vote Prevention:** Maintains voter ID records to prevent a voter from casting multiple votes.
* **Three-Candidate Voting:** Supports voting for three candidates.
* **FSM-Based Control:** Uses four states — `IDLE`, `VOTE`, `HOLD`, and `FINISH`.
* **Voting Time Limit:** Implements a clock-driven timer to restrict the voting period.
* **Winner Detection:** Determines the candidate with the highest number of votes.
* **LED Indication:** Activates the corresponding LED for the winning candidate.
* **7-Segment Display:** Displays the vote count associated with the winner.
* **Simulation & Verification:** Includes a Verilog testbench for testing voting scenarios and final results.

## System Architecture

The voting machine consists of the following major components:

```text
                 +----------------------+
                 |     Voter ID Input   |
                 +----------+-----------+
                            |
                            v
                 +----------------------+
                 |  Voter Verification  |
                 | & Duplicate Check    |
                 +----------+-----------+
                            |
                            v
                 +----------------------+
                 |     FSM Controller   |
                 | IDLE/VOTE/HOLD/FINISH|
                 +----------+-----------+
                            |
             +--------------+--------------+
             |              |              |
             v              v              v
       Candidate 1     Candidate 2     Candidate 3
       Vote Counter    Vote Counter    Vote Counter
             |              |              |
             +--------------+--------------+
                            |
                            v
                 +----------------------+
                 |   Winner Detection   |
                 +----------+-----------+
                            |
                +-----------+-----------+
                |                       |
                v                       v
          LED Indicator          7-Segment Display
```

## FSM States

The system operates using four main states:

| State    | Description                                                                      |
| -------- | -------------------------------------------------------------------------------- |
| `IDLE`   | Waits for a valid voter ID or an end-voting signal.                              |
| `VOTE`   | Validates the voter and accepts the selected candidate's vote.                   |
| `HOLD`   | Temporarily holds the registered vote before returning to the next voting cycle. |
| `FINISH` | Ends the voting process and determines the winner.                               |

The FSM structure and state transitions are implemented in the Verilog design.

## Voter Verification

The system uses an **8-bit voter ID** and maintains a small register array containing valid voter IDs. When a voter attempts to vote, the ID is checked against the registered IDs.

After a successful vote, the voter ID is stored in the voted-voter memory. This allows the system to identify previously used IDs and reject duplicate voting attempts.

## Voting Time Limit

A clock-driven timer is used to control the voting window.

The project defines:

```verilog
parameter VOTE_TIME_LIMIT = 8'd50;
```

The timer increments while the machine is in the `VOTE` state. If the time limit is reached before a valid vote is registered, the FSM returns to the appropriate state instead of waiting indefinitely.

## Vote Counting & Winner Detection

The system maintains separate 16-bit counters for the three candidates:

```text
Candidate 1 → votes_candidate_1
Candidate 2 → votes_candidate_2
Candidate 3 → votes_candidate_3
```

Once voting is completed, the system compares the vote counts and determines the winner. In the event of a tie, the system indicates that there is no single winner.

## Output Indication

The result is presented using:

### LEDs

Three LEDs correspond to the three candidates:

```text
LED 1 → Candidate 1
LED 2 → Candidate 2
LED 3 → Candidate 3
```

The LED corresponding to the winning candidate is activated when the voting process finishes.

### 7-Segment Display

A binary-to-7-segment converter is used to display the relevant vote count on the 7-segment display.

## Testbench

A dedicated Verilog testbench is included to verify the behavior of the voting machine.

The testbench checks scenarios including:

* Valid voter registration
* Candidate selection
* Multiple voters casting votes
* Voting timeout behavior
* Duplicate voting scenarios
* Voting completion
* Winner detection
* LED output
* 7-segment display output

The testbench generates a clock, applies reset and voter inputs, simulates voting activity, and displays the final results.

## Simulation Result

The provided simulation successfully completed the voting process. The final simulated result was:

```text
Candidate 1 Votes: 3
Candidate 2 Votes: 1
Candidate 3 Votes: 0

WINNER: Candidate 1
Voting Process Completed Successfully
```

The simulation also produced the corresponding winner indication and 7-segment output.

## Technologies Used

* **Verilog HDL**
* **Finite State Machines (FSM)**
* **Digital Logic Design**
* **7-Segment Display**
* **LED Indicators**
* **Verilog Testbench & Simulation**
* **FPGA-oriented Digital Design**

## Future Improvements

Possible extensions to the current design include:

* Increasing the number of registered voters.
* Supporting more candidates.
* Connecting the design to physical FPGA hardware.
* Adding a dedicated countdown display.
* Improving voter authentication mechanisms.
* Adding additional result-display functionality.

## Conclusion

This project demonstrates the design and simulation of a digital voting system using **Verilog HDL**, combining FSM-based control, voter ID verification, duplicate-vote prevention, time-controlled voting, vote counting, and visual result indication. The simulation provides a practical demonstration of how digital logic concepts can be combined to implement a realistic electronic voting workflow.

B.Tech — Industrial Internet of Things (IIoT)
NIT Kurukshetra
