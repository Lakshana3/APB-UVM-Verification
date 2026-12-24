# Learn this project before presenting it

1. Draw one write transaction with two wait states. Identify the exact rising edge that updates the register.
2. Explain why PSTRB changes only enabled bytes. For an old word AABBCCDD and new 12345678 with strobe 0101, predict AA34CC78.
3. Trace one transaction: sequence -> sequencer -> driver -> bus -> DUT; monitor -> scoreboard and coverage.
4. Run the smoke simulation, inspect the VCD in GTKWave, and find a stalled access, an invalid access, and a back-to-back transfer.
5. Run the UVM regression with at least three seeds. Read the UVM report and record measured coverage, not a guessed percentage.
6. Introduce one deliberate bug locally (write all bytes regardless of strobes), check that the scoreboard fails, then revert it. Do not commit the broken DUT to main.
7. Add your own test for reset during an active access and extend the scoreboard/driver reset behavior. Commit your changes and observations.

Interview explanation: this is an educational register-bank DUT, not a commercial APB VIP. Describe the 2024 M.E. second-semester coursework and its technical scope; distinguish the dated verification reruns from the academic project date. Explain the parts you personally designed, verified and understand. Attribute contributions accurately and never present unrun results as completed work.
